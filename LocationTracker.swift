import Foundation
import CoreLocation
import Combine
import MapKit
import UIKit
import ActivityKit
import UserNotifications

// MARK: - Live Activity Attributes
// activityType-String muss mit FahrtkostenWidgetLiveActivity.swift übereinstimmen
nonisolated struct FahrtkostenGPSAttributes: ActivityAttributes {
    nonisolated struct ContentState: Codable, Hashable {
        var km: Double
        var elapsedSeconds: Int
        var speedKmh: Double
    }
    var startedAt: Date
    static var activityType: String { "de.tommwagner.fahrtkosten.gpstrip" }
}

// MARK: - Live Activity Manager
@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    private init() {}
    private var currentActivity: Activity<FahrtkostenGPSAttributes>?

    func start() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        guard currentActivity == nil else { return }
        let attrs   = FahrtkostenGPSAttributes(startedAt: Date())
        let state   = FahrtkostenGPSAttributes.ContentState(km: 0, elapsedSeconds: 0, speedKmh: 0)
        let content = ActivityContent(state: state, staleDate: nil)
        currentActivity = try? Activity.request(attributes: attrs, content: content, pushType: nil)
    }

    func update(km: Double, elapsedSeconds: Int, speedKmh: Double) {
        guard let activity = currentActivity else { return }
        let state   = FahrtkostenGPSAttributes.ContentState(km: km, elapsedSeconds: elapsedSeconds, speedKmh: speedKmh)
        let content = ActivityContent(state: state, staleDate: nil)
        Task { await activity.update(content) }
    }

    func stop() {
        guard let activity = currentActivity else { return }
        currentActivity = nil
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
}

// MARK: - LocationTracker

// Kein Equatable → kein MainActor-Isolations-Konflikt in Swift 6
enum LocationTrackerPhase {
    case idle, waitingForPermission, tracking, paused, geocoding
}

// Für Diagnose-Logs bei Kurzbefehl-Automationen (FahrtkostenIntents.swift) – eine still vom
// System zurückgestufte Berechtigung (z. B. "Immer" → "Nur bei Nutzung" nach einem iOS-Update
// oder einem nie beantworteten Erinnerungs-Dialog) wäre sonst aus einer leeren/0-km-Fahrt
// heraus nicht von "Standort ok, aber keine Updates angekommen" zu unterscheiden.
extension CLAuthorizationStatus {
    var logText: String {
        switch self {
        case .authorizedAlways:    return "immer erlaubt"
        case .authorizedWhenInUse: return "nur bei Nutzung erlaubt"
        case .denied:              return "verweigert"
        case .restricted:          return "eingeschränkt"
        case .notDetermined:       return "nicht entschieden"
        @unknown default:          return "unbekannt(\(rawValue))"
        }
    }
}

// MARK: - Wachhalter für die iBeacon-Automatik

/// Hält die App im Hintergrund wach, solange die iBeacon-Automatik eingeschaltet ist.
///
/// iOS lässt eine App im Hintergrund nur dann dauerhaft weiterlaufen, wenn ihre Standort-Updates
/// im VORDERGRUND gestartet wurden. Beginnt GPS erst nach dem Aufwecken durch den Beacon, hält
/// iOS die App trotz "Immer"-Berechtigung nach rund 30 Sekunden an (locationd: "in-use level 0,
/// Denying process assertion") – die Fahrt geht verloren (Bugreports 2026-12-18 bis 2026-12-31).
/// Im Simulator mit iOS 27.3 nachgestellt: CLServiceSession, CLBackgroundActivitySession,
/// distanceFilter, Standort-Hinweis und Background-Task ändern daran nichts, eine durchgehend
/// laufende grobe Abfrage dagegen schon – auch über mehrere Fahrten hinweg.
///
/// Beendet iOS die App (Update, Speichermangel), geht es trotzdem ohne Öffnen weiter: Laufen zu
/// diesem Zeitpunkt `CLLocationUpdate.liveUpdates` und eine im Vordergrund begonnene
/// `CLServiceSession`, startet iOS die App bei Bewegung selbst neu, und sie darf beides im
/// Hintergrund fortsetzen. Eines allein genügt nicht, und eine vorher beendete Abfrage auch nicht.
/// Steht das iPhone still, pausiert iOS `liveUpdates` von sich aus (Akku).
/// Im Simulator mit iOS 27.3 nachgestellt (Bugreport 2027-01-01).
///
/// Eigener Manager, damit Start/Stopp der eigentlichen Aufzeichnung ihn nicht beendet. Die
/// Positionen werden nur gezählt, nie gespeichert.
final class BeaconKeepAlive: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var heartbeat: Timer?
    private var lastBeat = Date()
    private var lastSummary = Date()
    private var fixCount = 0
    private(set) var isRunning = false
    /// Im Hintergrund nach einem Neustart fortgesetzt: Ob iOS die App wirklich weiterlaufen lässt,
    /// zeigt sich erst nach `suspensionCheckDelay`.
    private(set) var needsSuspensionCheck = false
    private var session: CLServiceSession?
    private var liveTask: Task<Void, Never>?

    private static let beatInterval: TimeInterval = 600
    /// Ohne gültige Sitzung hält iOS die App rund 30 Sekunden nach dem Aufwecken an.
    static let suspensionCheckDelay: TimeInterval = 60

    override init() {
        super.init()
        manager.delegate = self
        // Gröbste Stufe (Mobilfunk/WLAN statt GPS-Chip) wegen des Akkus. Kein distanceFilter:
        // grobe Genauigkeit PLUS Distanzfilter ist seit iOS 16.4 ein Grund zum Anhalten.
        manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        manager.distanceFilter = kCLDistanceFilterNone
        manager.pausesLocationUpdatesAutomatically = false
    }

    /// Im Hintergrund nur zum Fortsetzen direkt nach dem Prozessstart (siehe oben).
    func start(inForeground: Bool) {
        guard manager.authorizationStatus == .authorizedAlways else { return }
        // Jeder App-Start beginnt kurz im Hintergrund. Was dort entsteht, gilt für iOS nicht als "in
        // Benutzung" und wäre nach dem nächsten Beenden verloren, deshalb im Vordergrund neu anlegen.
        if inForeground, needsSuspensionCheck {
            manager.stopUpdatingLocation()
            stopSession()
        }
        if session == nil { session = CLServiceSession(authorization: .always) }
        if liveTask == nil { startLiveUpdates() }
        needsSuspensionCheck = !inForeground
        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
        guard !isRunning else { return }
        isRunning = true
        fixCount = 0
        lastBeat = Date()
        lastSummary = Date()
        let timer = Timer(timeInterval: Self.beatInterval, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.beat() }
        }
        timer.tolerance = 60
        RunLoop.main.add(timer, forMode: .common)
        heartbeat = timer
        // Erst nach kurzer Wartezeit steht fest, ob die App sichtbar wird.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            guard let self, self.isRunning else { return }
            AppLogger.shared.log("iBeacon: Wachhalter \(self.needsSuspensionCheck ? "nach Neustart im Hintergrund fortgesetzt" : "gestartet")", level: .gps)
        }
    }

    private func startLiveUpdates() {
        liveTask = Task { @MainActor [weak self] in
            do {
                // Positionen werden verworfen, es zählt nur die laufende Abfrage.
                for try await _ in CLLocationUpdate.liveUpdates() {}
            } catch {
                AppLogger.shared.logError("iBeacon: Wachhalter-Sitzung beendet: \(error.localizedDescription)")
            }
            // Beim nächsten Öffnen neu beginnen – außer stopSession() hat das schon erledigt.
            if !Task.isCancelled { self?.liveTask = nil }
        }
    }

    private func stopSession() {
        liveTask?.cancel()
        liveTask = nil
        session?.invalidate()
        session = nil
    }

    /// Die App lief nach dem Fortsetzen durch, iOS hält sie also nicht an.
    func confirmNotSuspended() { needsSuspensionCheck = false }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        heartbeat?.invalidate()
        heartbeat = nil
        needsSuspensionCheck = false
        stopSession()
        manager.stopUpdatingLocation()
        AppLogger.shared.log("iBeacon: Wachhalter beendet", level: .gps)
    }

    /// Diagnose: Kommt der Takt deutlich zu spät, wurde die App trotz Wachhalter angehalten.
    private func beat() {
        let gap = Date().timeIntervalSince(lastBeat)
        lastBeat = Date()
        if gap > Self.beatInterval * 1.5 {
            AppLogger.shared.log("iBeacon: Wachhalter-Takt erst nach \(Int(gap / 60)) min statt \(Int(Self.beatInterval / 60)) min, App war angehalten", level: .gps)
        }
        if Date().timeIntervalSince(lastSummary) >= 3600 {
            AppLogger.shared.log("iBeacon: Wachhalter läuft, \(fixCount) grobe Positionen in \(Int(Date().timeIntervalSince(lastSummary) / 60)) min", level: .gps)
            lastSummary = Date()
            fixCount = 0
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        fixCount += locations.count
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard (error as? CLError)?.code != .locationUnknown else { return }
        AppLogger.shared.logError("iBeacon: Wachhalter-Fehler: \(error.localizedDescription)")
    }
}

final class LocationTracker: NSObject, ObservableObject {

    /// Prozessweiter Singleton: GPS-Aufzeichnung darf nicht an die Lebensdauer einer
    /// SwiftUI-View gebunden sein, da CarPlay die App starten kann, ohne dass je die
    /// Telefon-UI (WindowGroup/ContentView/FahrtenView) gerendert wird.
    static let shared = LocationTracker()

    @Published var phase: LocationTrackerPhase = .idle
    @Published var totalKm: Double             = 0
    @Published var elapsedSeconds: Int         = 0
    @Published var currentSpeedKmh: Double     = 0
    @Published var authStatus: CLAuthorizationStatus = .notDetermined
    @Published var errorMessage: String?
    @Published var currentLocation: CLLocation?
    @Published var routeCoordinates: [CLLocationCoordinate2D] = []

    private let manager        = CLLocationManager()
    private var locations      : [CLLocation] = []
    private var startedAt      : Date?
    /// Tatsächlicher Startzeitpunkt der laufenden/letzten Aufzeichnung
    /// (für die gespeicherte Fahrt – damit die echte Uhrzeit übernommen wird)
    var tripStartDate: Date? { startedAt }
    private var timer          : Timer?
    private var carPlayTimer   : Timer?          // eigene Referenz, damit der Timer nicht freigegeben wird
    private var geocodeTask    : Task<Void, Never>?
    private var bgTaskID       : UIBackgroundTaskIdentifier = .invalid
    private var pausedSeconds     : Int = 0          // aufgelaufene Pausenzeit (wird nicht gezählt)
    private var pausedAt          : Date?            // Zeitpunkt des Pausierens

    private override init() {
        super.init()
        manager.delegate                           = self
        manager.desiredAccuracy                    = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter                     = 10
        manager.activityType                       = .automotiveNavigation
        manager.pausesLocationUpdatesAutomatically = false
        authStatus = manager.authorizationStatus
        NotificationCenter.default.addObserver(
            self, selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(sceneWillEnterForeground),
            name: UIScene.willEnterForegroundNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(sceneDidEnterBackground),
            name: UIScene.didEnterBackgroundNotification, object: nil
        )
    }

    /// Schon beim Sichtbarwerden, nicht erst bei didBecomeActive: Liegt ein Systemdialog über der
    /// App (z. B. die Frage nach Mitteilungen), wird sie nie aktiv, der Wachhalter würde fehlen.
    @objc private func sceneWillEnterForeground(_ notification: Notification) {
        guard notification.object is UIWindowScene else { return }   // nicht für CarPlay
        appIsInForeground = true
        startBeaconKeepAliveIfPossible()
    }

    @objc private func appDidBecomeActive() {
        appIsInForeground = true
        startBeaconKeepAliveIfPossible()
        resumeBeaconDetectionAfterColdStart()
        finishBeaconTripIfParkedOnAppOpen()
    }

    @objc private func sceneDidEnterBackground(_ notification: Notification) {
        guard notification.object is UIWindowScene else { return }
        appIsInForeground = false
    }

    // Computed helpers – kein == nötig
    var isTracking:  Bool { if case .tracking  = phase { return true }; return false }
    var isPaused:    Bool { if case .paused    = phase { return true }; return false }
    var isGeocoding: Bool { if case .geocoding = phase { return true }; return false }
    var isIdle:      Bool { if case .idle       = phase { return true }; return false }
    var isActive:    Bool { isTracking || isPaused }

    func requestAndStart() {
        // Läuft bereits eine Aufzeichnung (z. B. über CarPlay gestartet) → nicht zurücksetzen,
        // sonst gehen bisherige Strecke/Pause verloren, wenn das Sheet erneut erscheint.
        guard !isActive else {
            adoptBeaconTrip()
            return
        }
        errorMessage = nil
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            // Bereits berechtigt → sofort starten
            startInternal()
        case .notDetermined:
            // Noch keine Entscheidung → Dialog anzeigen
            phase = .waitingForPermission
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            errorMessage = "Standortzugriff verweigert.\nBitte in Einstellungen → Datenschutz → Ortungsdienste aktivieren."
        @unknown default:
            break
        }
    }

    private var carPlayAutoStopWorkItem: DispatchWorkItem?
    private var carPlayAutoStopBgTaskID: UIBackgroundTaskIdentifier = .invalid
    private var carPlayAutoStopSavedDistanceFilter: CLLocationDistance?

    /// Plant das automatische Stoppen nach Trennen von CarPlay, aber erst nach einer kurzen
    /// Gnadenfrist: (Wireless-)CarPlay trennt sich manchmal für wenige Sekunden und verbindet
    /// sich von selbst wieder – ohne Gnadenfrist würde jede solche Lücke die Fahrt vorzeitig
    /// beenden. Lebt hier im Singleton statt im CarPlaySceneDelegate, weil Letzterer von
    /// CarPlay nach dem Trennen jederzeit deallokiert werden kann und ein verzögerter Block,
    /// der auf ihn als `self` angewiesen wäre, dann nie ausgeführt würde.
    ///
    /// Das Auto steht während dieser Gnadenfrist bereits (bzw. kommt gerade zum Stehen) – mit
    /// dem sonst üblichen distanceFilter=10 käme danach kein weiteres Standort-Update mehr rein,
    /// und iOS könnte die App schon vor Ablauf der Frist suspendieren, ohne dass der
    /// automatische Stopp je feuert (Bugreport 2026-12-28: CarPlay-Fahrt blieb endlos als
    /// "aktiv" stehen). Dieselben zwei Maßnahmen wie beim iBeacon-Bewegungsfenster: durchgehende
    /// Updates ohne Distanzschwelle plus Background-Task über die gesamte Wartezeit.
    func scheduleCarPlayAutoStop(after seconds: TimeInterval, action: @escaping () -> Void) {
        carPlayAutoStopWorkItem?.cancel()
        endCarPlayAutoStopBackgroundTask()

        AppLogger.shared.log("CarPlay: Trennung erkannt, automatischer Stopp in \(Int(seconds))s geplant", level: .gps)
        carPlayAutoStopSavedDistanceFilter = manager.distanceFilter
        manager.distanceFilter = kCLDistanceFilterNone
        carPlayAutoStopBgTaskID = UIApplication.shared.beginBackgroundTask(withName: "CarPlayAutoStop") { [weak self] in
            self?.endCarPlayAutoStopBackgroundTask()
        }

        let item = DispatchWorkItem { [weak self] in
            self?.restoreDistanceFilterAfterCarPlayAutoStop()
            self?.endCarPlayAutoStopBackgroundTask()
            action()
        }
        carPlayAutoStopWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: item)
    }

    /// Verbindet sich CarPlay innerhalb der Gnadenfrist wieder, wird der geplante Auto-Stopp verworfen.
    func cancelPendingCarPlayAutoStop() {
        if carPlayAutoStopWorkItem != nil {
            AppLogger.shared.log("CarPlay: erneut verbunden, geplanter automatischer Stopp verworfen", level: .gps)
        }
        carPlayAutoStopWorkItem?.cancel()
        carPlayAutoStopWorkItem = nil
        restoreDistanceFilterAfterCarPlayAutoStop()
        endCarPlayAutoStopBackgroundTask()
    }

    private func restoreDistanceFilterAfterCarPlayAutoStop() {
        if let saved = carPlayAutoStopSavedDistanceFilter {
            manager.distanceFilter = saved
        }
        carPlayAutoStopSavedDistanceFilter = nil
    }

    private func endCarPlayAutoStopBackgroundTask() {
        guard carPlayAutoStopBgTaskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(carPlayAutoStopBgTaskID)
        carPlayAutoStopBgTaskID = .invalid
    }

    /// Ankunftszeit bei automatischem Stopp: Gestoppt wird erst Minuten nach dem Abstellen,
    /// deshalb zählt der letzte Fix mit Fahrgeschwindigkeit. Ohne einen solchen gilt `now`.
    static func arrivalDate(fixes: [CLLocation], start: Date?, now: Date = Date()) -> Date {
        guard let lastDriving = fixes.last(where: { $0.speed >= beaconMovementSpeedThreshold })?.timestamp else { return now }
        return min(now, max(lastDriving, start ?? lastDriving))
    }

    var arrivalDate: Date { Self.arrivalDate(fixes: locations, start: tripStartDate) }

    /// Stoppt sofort ohne Geocoding (keine Netzwerk-Abfrage) – für Kontexte mit sehr knappem
    /// Hintergrund-Zeitfenster (Kurzbefehl-Automation ohne CarPlay/Bildschirm), wo schon die
    /// kurze Wartezeit der Reverse-Geocodierung riskiert, dass der Prozess vorher beendet wird
    /// und die ganze Fahrt verloren geht. Start-/Zielort bleiben leer, km bleiben aber immer
    /// erhalten – der Aufrufer setzt Platzhaltertext, der Nutzer kann ihn später bearbeiten.
    func stopImmediately() -> (km: Double, startLoc: CLLocation?, endLoc: CLLocation?) {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        stopTimer()
        stopCarPlayUpdates()
        pausedAt = nil
        UIApplication.shared.isIdleTimerDisabled = false
        geocodeTask?.cancel()
        let km       = totalKm
        let startLoc = locations.first
        let endLoc   = locations.last
        phase  = .idle
        LiveActivityManager.shared.stop()
        return (km, startLoc, endLoc)
    }

    /// Adressermittlung mit Zeitlimit – für Kontexte, in denen die Fahrt bereits gespeichert
    /// ist und eine Adresse nur noch optional (best-effort) nachgetragen wird, ohne das
    /// vorherige Speichern selbst zu gefährden. Liefert nil, wenn das Zeitlimit erreicht wird.
    func geocodeWithTimeout(startLoc: CLLocation?, endLoc: CLLocation?, timeout: TimeInterval) async -> (from: String, to: String)? {
        await withTaskGroup(of: (String, String)?.self) { group in
            group.addTask { await self.geocodeSequential(start: startLoc, end: endLoc) }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                return nil
            }
            let result = await group.next() ?? nil
            group.cancelAll()
            return result
        }
    }

    func stopAndGeocode(completion: @escaping (String, String, Double) -> Void) {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        stopTimer()
        stopCarPlayUpdates()
        pausedAt = nil
        UIApplication.shared.isIdleTimerDisabled = false
        geocodeTask?.cancel()

        let km       = totalKm
        let startLoc = locations.first
        let endLoc   = locations.last
        phase        = .geocoding

        LiveActivityManager.shared.stop()

        bgTaskID = UIApplication.shared.beginBackgroundTask(withName: "Geocoding") { [weak self] in
            guard let self else { return }
            UIApplication.shared.endBackgroundTask(self.bgTaskID)
            self.bgTaskID = .invalid
        }

        geocodeTask = Task { @MainActor [weak self] in
            guard let self else { return }
            let (fromAddr, toAddr) = await self.geocodeSequential(start: startLoc, end: endLoc)
            self.phase = .idle
            UIApplication.shared.endBackgroundTask(self.bgTaskID)
            self.bgTaskID = .invalid
            completion(fromAddr, toAddr, km)
        }
    }

    /// Wie alt ein von CoreLocation zwischengespeicherter Standort (`manager.location`) beim
    /// Start höchstens sein darf, um noch als Startpunkt übernommen zu werden.
    private static let cachedLocationMaxAge: TimeInterval = 120
    /// Gleiche Genauigkeitsschwelle wie die Live-Fix-Validierung in `didUpdateLocations`,
    /// damit für den zwischengespeicherten Standort kein eigener, unbegründeter Wert gilt.
    private static let cachedLocationMaxAccuracy: CLLocationAccuracy = 65

    private func startInternal() {
        // Startet während der iBeacon-Bewegungsbestätigung eine Fahrt auf anderem Weg (manuell,
        // CarPlay, Kurzbefehl), würde die Bestätigung sonst deren Standort-Updates abfangen und
        // die laufende Aufzeichnung beim Timeout abschalten.
        if beaconRangingTimeoutWorkItem != nil {
            beaconRangingTimeoutWorkItem?.cancel()
            beaconRangingTimeoutWorkItem = nil
            if let constraint = monitoredBeaconConstraint { manager.stopRangingBeacons(satisfying: constraint) }
            restoreDistanceFilterAfterBeaconMovementConfirmation()
        }
        clearBeaconExit()   // ein offener Austritt gehört zur vorherigen Fahrt
        if beaconAwaitingMovementConfirmation {
            endBeaconMovementConfirmation()
            AppLogger.shared.log("iBeacon: Bewegungsbestätigung beendet, Fahrt wurde anderweitig gestartet", level: .gps)
        }
        locations        = []
        routeCoordinates = []
        currentLocation  = nil
        totalKm          = 0
        elapsedSeconds   = 0
        pausedSeconds    = 0
        pausedAt         = nil
        startedAt        = Date()
        errorMessage     = nil
        phase            = .tracking
        beaconTripCheck        = pendingBeaconTripCheck
        pendingBeaconTripCheck = nil
        storeBeaconTripCheck(beaconTripCheck)
        // Zusätzlich zur Regionsmeldung: Jeder Empfang fern vom Startort beweist das eigene Auto.
        if beaconTripCheck != nil, let constraint = monitoredBeaconConstraint {
            manager.startRangingBeacons(satisfying: constraint)
        }

        // Zwischen Trigger (Kurzbefehl/CarPlay) und dem ersten frischen Live-Fix können einige
        // Sekunden vergehen, in denen das Auto bereits fährt – diese Strecke würde sonst nicht
        // mitgezählt. CoreLocation hält aber meist schon einen zwischengespeicherten letzten
        // Standort vor, der ohne Wartezeit verfügbar ist. Ist er frisch und genau genug, wird er
        // als erster Messpunkt übernommen, sodass der erste echte Live-Fix die Strecke ab dort
        // weiterzählt statt eine Lücke zu lassen. Ist er zu alt oder zu ungenau, wird er
        // verworfen – dann startet die Zählung wie bisher erst beim ersten Live-Fix.
        if let cached = manager.location,
           cached.horizontalAccuracy > 0, cached.horizontalAccuracy < Self.cachedLocationMaxAccuracy,
           Date().timeIntervalSince(cached.timestamp) < Self.cachedLocationMaxAge {
            locations        = [cached]
            currentLocation  = cached
            routeCoordinates = [cached.coordinate]
            AppLogger.shared.log(
                "GPS-Start: zwischengespeicherte Position als Startpunkt übernommen (Alter \(Int(Date().timeIntervalSince(cached.timestamp)))s, Genauigkeit \(Int(cached.horizontalAccuracy))m)",
                level: .gps
            )
        }

        UIApplication.shared.isIdleTimerDisabled = true
        manager.allowsBackgroundLocationUpdates  = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
        startTimer()
        startCarPlayUpdates()
        // Startzeitpunkt dauerhaft in der App Group ablegen (nicht nur im Arbeitsspeicher):
        // Wird der Prozess zwischen Start und Stopp von iOS beendet und für den Stopp neu
        // gestartet, hat die frische LocationTracker-Instanz kein tripStartDate mehr – ohne
        // diesen Wert ließe sich die Fahrt dann nicht mehr aus den laufend gespeicherten
        // gpsKm/gpsElapsed-Werten rekonstruieren.
        if let ud = UserDefaults(suiteName: Self.appGroup) {
            let startedAtValue = startedAt!.timeIntervalSince1970
            AppGroupGPSStateLock.withLock { ud.set(startedAtValue, forKey: "gpsStartedAt") }
        }
        Task { @MainActor in LiveActivityManager.shared.start() }
        AppLogger.shared.log("GPS-Aufzeichnung gestartet")
    }

    private func startTimer() {
        timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.startedAt else { return }
            DispatchQueue.main.async {
                // Pausierte Zeit nicht mitzählen
                guard !self.isPaused else { return }
                self.elapsedSeconds = Int(Date().timeIntervalSince(start)) - self.pausedSeconds
                self.writeGPSStateToAppGroup(recording: true)
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func geocodeSequential(start: CLLocation?, end: CLLocation?) async -> (String, String) {
        guard let startLoc = start else { return ("", "") }
        let fromAddr = await reverseGeocode(location: startLoc)
        // Fahrzeug nicht bewegt (z. B. Stillstand im Stau) → Zielort ist derselbe Ort wie der
        // Startort. Das muss trotzdem als Adresse eingetragen werden, statt leer zu bleiben
        // (sonst bleibt "Zielort" als Platzhalter stehen, obwohl der Startort korrekt ermittelt
        // werden konnte).
        guard let endLoc = end,
              abs(endLoc.coordinate.latitude  - startLoc.coordinate.latitude)  > 0.0001 ||
              abs(endLoc.coordinate.longitude - startLoc.coordinate.longitude) > 0.0001
        else { return (fromAddr, fromAddr) }
        return (fromAddr, await reverseGeocode(location: endLoc))
    }

    private func reverseGeocode(location: CLLocation) async -> String {
        guard let request = MKReverseGeocodingRequest(location: location) else { return "" }
        do {
            let mapItems = try await request.mapItems
            return Self.formatMapItem(mapItems.first)
        } catch {
            AppLogger.shared.logError("Geocoding: \(error.localizedDescription)")
            return ""
        }
    }

    private static func formatMapItem(_ item: MKMapItem?) -> String {
        guard let item else { return "" }
        return item.address?.fullAddress ?? ""
    }

    private static let appGroup = "group.de.tommwagner.fahrtkosten"

    func startCarPlayUpdates() {
        writeGPSStateToAppGroup(recording: true)

        carPlayTimer?.invalidate()
        carPlayTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] t in
            guard let self, self.isTracking else { t.invalidate(); return }
            self.writeGPSStateToAppGroup(recording: true)
        }
        RunLoop.main.add(carPlayTimer!, forMode: .common)
    }

    private func stopCarPlayUpdates() {
        carPlayTimer?.invalidate()
        carPlayTimer = nil
        writeGPSStateToAppGroup(recording: false)
        endBeaconTripCheck()
        storeBeaconTripCheck(nil)
    }

    // Direktes Speichern unabhängig von einer laufenden FahrtenView-Instanz – gleiches Prinzip
    // wie CarPlayDataAccess.saveTrip/IntentDataAccess.appendTrip, hier dupliziert, weil beide
    // dort `private` und nicht von hier aus erreichbar sind.
    @discardableResult
    private static func saveAutoStoppedTrip(
        from: String, to: String, km: Double,
        startDate: Date?, endDate: Date, routeCoordinates: [CLLocationCoordinate2D],
        note: String = "GPS-Fahrt (automatisch nach Pause gestoppt)"
    ) -> UUID {
        let start = startDate ?? endDate
        var trip = Trip(
            from: from.isEmpty ? "Startort" : from,
            to:   to.isEmpty   ? "Zielort"  : to,
            date: start, km: km,
            note: note,
            startTime: start, endTime: endDate
        )
        applyDefaultFuelData(to: &trip)
        trip.routeCoordinatesEncoded = encodeRoute(routeCoordinates)

        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return trip.id }
        // Gesperrt, da parallel auch die Haupt-App oder andere Automationen (CarPlay, Watch)
        // denselben App-Group-Datensatz lesen und schreiben können – ohne Sperre könnte ein
        // zwischenzeitlicher Schreibvorgang eines anderen Prozesses hier verloren gehen.
        // resultID: bei einer Zusammenführung (siehe AutoTripMerge) NICHT trip.id selbst, sondern
        // die ID der bestehenden Fahrt, in die hinein zusammengeführt wurde (trip.id existiert
        // dann gar nicht mehr in trips) – ein späterer Adress-Nachtrag über trip.id würde sonst
        // wirkungslos verpuffen (Bugreport 2026-12-19).
        let resultID: UUID = AppGroupTripsLock.withLock {
            var trips: [Trip] = []
            if let data = ud.data(forKey: "trips"),
               let decoded = try? JSONDecoder().decode([Trip].self, from: data) {
                trips = decoded
            }
            let resultID: UUID
            switch AutoTripMerge.appendOrMerge(trip, into: &trips) {
            case .appended(let newTrip):
                FahrtenbuchChainAppender.logTripCreated(newTrip)
                resultID = newTrip.id
            case .merged(let before, let after):
                FahrtenbuchChainAppender.logTripUpdated(before: before, after: after)
                resultID = after.id
            }
            if let data = try? JSONEncoder().encode(trips) {
                ud.set(data, forKey: "trips")
                NSUbiquitousKeyValueStore.default.set(data, forKey: "trips")
                NSUbiquitousKeyValueStore.default.synchronize()
            }
            return resultID
        }

        // Marker, damit die App die Fahrt beim nächsten Öffnen/Vordergrund zur Kontrolle im
        // Bearbeiten-Sheet zeigt (gleicher Mechanismus wie beim CarPlay-/Kurzbefehl-Stopp).
        ud.set(resultID.uuidString, forKey: "gpsReviewTripID")
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)
        return resultID
    }

    /// Trägt Start-/Zielort nachträglich ein. `from` nur, solange noch der Platzhalter steht
    /// (echter Startort der – ggf. aus mehreren automatisch zusammengeführten Etappen
    /// bestehenden – Gesamtfahrt, darf nie durch eine spätere Etappe überschrieben werden). `to`
    /// dagegen immer, außer der Nutzer hat die Fahrt schon manuell bearbeitet (purpose nicht
    /// mehr leer): wurde zwischenzeitlich eine weitere Etappe angehängt (AutoTripMerge), ist der
    /// bisherige Zielort nur ein Zwischenstand und muss durch den der neuesten Etappe ersetzt
    /// werden, sobald der feststeht (Bugreport 2026-12-19). Eigenständig statt über
    /// IntentDataAccess.updateTripAddress (FahrtkostenIntents.swift), da jene Struct dort
    /// `private` ist und von hier aus nicht erreichbar.
    private static func updateAutoStoppedTripAddress(id: UUID, from: String, to: String) {
        guard !(from.isEmpty && to.isEmpty), let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        AppGroupTripsLock.withLock {
            guard let data = ud.data(forKey: "trips"),
                  var trips = try? JSONDecoder().decode([Trip].self, from: data) else { return }
            guard let idx = trips.firstIndex(where: { $0.id == id }), trips[idx].purpose.isEmpty else { return }
            let before = trips[idx]
            if !from.isEmpty, trips[idx].from == "Startort" { trips[idx].from = from }
            if !to.isEmpty { trips[idx].to = to }
            guard trips[idx].from != before.from || trips[idx].to != before.to else { return }
            FahrtenbuchChainAppender.logTripUpdated(before: before, after: trips[idx])
            if let encoded = try? JSONEncoder().encode(trips) {
                ud.set(encoded, forKey: "trips")
                NSUbiquitousKeyValueStore.default.set(encoded, forKey: "trips")
                NSUbiquitousKeyValueStore.default.synchronize()
            }
        }
        NotificationCenter.default.post(name: .gpsTripAddressUpdated, object: nil)
    }

    // MARK: - Unterbrochene Fahrt retten
    private var isRescuingTrip = false

    /// Legt eine Fahrt an, deren Aufzeichnung verloren ging, weil iOS den Prozess unterwegs
    /// beendet hat: Start und bisherige Kilometer aus der App Group, Ziel = jetziger Standort.
    /// Das fehlende Stück ist geschätzt und in der Notiz so gekennzeichnet (Bugreport 2026-12-31:
    /// Fahrt komplett verloren, weil noch 0 km aufgezeichnet waren). false, wenn nichts zu retten war.
    @MainActor
    func rescueInterruptedTrip() async -> Bool {
        // true: Ein paralleler Aufruf (Region verlassen + Zustandsabfrage) rettet bereits.
        guard !isRescuingTrip else { return true }
        guard !isActive, let ud = UserDefaults(suiteName: Self.appGroup) else { return false }
        guard let trip = AppGroupGPSStateLock.withLock({ InterruptedTrip(defaults: ud) }) else {
            AppGroupGPSStateLock.withLock { ud.set(false, forKey: "gpsIsRecording") }
            return false
        }
        isRescuingTrip = true
        var bgTaskID: UIBackgroundTaskIdentifier = .invalid
        bgTaskID = UIApplication.shared.beginBackgroundTask(withName: "FahrtRetten") {
            UIApplication.shared.endBackgroundTask(bgTaskID)
            bgTaskID = .invalid
        }
        defer {
            isRescuingTrip = false
            if bgTaskID != .invalid { UIApplication.shared.endBackgroundTask(bgTaskID) }
        }

        let isPlausiblyRecent = Date().timeIntervalSince(trip.startedAt) <= InterruptedTrip.maxPlausibleDuration
        let destination = isPlausiblyRecent ? await currentLocationForRescue() : nil
        var check = loadBeaconTripCheck()
        if let destination { check?.resumed(at: destination, now: Date()) }
        let verdict = check?.verdict(now: Date())
        // Kurzer Funkaussetzer des Beacons während der Fahrt: Hier wäre das Ziel falsch. Der
        // Zwischenstand bleibt stehen und wird beim nächsten Beacon-Ereignis oder App-Start gerettet.
        if verdict != .otherCar, let speed = destination?.speed, speed >= Self.beaconMovementSpeedThreshold {
            AppLogger.shared.log("Unterbrochene Fahrt: Auto fährt noch, Rettung erst nach der Ankunft", level: .gps)
            return true
        }
        let straightKm = trip.straightGapKm(to: destination)
        let provisionalKm = trip.totalKm(gapKm: straightKm)

        // Nur zurücksetzen, wenn inzwischen keine neue Fahrt gestartet wurde.
        func clearState() {
            AppGroupGPSStateLock.withLock {
                guard !isActive, ud.object(forKey: "gpsStartedAt") as? Double == trip.startedAt.timeIntervalSince1970 else { return }
                ud.set(false, forKey: "gpsIsRecording")
                for key in ["gpsStartedAt", "gpsStartLat", "gpsStartLon", "gpsLastLat", "gpsLastLon", "gpsLastAt", Self.beaconTripCheckKey] {
                    ud.removeObject(forKey: key)
                }
            }
        }
        if verdict == .otherCar || (verdict == .unknown && destination != nil) {
            clearState()
            AppLogger.shared.log("Unterbrochene Aufzeichnung verworfen: Beacon ist nicht mitgefahren (\(String(format: "%.2f", provisionalKm)) km)", level: .gps)
            return true
        }
        guard trip.recordedKm > 0 || trip.start != nil else {
            clearState()
            return false
        }
        if destination != nil, trip.start != nil, provisionalKm < InterruptedTrip.minimumKm {
            clearState()
            AppLogger.shared.log("Unterbrochene Aufzeichnung verworfen: Standort praktisch am Startpunkt (\(String(format: "%.2f", provisionalKm)) km)", level: .gps)
            return true
        }

        // Sofort mit Luftlinie speichern, Route und Adressen erst danach: Beendet iOS die App
        // während der Netzabfrage, ist die Fahrt trotzdem da.
        let isComplete = destination != nil && trip.gapStart != nil
        var saved = Trip(
            from: "Startort", to: "Zielort", date: trip.startedAt, km: provisionalKm,
            note: isComplete ? InterruptedTrip.noteStraightLine : InterruptedTrip.noteNoEnd,
            startTime: trip.startedAt,
            endTime: isComplete
                ? trip.endTime(now: Date(), gapTravelTime: InterruptedTrip.assumedTravelTime(km: straightKm))
                : (trip.last?.timestamp ?? trip.startedAt)
        )
        applyDefaultFuelData(to: &saved)
        guard Self.appendRescuedTrip(saved) else { return false }
        clearState()
        AppLogger.shared.log("Unterbrochene Fahrt gerettet: \(String(format: "%.2f", trip.recordedKm)) km aufgezeichnet, \(String(format: "%.2f", straightKm)) km Luftlinie ergänzt\(isComplete ? "" : ", Ziel unbekannt")", level: .gps)

        var update = saved
        if let destination, let gapStart = trip.gapStart, straightKm > 0,
           let route = await drivingRoute(from: gapStart, to: destination, timeout: 8) {
            update.km = trip.totalKm(gapKm: route.km)
            update.note = InterruptedTrip.noteRoute
            update.endTime = trip.endTime(now: Date(), gapTravelTime: route.travelTime)
            AppLogger.shared.log("Unterbrochene Fahrt: fehlende Strecke berechnet, \(String(format: "%.2f", update.km)) km gesamt", level: .gps)
        }
        if let geo = await geocodeWithTimeout(startLoc: trip.start, endLoc: destination, timeout: 8) {
            if !geo.from.isEmpty { update.from = geo.from }
            // Ohne Ziel liefert die Adressermittlung den Startort doppelt.
            if destination != nil, !geo.to.isEmpty { update.to = geo.to }
        }
        Self.updateRescuedTrip(update)

        // Erst jetzt zur Kontrolle vorlegen, sonst zeigte das Formular noch die Luftlinie.
        ud.set(saved.id.uuidString, forKey: "gpsReviewTripID")
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)
        return true
    }

    private func currentLocationForRescue() async -> CLLocation? {
        let fix: CLLocation?
        if lightFixCompletion != nil {
            fix = manager.location   // eine andere Abfrage läuft schon, deren Rückruf nicht überschreiben
        } else {
            fix = await withCheckedContinuation { continuation in
                requestSingleFix(timeout: 10) { continuation.resume(returning: $0) }
            }
        }
        // Der Wachhalter liefert nur grobe Positionen (bis zu Kilometer daneben), kein Ziel daraus machen.
        guard let fix, fix.horizontalAccuracy > 0, fix.horizontalAccuracy <= 200,
              Date().timeIntervalSince(fix.timestamp) <= 120 else { return nil }
        return fix
    }

    private func drivingRoute(from: CLLocation, to: CLLocation, timeout: TimeInterval) async -> (km: Double, travelTime: TimeInterval)? {
        let request = MKDirections.Request()
        request.source = MKMapItem(location: from, address: nil)
        request.destination = MKMapItem(location: to, address: nil)
        request.transportType = .automobile
        let directions = MKDirections(request: request)
        let cancel = DispatchWorkItem { directions.cancel() }
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: cancel)
        defer { cancel.cancel() }
        guard let route = try? await directions.calculate().routes.first else { return nil }
        return (route.distance / 1000, route.expectedTravelTime)
    }

    /// Bewusst ohne AutoTripMerge: Eine geschätzte Strecke darf nicht unmarkiert in einer
    /// sauber aufgezeichneten Fahrt aufgehen.
    private static func appendRescuedTrip(_ trip: Trip) -> Bool {
        changeStoredTrips { trips in
            trips.append(trip)
            FahrtenbuchChainAppender.logTripCreated(trip)
            return true
        }
    }

    private static func updateRescuedTrip(_ trip: Trip) {
        let changed = changeStoredTrips { trips in
            // Hat der Nutzer die Fahrt inzwischen selbst bearbeitet, gilt sein Stand.
            guard let idx = trips.firstIndex(where: { $0.id == trip.id }), trips[idx].purpose.isEmpty,
                  trips[idx].km != trip.km || trips[idx].from != trip.from || trips[idx].to != trip.to else { return false }
            let before = trips[idx]
            trips[idx].km = trip.km
            trips[idx].from = trip.from
            trips[idx].to = trip.to
            trips[idx].note = trip.note
            trips[idx].endTime = trip.endTime
            FahrtenbuchChainAppender.logTripUpdated(before: before, after: trips[idx])
            return true
        }
        if changed { NotificationCenter.default.post(name: .gpsTripAddressUpdated, object: nil) }
    }

    private static func changeStoredTrips(_ change: (inout [Trip]) -> Bool) -> Bool {
        guard let ud = UserDefaults(suiteName: appGroup) else { return false }
        return AppGroupTripsLock.withLock {
            var trips: [Trip] = []
            if let data = ud.data(forKey: "trips") {
                // Nicht lesbar: lieber abbrechen, als alle Fahrten zu überschreiben.
                guard let decoded = try? JSONDecoder().decode([Trip].self, from: data) else { return false }
                trips = decoded
            }
            guard change(&trips), let data = try? JSONEncoder().encode(trips) else { return false }
            ud.set(data, forKey: "trips")
            NSUbiquitousKeyValueStore.default.set(data, forKey: "trips")
            NSUbiquitousKeyValueStore.default.synchronize()
            return true
        }
    }

    // MARK: - GPS-light (Start-/Zielfix statt durchgehender Aufzeichnung)
    // Für reine Bluetooth-Automation ohne CarPlay/Bildschirm ist durchgehendes Tracking im
    // Hintergrund unzuverlässig (siehe die Wiederherstellungs-Logik oben) und kostet mehr Akku
    // als nötig. GPS-light nimmt stattdessen nur je einen Standort-Fix bei Start und Ziel und
    // bildet die Luftlinie dazwischen – ohne Route, ohne durchgehende Standortaktualisierung.
    // Läuft komplett parallel zur normalen Aufzeichnung (eigener App-Group-Status), damit
    // `phase`/`isTracking` für die bestehende UI unangetastet bleiben.
    private var lightFixCompletion: ((CLLocation?) -> Void)?
    private var lightFixTimeoutWorkItem: DispatchWorkItem?

    var isLightSessionActive: Bool {
        UserDefaults(suiteName: Self.appGroup)?.bool(forKey: "gpsLightSessionActive") ?? false
    }

    /// Ein einzelner, schneller Standort-Fix – bevorzugt den zwischengespeicherten letzten
    /// Standort (siehe cachedLocationMaxAge/-Accuracy oben), sonst ein frischer Fix per
    /// requestLocation() mit Zeitlimit, damit ein fehlender Fix die Automation nicht blockiert.
    private func requestSingleFix(timeout: TimeInterval = 6, completion: @escaping (CLLocation?) -> Void) {
        guard manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse else {
            completion(nil)
            return
        }
        if let cached = manager.location,
           cached.horizontalAccuracy > 0, cached.horizontalAccuracy < Self.cachedLocationMaxAccuracy,
           Date().timeIntervalSince(cached.timestamp) < Self.cachedLocationMaxAge {
            completion(cached)
            return
        }
        lightFixCompletion = completion
        manager.requestLocation()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self, let pending = self.lightFixCompletion else { return }
            self.lightFixCompletion = nil
            pending(self.manager.location)
        }
        lightFixTimeoutWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: workItem)
    }

    func startLightSession() {
        requestSingleFix { location in
            let startDate = Date()
            if let ud = UserDefaults(suiteName: Self.appGroup) {
                ud.set(true, forKey: "gpsLightSessionActive")
                ud.set(startDate.timeIntervalSince1970, forKey: "gpsLightStartedAt")
                if let location {
                    ud.set(location.coordinate.latitude,  forKey: "gpsLightStartLat")
                    ud.set(location.coordinate.longitude, forKey: "gpsLightStartLon")
                } else {
                    ud.removeObject(forKey: "gpsLightStartLat")
                    ud.removeObject(forKey: "gpsLightStartLon")
                }
            }
            AppLogger.shared.log("GPS-light: Startfix \(location != nil ? "erhalten" : "nicht verfügbar"), Session gestartet", level: .gps)
        }
    }

    /// Beendet die laufende GPS-light-Session (auch nach Prozess-Neustart zwischen Start und
    /// Stopp, dank der oben in der App Group persistierten Startdaten) und liefert die
    /// Luftlinien-Distanz zwischen Start- und Zielfix.
    func stopLightSession(completion: @escaping (_ km: Double, _ startDate: Date?, _ startLoc: CLLocation?, _ endLoc: CLLocation?) -> Void) {
        guard let ud = UserDefaults(suiteName: Self.appGroup), ud.bool(forKey: "gpsLightSessionActive") else {
            completion(0, nil, nil, nil)
            return
        }
        let startDate: Date? = (ud.object(forKey: "gpsLightStartedAt") as? Double).map { Date(timeIntervalSince1970: $0) }
        let startLoc: CLLocation? = {
            guard let lat = ud.object(forKey: "gpsLightStartLat") as? Double,
                  let lon = ud.object(forKey: "gpsLightStartLon") as? Double else { return nil }
            return CLLocation(latitude: lat, longitude: lon)
        }()

        requestSingleFix { [weak self] endLoc in
            _ = self
            ud.set(false, forKey: "gpsLightSessionActive")
            ud.removeObject(forKey: "gpsLightStartedAt")
            ud.removeObject(forKey: "gpsLightStartLat")
            ud.removeObject(forKey: "gpsLightStartLon")
            let km = (startLoc != nil && endLoc != nil) ? startLoc!.distance(from: endLoc!) / 1000.0 : 0
            AppLogger.shared.log("GPS-light: Zielfix \(endLoc != nil ? "erhalten" : "nicht verfügbar"), \(String(format: "%.2f", km)) km Luftlinie", level: .gps)
            completion(km, startDate, startLoc, endLoc)
        }
    }

    /// Beendet eine laufende GPS-light-Session und speichert die Fahrt direkt – mit
    /// Luftlinien-Kilometern statt Route, als eine einzige awaitbare Operation, damit Aufrufer
    /// (Kurzbefehl-Intent, CarPlay-Trennen) erst zurückkehren, wenn die Fahrt tatsächlich
    /// gespeichert ist, statt den Fix-Abruf im Hintergrund zu riskieren.
    /// Unterhalb dieser Luftlinien-Distanz wird keine Fahrt gespeichert – reine
    /// Bluetooth-Verbinden/Trennen-Blips (z. B. kurzzeitiger Verbindungsabbruch im Stand)
    /// erzeugen sonst GPS-Rauschen als vermeintliche Mini-Fahrt ohne echte Strecke.
    private static let lightSessionMinimumKm = 0.1

    static func stopLightSessionAndSave(note: String) async {
        let (km, startDate, startLoc, endLoc): (Double, Date?, CLLocation?, CLLocation?) = await withCheckedContinuation { continuation in
            shared.stopLightSession { km, startDate, startLoc, endLoc in
                continuation.resume(returning: (km, startDate, startLoc, endLoc))
            }
        }
        guard let startDate, km >= lightSessionMinimumKm else {
            if startDate != nil {
                AppLogger.shared.log("GPS-light: Stopp ohne nennenswerte Strecke (\(String(format: "%.3f", km)) km) verworfen, keine Fahrt gespeichert", level: .gps)
            }
            return
        }
        let tripID = saveAutoStoppedTrip(from: "", to: "", km: km, startDate: startDate, endDate: Date(), routeCoordinates: [], note: note)
        AppLogger.shared.log("GPS-light: Fahrt automatisch gestoppt und gespeichert, \(String(format: "%.2f", km)) km Luftlinie", level: .gps)

        // Start-/Zielfix liegen bereits vor (siehe stopLightSession) – Adresse als Kür
        // nachtragen, analog zum Kurzbefehl-Stopp: mit Zeitlimit und eigener Background-Task,
        // damit eine stille Automation ohne Bildschirm das nicht vorzeitig abbricht.
        var geoBgTaskID: UIBackgroundTaskIdentifier = .invalid
        geoBgTaskID = await MainActor.run {
            UIApplication.shared.beginBackgroundTask(withName: "GPSLightAdresse") {
                UIApplication.shared.endBackgroundTask(geoBgTaskID)
            }
        }
        if let geo = await shared.geocodeWithTimeout(startLoc: startLoc, endLoc: endLoc, timeout: 8) {
            updateAutoStoppedTripAddress(id: tripID, from: geo.from, to: geo.to)
            AppLogger.shared.log("GPS-light: Adresse nachträglich ergänzt: \(geo.from) → \(geo.to)", level: .gps)
        } else {
            AppLogger.shared.log("GPS-light: Adressermittlung übersprungen/zu langsam, Platzhalter bleiben stehen", level: .gps)
        }
        await MainActor.run {
            if geoBgTaskID != .invalid { UIApplication.shared.endBackgroundTask(geoBgTaskID) }
        }
    }

    private func writeGPSStateToAppGroup(recording: Bool) {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        AppGroupGPSStateLock.withLock {
            ud.set(recording,      forKey: "gpsIsRecording")
            ud.set(isPaused,       forKey: "gpsIsPaused")
            ud.set(totalKm,        forKey: "gpsKm")
            ud.set(elapsedSeconds, forKey: "gpsElapsed")
            ud.set(currentSpeedKmh, forKey: "gpsSpeedKmh")
            if !recording { ud.removeObject(forKey: "gpsStartedAt") }
            // Start und letzter Punkt für die Rettung, falls iOS den Prozess unterwegs beendet
            // (siehe rescueInterruptedTrip).
            for (prefix, location) in [("gpsStart", locations.first), ("gpsLast", locations.last)] {
                if recording, let location {
                    ud.set(location.coordinate.latitude,  forKey: prefix + "Lat")
                    ud.set(location.coordinate.longitude, forKey: prefix + "Lon")
                } else {
                    ud.removeObject(forKey: prefix + "Lat")
                    ud.removeObject(forKey: prefix + "Lon")
                }
            }
            if recording, let last = locations.last {
                ud.set(last.timestamp.timeIntervalSince1970, forKey: "gpsLastAt")
            } else {
                ud.removeObject(forKey: "gpsLastAt")
            }
        }
        // Live Activity aktualisieren
        if recording {
            Task { @MainActor in LiveActivityManager.shared.update(
                km: self.totalKm, elapsedSeconds: self.elapsedSeconds, speedKmh: self.currentSpeedKmh) }
        }
    }

    // MARK: - iBeacon-Automatik
    // Alternative/Ergänzung zur Bluetooth-Kurzbefehl-Automation für Autos ohne CarPlay: ein
    // Batterie-iBeacon im Auto löst Start/Stopp per Region-Monitoring aus. Läuft komplett
    // parallel zu Bluetooth/CarPlay – alle Quellen teilen sich denselben Sitzungsstatus
    // (gpsIsRecording/gpsLightSessionActive) und blockieren sich dadurch gegenseitig nicht
    // doppelt, genau wie schon zwischen CarPlay und Kurzbefehl.
    private static let beaconRegionIdentifier = "de.tommwagner.fahrtkosten.carBeacon"
    /// Ab dieser Geschwindigkeit gilt "wirklich losgefahren" statt nur kurz am/im Auto gewesen
    /// zu sein (z. B. Kofferraum beladen) – bewusst höher als die 2 km/h-Rauschschwelle beim
    /// laufenden Tracking weiter oben, die nur GPS-Jitter im Stand herausfiltert.
    static let beaconMovementSpeedThreshold: CLLocationSpeed = 2.5   // m/s ≈ 9 km/h
    /// Zweites, vom einzelnen Geschwindigkeitswert unabhängiges Bewegungskriterium: die
    /// zurückgelegte Strecke seit dem ersten Fix in dieser Bewegungsbestätigung. Bei Fahrten
    /// knapp an/unter der Geschwindigkeitsschwelle (z. B. im Stop-and-go hinter einem
    /// langsamen Vorausfahrer mit nur ~10 km/h) liefert GPS bei niedriger Geschwindigkeit sehr
    /// verrauschte Momentanwerte – ein einzelner Fix über der Schwelle kommt dann u. U. nie
    /// zustande, obwohl tatsächlich durchgehend gefahren wird (Bugreport 2026-12-26). Die
    /// Strecke über mehrere Fixe hinweg ist robuster gegen dieses Rauschen als ein einzelner
    /// Momentanwert.
    private static let beaconMovementDistanceThreshold: CLLocationDistance = 60
    /// Wie lange nach Betreten der Beacon-Region auf eine Bewegungsbestätigung gewartet wird,
    /// bevor der Versuch aufgegeben wird (keine Fahrt gestartet).
    private static let beaconMovementTimeout: TimeInterval = 120
    /// Nach Verlassen der Beacon-Region wird nicht sofort gestoppt, sondern erst anhand des
    /// tatsächlichen Abstands zum Fahrzeug entschieden – ein kurzes Signal-Flackern (z. B. an
    /// der Ampel) soll keine laufende Fahrt vorzeitig beenden. Reine Zeitfenster waren dafür zu
    /// unzuverlässig: iOS drosselt das Bluetooth-Scannen im Hintergrund gerade dann stärker,
    /// wenn das Gerät als "stillstehend" gilt, also ausgerechnet im Stand an der Ampel, nicht
    /// beim Fahren. Betritt das iPhone die Region währenddessen erneut, wird der geplante Stopp
    /// verworfen.
    ///
    /// Diese beiden Werte gelten nur noch ohne laufende Standort-Updates (GPS-light, Pause).
    /// Während einer normalen Aufzeichnung entscheidet `beaconExitDecision`.
    private static let beaconExitDistanceThreshold: CLLocationDistance = 100   // Meter
    private static let beaconExitCheckDelay: TimeInterval = 60   // bis zur ersten Abstandsprüfung
    /// Prüfabstand während einer normalen Aufzeichnung (siehe `beaconExitDecision`).
    private static let beaconExitTrackingCheckDelay: TimeInterval = 10
    /// So weit vom letzten Fahrpunkt (≈ Parkplatz) entfernt gilt das Auto als verlassen. Bewusst
    /// klein: Zuhause liegen zwischen Parkplatz und Wohnung oft nur rund 50 m (Tom, 2026-12-30).
    static let beaconParkedDistanceThreshold: CLLocationDistance = 30
    /// So lange muss das Auto stehen, wenn der Abstand allein nicht reicht. Endet die Fahrt an
    /// einer langen Ampel doch einmal zu früh, führt AutoTripMerge die Teile wieder zusammen.
    static let beaconStandstillDuration: TimeInterval = 45
    /// Kürzere Standzeit beim Öffnen der App – dann wartet der Nutzer meist auf seine Fahrt.
    static let beaconStandstillDurationOnAppOpen: TimeInterval = 10
    /// Ältere Fixe sagen nichts darüber aus, ob gerade noch gefahren wird.
    static let beaconFreshFixMaxAge: TimeInterval = 15
    /// Frist für einen frischen Fix, wenn die Bewegungsbestätigung erst nach einer
    /// Suspendierung weiterläuft und ihr Zeitlimit dabei längst überschritten ist.
    private static let beaconLateWakeGrace: TimeInterval = 10
    /// Sicherheitsnetz: spätestens nach dieser Zeit wird so oder so gestoppt, auch ohne
    /// verlässlichen Standort-Fix (z. B. Tiefgarage) oder bei dauerhaft zu geringem Abstand.
    private static let beaconExitMaxGraceSeconds: TimeInterval = 180
    /// Kehrt das Telefon innerhalb dieser Zeit seit dem ERSTEN Austritt einer Austritts-Serie
    /// wieder zum Beacon zurück, wird die laufende Fahrt einfach fortgesetzt (Toleranz für
    /// wackeliges Bluetooth, z. B. an der Ampel oder im Funkloch, UND für mehrere kurze
    /// Erledigungen dicht hintereinander, z. B. Briefe einwerfen: kurz aussteigen, Handy bleibt
    /// in der Hosentasche, gleich wieder einsteigen und weiterfahren – das darf die Fahrt nicht
    /// sofort beenden). Jeder einzelne Austritt setzt für sich genommen nur einen eigenen
    /// 60s/180s-Timer – mehrere kurze Aussetzer hintereinander könnten diese sonst unbegrenzt
    /// oft zurücksetzen (jeder erneute Eintritt hebt den jeweils laufenden Timer auf) und so
    /// auch einen echten mehrminütigen Stopp mit Erledigung dazwischen (z. B. kurzer Kunden-
    /// termin) als eine einzige durchgehende Fahrt erscheinen lassen, mit Start = Ziel
    /// (Kundenanfrage 2026-12-23). Deshalb zählt die Serie ab dem ersten Austritt, unabhängig
    /// von zwischenzeitlichen kurzen Rückkehren – 2 Minuten sind laut Kundenvorgabe lang genug
    /// für Briefe-einwerfen-artige Kurzstopps, aber kurz genug, um einen tatsächlichen Ausstieg
    /// mit Entfernen vom Fahrzeug zuverlässig als Fahrtende zu erkennen.
    private static let beaconExitStreakMaxDuration: TimeInterval = 120   // 2 Minuten
    /// Zeitfenster für die optionale Nähe-Prüfung direkt nach Regionseintritt – bewusst kurz,
    /// da Ranging im Hintergrund nach einem Region-Enter nur für wenige Sekunden zuverlässig
    /// läuft, bevor iOS es wieder einstellt (anders als die durchgehende Standortaktualisierung
    /// bei der Bewegungsbestätigung danach, die ein eigenes Hintergrund-Zeitfenster hat).
    private static let beaconProximityTimeout: TimeInterval = 8

    private var beaconAwaitingMovementConfirmation = false
    /// Genaue Fixe seit Beginn der Bewegungsbestätigung.
    private var beaconMovementFixes: [CLLocation] = []
    /// Letzte Regionsmeldung: false nach einem Austritt ohne Rückkehr.
    private var beaconInRange = true
    /// Nur bei vom Beacon gestarteten Fahrten gesetzt, `pending` bis die Aufzeichnung läuft.
    private var beaconTripCheck: BeaconTripCheck?
    private var pendingBeaconTripCheck: BeaconTripCheck?
    private static let beaconTripCheckKey = "gpsBeaconTripCheck"
    private var beaconMovementTimeoutWorkItem: DispatchWorkItem?
    private var beaconMovementBgTaskID: UIBackgroundTaskIdentifier = .invalid
    private var beaconMovementConfirmationStartedAt: Date?
    private var beaconMovementSavedDistanceFilter: CLLocationDistance?
    private var beaconMovementFixCount = 0
    private let beaconKeepAlive = BeaconKeepAlive()
    /// Eigenes Flag statt UIApplication.applicationState: updateBeaconMonitoring() läuft auch in
    /// FahrtkostenApp.init, dort ist UIApplication noch nicht bereit.
    private var appIsInForeground = false
    /// Beacon wurde erkannt, während der Wachhalter nicht lief (Prozess von iOS im Hintergrund
    /// neu gestartet) – beim nächsten Öffnen der App wird die Erkennung neu angestoßen.
    private var beaconEnteredWithoutKeepAlive = false
    private var beaconExitPending = false
    /// Kennung des aktuellen Austritts – Prüfungen und Sicherheitsnetz eines früheren, durch
    /// Rückkehr erledigten Austritts dürfen den aktuellen nicht vorzeitig beenden.
    private var beaconExitGeneration = 0
    /// Zeitpunkt des ERSTEN Austritts einer laufenden Austritts-Serie (siehe
    /// beaconExitStreakMaxDuration) – bleibt über mehrere kurze Austritt/Eintritt-Zyklen hinweg
    /// bestehen, bis entweder die Fahrt regulär beendet oder die Serie durch eine Rückkehr
    /// innerhalb der Toleranzzeit aufgelöst wird.
    private var beaconExitStreakStart: Date?
    /// GPS-light-Status zum Zeitpunkt des ERSTEN Austritts einer Serie – für den erzwungenen
    /// Abschluss bei Rückkehr nach Ablauf von beaconExitStreakMaxDuration (siehe
    /// handleBeaconEnter), wenn kein frischer handleBeaconExit-Aufruf mehr stattfindet.
    private var beaconExitWasLight = false
    private var beaconRangingTimeoutWorkItem: DispatchWorkItem?
    private var monitoredBeaconConstraint: CLBeaconIdentityConstraint?

    /// (Re-)konfiguriert das Region-Monitoring anhand der Einstellungen – aufzurufen bei
    /// App-Start und jedes Mal, wenn der Nutzer die iBeacon-Einstellungen ändert.
    func updateBeaconMonitoring() {
        for region in manager.monitoredRegions where region.identifier == Self.beaconRegionIdentifier {
            manager.stopMonitoring(for: region)
        }
        monitoredBeaconConstraint = nil
        let ud = UserDefaults.standard
        guard ud.bool(forKey: "ibeaconAutomatikEnabled"),
              let uuid = UUID(uuidString: ud.string(forKey: "ibeaconUUID") ?? "") else {
            beaconKeepAlive.stop()
            beaconEnteredWithoutKeepAlive = false
            return
        }
        let majorStr = ud.string(forKey: "ibeaconMajor") ?? ""
        let minorStr = ud.string(forKey: "ibeaconMinor") ?? ""
        let constraint: CLBeaconIdentityConstraint
        if let major = UInt16(majorStr), let minor = UInt16(minorStr) {
            constraint = CLBeaconIdentityConstraint(uuid: uuid, major: major, minor: minor)
        } else if let major = UInt16(majorStr) {
            constraint = CLBeaconIdentityConstraint(uuid: uuid, major: major)
        } else {
            constraint = CLBeaconIdentityConstraint(uuid: uuid)
        }
        monitoredBeaconConstraint = constraint
        startBeaconKeepAliveIfPossible()
        let region = CLBeaconRegion(beaconIdentityConstraint: constraint, identifier: Self.beaconRegionIdentifier)
        region.notifyOnEntry = true
        region.notifyOnExit  = true
        manager.startMonitoring(for: region)
        // Fragt den aktuellen Zustand aktiv ab, statt nur auf eine künftige didEnter-/
        // didExitRegion-Transition zu warten: Nach einem Prozess-Neustart während einer Fahrt
        // (iOS hat den vorherigen Prozess beendet) würde sonst eine bereits erfolgte Ausfahrt
        // aus der kurzen Beacon-Reichweite nie nachträglich erkannt, solange keine neue
        // Transition mehr stattfindet – die Fahrt bliebe für immer offen (Bugreport 2026-12-26).
        manager.requestState(for: region)
        AppLogger.shared.log("iBeacon: Region-Monitoring gestartet (\(uuid.uuidString))", level: .gps)
    }

    private func startBeaconKeepAliveIfPossible() {
        guard monitoredBeaconConstraint != nil else { return }
        guard appIsInForeground else {
            if !beaconKeepAlive.isRunning { beaconKeepAlive.start(inForeground: false) }
            return
        }
        beaconKeepAlive.start(inForeground: true)
        // Für den Hinweis in planKeepAliveReminder(); fragt nur beim ersten Mal nach.
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        }
    }

    private static let keepAliveNotificationID = "beaconKeepAliveMissing"
    private static let keepAliveNotificationMinInterval: TimeInterval = 30 * 60

    /// Beacon-Kontakt in einem von iOS neu gestarteten Prozess: Normalerweise läuft die
    /// Fahrterkennung ohne Zutun weiter (siehe BeaconKeepAlive). Hält iOS die App trotzdem an,
    /// kann sie sich nicht mehr selbst melden – der Hinweis zum Öffnen wird deshalb vorab geplant
    /// und wieder zurückgenommen, sobald feststeht, dass die App weiterläuft.
    private func planKeepAliveReminder() {
        beaconEnteredWithoutKeepAlive = true
        let started = Date()
        let key = "beaconKeepAliveNotifiedAt"
        let last = UserDefaults.standard.double(forKey: key)
        let mayNotify = started.timeIntervalSince1970 - last >= Self.keepAliveNotificationMinInterval
        if mayNotify {
            UserDefaults.standard.set(started.timeIntervalSince1970, forKey: key)
            let content = UNMutableNotificationContent()
            content.title = "Auto erkannt"
            content.body = "Bitte öffne die App kurz, damit deine Fahrt aufgezeichnet wird."
            content.sound = .default
            UNUserNotificationCenter.current().add(UNNotificationRequest(
                identifier: Self.keepAliveNotificationID, content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: BeaconKeepAlive.suspensionCheckDelay + 15, repeats: false)
            ))
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + BeaconKeepAlive.suspensionCheckDelay) { [weak self] in
            guard let self, self.beaconEnteredWithoutKeepAlive else { return }
            let elapsed = Date().timeIntervalSince(started)
            guard elapsed < BeaconKeepAlive.suspensionCheckDelay + 10 else {
                AppLogger.shared.log("iBeacon: App wurde trotz Fortsetzung angehalten (Prüfung erst nach \(Int(elapsed))s)\(mayNotify ? ", Hinweis zum Öffnen der App gesendet" : "")", level: .gps)
                return
            }
            self.beaconEnteredWithoutKeepAlive = false
            self.beaconKeepAlive.confirmNotSuspended()
            if mayNotify { UserDefaults.standard.removeObject(forKey: key) }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.keepAliveNotificationID])
            AppLogger.shared.log("iBeacon: App läuft im Hintergrund weiter, kein Öffnen nötig", level: .gps)
        }
    }

    private func resumeBeaconDetectionAfterColdStart() {
        guard beaconEnteredWithoutKeepAlive, beaconKeepAlive.isRunning else { return }
        beaconEnteredWithoutKeepAlive = false
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.keepAliveNotificationID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [Self.keepAliveNotificationID])
        guard !isActive, !isLightSessionActive else { return }
        AppLogger.shared.log("iBeacon: App geöffnet, Fahrterkennung wird neu gestartet", level: .gps)
        if beaconAwaitingMovementConfirmation {
            // Volle Wartezeit ab jetzt – der alte Zeitpunkt lag vor dem Anhalten der App.
            endBeaconMovementConfirmation()
            beginBeaconMovementConfirmation()
        } else if let region = manager.monitoredRegions.first(where: { $0.identifier == Self.beaconRegionIdentifier }) {
            manager.requestState(for: region)
        }
    }

    /// Fordert "Immer"-Standortzugriff an, falls noch nicht erteilt – nötig, damit das
    /// Region-Monitoring die App auch aus dem beendeten Zustand aufwecken kann. Ohne das würde
    /// Betreten/Verlassen nur erkannt, solange die App ohnehin schon (im Hintergrund) läuft.
    func requestAlwaysAuthorizationIfNeeded() {
        guard manager.authorizationStatus == .authorizedWhenInUse
            || manager.authorizationStatus == .notDetermined else { return }
        manager.requestAlwaysAuthorization()
    }

    private func handleBeaconEnter() {
        var forcedRestart = false
        if beaconExitPending, let streakStart = beaconExitStreakStart,
           Date().timeIntervalSince(streakStart) >= Self.beaconExitStreakMaxDuration {
            clearBeaconExit()
            AppLogger.shared.log("iBeacon: Rückkehr nach mehr als \(Int(Self.beaconExitStreakMaxDuration / 60)) Minuten ohne Fahrzeugkontakt – vorherige Fahrt wird beendet, neue Fahrt startet separat", level: .gps)
            finalizeBeaconTrip(wasLight: beaconExitWasLight)
            forcedRestart = true
        } else {
            clearBeaconExit()
        }
        // isActive ist hier bei forcedRestart noch true (finalizeBeaconTrip beendet die Fahrt
        // nur asynchron) – der Eintritt soll trotzdem ganz normal eine neue Fahrt anstoßen,
        // statt auf den regulären Guard unten zu laufen.
        guard forcedRestart || (!isActive && !isLightSessionActive && !beaconAwaitingMovementConfirmation
              && beaconRangingTimeoutWorkItem == nil) else {
            // Bisher stillschweigend ignoriert – z. B. wenn eine vorherige Fahrt nie sauber
            // gestoppt wurde (hängengebliebener Zustand), würde jeder weitere Region-Eintritt
            // sonst spurlos verpuffen und wie eine nicht erkannte Automation aussehen.
            AppLogger.shared.log("iBeacon: Region-Eintritt ignoriert (isActive=\(isActive), GPS-light aktiv=\(isLightSessionActive), wartet schon auf Bewegung=\(beaconAwaitingMovementConfirmation), Ranging läuft=\(beaconRangingTimeoutWorkItem != nil)), Berechtigung: \(authStatus.logText)", level: .gps)
            return
        }
        if !appIsInForeground, !beaconEnteredWithoutKeepAlive,
           !beaconKeepAlive.isRunning || beaconKeepAlive.needsSuspensionCheck {
            planKeepAliveReminder()
        }
        if UserDefaults.standard.bool(forKey: "ibeaconProximityCheckEnabled"),
           let constraint = monitoredBeaconConstraint {
            AppLogger.shared.log("iBeacon: Region betreten, prüfe Nähe (.immediate), Berechtigung: \(authStatus.logText)", level: .gps)
            // GPS sofort starten statt erst nach der Nähe-Prüfung: iOS lässt der App nach dem
            // Aufwecken nur rund 10 Sekunden, 8 davon verbrauchte bisher allein das Ranging. Bei
            // forcedRestart läuft die alte Aufzeichnung noch, dort startet GPS wie bisher später.
            if !forcedRestart { startBeaconLocationUpdates() }
            manager.startRangingBeacons(satisfying: constraint)
            let timeout = DispatchWorkItem { [weak self] in
                guard let self, self.beaconRangingTimeoutWorkItem != nil else { return }
                self.beaconRangingTimeoutWorkItem = nil
                self.manager.stopRangingBeacons(satisfying: constraint)
                // Hintergrund-Ranging nach einem Region-Enter liefert in der Praxis fast nie
                // rechtzeitig einen .immediate-Fix (iOS drosselt es fast sofort wieder, siehe
                // Kommentar bei beaconProximityTimeout) – ein reines Verwerfen hier verschluckt
                // dadurch fast jede echte Fahrt lautlos (Bugreport 2026-12-21: iBeacon-Fahrt
                // weder angezeigt noch gespeichert, 14 von 15 Regionseintritten an einem Tag
                // betroffen). Die Nähe-Prüfung dient daher nur als schneller Vorab-Filter, wenn
                // sie rechtzeitig anschlägt – schlägt sie fehl, zählt trotzdem ganz normal die
                // Bewegungsbestätigung wie ohne die Option.
                AppLogger.shared.log("iBeacon: Keine Nähe (.immediate) im Zeitfenster erkannt, prüfe trotzdem auf Bewegung (Fallback)", level: .gps)
                self.beginBeaconMovementConfirmation()
            }
            beaconRangingTimeoutWorkItem = timeout
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.beaconProximityTimeout, execute: timeout)
        } else {
            beginBeaconMovementConfirmation()
        }
    }

    /// Darf mehrfach aufgerufen werden (Region-Eintritt und Beginn der Bewegungsbestätigung).
    private func startBeaconLocationUpdates() {
        // Ohne dieses Flag liefert iOS keine weiteren Standort-Updates mehr, sobald die App nach
        // dem kurzen Aufweck-Fenster durch den Beacon-Eintritt wieder in den Hintergrund fällt –
        // die Bewegungsbestätigung würde dann praktisch nie eintreffen (siehe requestAndStart(),
        // das dasselbe Flag erst NACH erfolgreicher Bestätigung setzt).
        manager.allowsBackgroundLocationUpdates = true
        // Ohne sichtbaren Hinweis suspendiert iOS Apps eher, die GPS erst im Hintergrund starten.
        manager.showsBackgroundLocationIndicator = true
        // Steht das Fahrzeug noch, kommt mit dem sonst üblichen distanceFilter=10 nach dem
        // ersten Fix schlicht kein weiteres Update mehr rein, solange sich nichts um 10m bewegt
        // – iOS stuft die App dadurch als nicht mehr aktiv nutzend ein und suspendiert sie, der
        // Bewegungs-Timeout läuft dann teils erst nach mehreren Minuten statt nach 120s
        // (Bugreport 2026-12-28: echte Fahrt dadurch komplett verloren). Während der
        // Bewegungsbestätigung deshalb durchgehende Updates ohne Distanzschwelle, danach wieder
        // der gesicherte ursprüngliche Wert.
        if beaconMovementSavedDistanceFilter == nil {
            beaconMovementSavedDistanceFilter = manager.distanceFilter
        }
        manager.distanceFilter = kCLDistanceFilterNone
        manager.startUpdatingLocation()
    }

    private func beginBeaconMovementConfirmation() {
        guard !beaconAwaitingMovementConfirmation else { return }
        AppLogger.shared.log("iBeacon: warte auf Bewegungsbestätigung, Berechtigung: \(authStatus.logText)", level: .gps)
        beaconAwaitingMovementConfirmation = true
        beaconMovementConfirmationStartedAt = Date()
        beaconMovementFixCount = 0
        startBeaconLocationUpdates()
        beaconMovementFixes = []
        // Bleibt über das GESAMTE Bewegungsfenster aktiv, nicht nur für die ersten Sekunden bis
        // zum ersten Fix: Ein einzelner früher Fix reichte iOS zeitweise nicht aus, um die App
        // durchgehend wach zu halten, wenn der GPS-Empfang direkt danach kurz aussetzt (z. B.
        // GPS-Lücke in der Nähe des Hauses) – die App wurde dann trotzdem zwischenzeitlich
        // suspendiert, `didUpdateLocations` kam nicht mehr an, und der 120s-Timeout lief erst
        // Minuten später, nachdem ein zufälliges anderes Beacon-Ereignis die App kurz aufgeweckt
        // hatte – eine echte, laufende Fahrt ging dabei komplett verloren (Bugreport 2026-12-28).
        endBeaconMovementBackgroundTask()
        beaconMovementBgTaskID = UIApplication.shared.beginBackgroundTask(withName: "BeaconBewegungsbestaetigung") { [weak self] in
            self?.endBeaconMovementBackgroundTask()
        }
        let timeout = DispatchWorkItem { [weak self] in
            guard let self, self.beaconAwaitingMovementConfirmation else { return }
            let elapsed = Date().timeIntervalSince(self.beaconMovementConfirmationStartedAt ?? Date())
            guard elapsed > Self.beaconMovementTimeout + Self.beaconLateWakeGrace else {
                self.discardBeaconMovementConfirmation()
                return
            }
            // Deutlich zu spät = die App war suspendiert. Statt blind zu verwerfen, kurz auf
            // einen frischen Fix warten: Wird gerade gefahren, startet die Fahrt noch.
            AppLogger.shared.log("iBeacon: Bewegungs-Timeout erst nach \(Int(elapsed))s ausgeführt (App war suspendiert), warte \(Int(Self.beaconLateWakeGrace))s auf frischen Fix", level: .gps)
            let lateTimeout = DispatchWorkItem { [weak self] in
                guard let self, self.beaconAwaitingMovementConfirmation else { return }
                self.discardBeaconMovementConfirmation()
            }
            self.beaconMovementTimeoutWorkItem = lateTimeout
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.beaconLateWakeGrace, execute: lateTimeout)
        }
        beaconMovementTimeoutWorkItem = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.beaconMovementTimeout, execute: timeout)
    }

    /// Bricht eine laufende Bewegungsbestätigung ab (keine Bewegung erkannt) – sowohl vom
    /// regulär geplanten Timeout als auch von der Echtzeit-Fallback-Prüfung in
    /// didUpdateLocations aus aufgerufen (Bugreport 2026-12-28: Der geplante Timeout allein kam
    /// teils erst Minuten zu spät an, wenn der Prozess zwischenzeitlich suspendiert war).
    private func discardBeaconMovementConfirmation() {
        let elapsed = Int(Date().timeIntervalSince(beaconMovementConfirmationStartedAt ?? Date()))
        endBeaconMovementConfirmation()
        manager.showsBackgroundLocationIndicator = false
        AppLogger.shared.log("iBeacon: Keine Bewegung erkannt, Start verworfen (vermutlich nur kurz am Auto) – nach \(elapsed)s, \(beaconMovementFixCount) Standort-Fixe", level: .gps)
    }

    private func endBeaconMovementConfirmation() {
        beaconAwaitingMovementConfirmation = false
        beaconMovementConfirmationStartedAt = nil
        beaconMovementFixes = []
        beaconMovementTimeoutWorkItem?.cancel()
        beaconMovementTimeoutWorkItem = nil
        manager.stopUpdatingLocation()
        restoreDistanceFilterAfterBeaconMovementConfirmation()
        endBeaconMovementBackgroundTask()
    }

    private func confirmBeaconMovement(detail: String) {
        endBeaconMovementConfirmation()
        AppLogger.shared.log("iBeacon: Bewegung bestätigt (\(detail)), starte Fahrt\(beaconInRange ? "" : " vorläufig, Beacon gerade nicht in Reichweite")", level: .gps)
        pendingBeaconTripCheck = BeaconTripCheck(startedAt: Date(), beaconInRange: beaconInRange)
        if !beaconInRange { scheduleBeaconTripCheck() }
        Task {
            _ = try? await GPSFahrtStartenIntent().perform()
            self.pendingBeaconTripCheck = nil
        }
    }

    // MARK: - Fährt der Beacon wirklich mit? (siehe BeaconTripCheck)

    private func loadBeaconTripCheck() -> BeaconTripCheck? {
        UserDefaults(suiteName: Self.appGroup)?.data(forKey: Self.beaconTripCheckKey)
            .flatMap { try? JSONDecoder().decode(BeaconTripCheck.self, from: $0) }
    }

    private func storeBeaconTripCheck(_ check: BeaconTripCheck?) {
        let ud = UserDefaults(suiteName: Self.appGroup)
        if let check, let data = try? JSONEncoder().encode(check) {
            ud?.set(data, forKey: Self.beaconTripCheckKey)
        } else {
            ud?.removeObject(forKey: Self.beaconTripCheckKey)
        }
    }

    private func updateBeaconTripCheck(_ change: (inout BeaconTripCheck) -> Void) {
        if let old = beaconTripCheck {
            guard !old.confirmed else { return }
            var check = old
            change(&check)
            guard check != old else { return }
            beaconTripCheck = check
            storeBeaconTripCheck(check)
            if check.confirmed {
                AppLogger.shared.log("iBeacon: Beacon fährt mit, Fahrt bestätigt", level: .gps)
                stopBeaconTripRanging()
            }
        } else if pendingBeaconTripCheck != nil {
            change(&pendingBeaconTripCheck!)
        } else if !isActive, var check = loadBeaconTripCheck() {
            change(&check)   // Fahrt eines von iOS beendeten Prozesses
            storeBeaconTripCheck(check)
        }
    }

    private func beaconContact() {
        beaconInRange = true
        let location = isTracking ? locations.last : manager.location
        let fresh = location.flatMap { Date().timeIntervalSince($0.timestamp) <= Self.beaconFreshFixMaxAge ? $0 : nil }
        updateBeaconTripCheck { $0.beaconSeen(at: fresh) }
    }

    private func beaconContactLost() {
        let location = isTracking ? locations.last : nil
        let lastDriving = locations.last(where: { $0.speed >= Self.beaconMovementSpeedThreshold })?.timestamp
        updateBeaconTripCheck { $0.beaconLost(at: location, lastDrivingAt: isTracking ? lastDriving : nil, now: Date()) }
        scheduleBeaconTripCheck()
    }

    private func scheduleBeaconTripCheck() {
        DispatchQueue.main.asyncAfter(deadline: .now() + BeaconTripCheck.maxLostDuration + 1) { [weak self] in
            self?.discardTripInOtherCar()
        }
    }

    /// Läuft zusätzlich bei jedem Standort-Update, falls der Timer durch Anhalten der App ausfiel.
    private func discardTripInOtherCar() {
        guard isActive, beaconTripCheck?.verdict(now: Date()) == .otherCar else { return }
        discardBeaconTrip(reason: "Beacon ist nicht mitgefahren, vermutlich anderes Auto")
    }

    private func discardBeaconTrip(reason: String) {
        clearBeaconExit()
        let (km, _, _) = stopImmediately()
        AppLogger.shared.log("iBeacon: Aufzeichnung verworfen (\(reason)), \(String(format: "%.2f", km)) km", level: .gps)
    }

    /// Will auch eine andere Quelle (Nutzer, CarPlay, Kurzbefehl) diese Fahrt, nicht mehr verwerfen.
    func adoptBeaconTrip() {
        guard beaconTripCheck != nil else { return }
        endBeaconTripCheck()
        storeBeaconTripCheck(nil)
    }

    private func endBeaconTripCheck() {
        guard beaconTripCheck != nil else { return }
        beaconTripCheck = nil
        stopBeaconTripRanging()
    }

    private func stopBeaconTripRanging() {
        guard beaconRangingTimeoutWorkItem == nil, let constraint = monitoredBeaconConstraint else { return }
        manager.stopRangingBeacons(satisfying: constraint)
    }

    private func restoreDistanceFilterAfterBeaconMovementConfirmation() {
        if let saved = beaconMovementSavedDistanceFilter {
            manager.distanceFilter = saved
        }
        beaconMovementSavedDistanceFilter = nil
    }

    private func endBeaconMovementBackgroundTask() {
        guard beaconMovementBgTaskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(beaconMovementBgTaskID)
        beaconMovementBgTaskID = .invalid
    }

    /// Prüft, ob laut App Group noch eine Kurzbefehl-Fahrt als aktiv markiert ist, obwohl dieser
    /// Prozess selbst nichts von einer laufenden Aufzeichnung weiß (isActive=false) – das
    /// bedeutet, iOS hat den vorherigen Prozess zwischen Start und jetzt beendet. Stoppt die
    /// Fahrt in diesem Fall genauso wie ein regulärer Kurzbefehl-Stopp (Rettung aus den
    /// laufend mitgeschriebenen gpsKm/gpsStartedAt-Werten), statt sie für immer offen zu
    /// lassen (Bugreport 2026-12-26).
    private func recoverOrphanedBeaconTripIfNeeded() {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        let isRecording = AppGroupGPSStateLock.withLock { ud.bool(forKey: "gpsIsRecording") }
        guard isRecording else { return }
        AppLogger.shared.log("iBeacon: keine Aufzeichnung in diesem Prozess bekannt, aber laut App Group noch eine Fahrt aktiv – stoppe verwaiste Fahrt", level: .gps)
        Task { _ = try? await GPSFahrtStoppenIntent().perform() }
    }

    enum BeaconExitDecision: Equatable {
        case stop(reason: String)
        case keepWaiting(reason: String)
    }

    /// Entscheidet nach Verlassen der Beacon-Region, ob das Auto abgestellt wurde. Beendet wird,
    /// sobald das Telefon weit genug vom letzten Fahrpunkt entfernt ist ODER das Auto lange genug
    /// steht. Bezugspunkt ist der letzte Fix mit Fahrgeschwindigkeit, nicht die Position beim
    /// Regions-Austritt: iOS meldet den Austritt verzögert, dann ist man oft schon im Haus.
    static func beaconExitDecision(fixes: [CLLocation], now: Date, standstill: TimeInterval) -> BeaconExitDecision {
        guard let last = fixes.last, now.timeIntervalSince(last.timestamp) <= beaconFreshFixMaxAge else {
            return .keepWaiting(reason: "kein frischer Standort-Fix")
        }
        guard last.speed < beaconMovementSpeedThreshold else {
            return .keepWaiting(reason: "noch in Fahrt")
        }
        guard let lastDriving = fixes.last(where: { $0.speed >= beaconMovementSpeedThreshold }) ?? fixes.first else {
            return .keepWaiting(reason: "kein Fahrpunkt bekannt")
        }
        let standingFor = now.timeIntervalSince(lastDriving.timestamp)
        let distance = last.distance(from: lastDriving)
        if standingFor >= beaconStandstillDurationOnAppOpen,
           last.horizontalAccuracy <= beaconParkedDistanceThreshold,
           distance >= beaconParkedDistanceThreshold {
            return .stop(reason: "\(Int(distance))m vom letzten Fahrpunkt entfernt")
        }
        if standingFor >= standstill {
            return .stop(reason: "Auto steht seit \(Int(standingFor))s")
        }
        return .keepWaiting(reason: "steht erst seit \(Int(standingFor))s, \(Int(distance))m entfernt")
    }

    private func clearBeaconExit() {
        // distanceFilter nur zurücksetzen, wenn ihn nicht gerade die CarPlay-Gnadenfrist braucht.
        if beaconExitPending, carPlayAutoStopSavedDistanceFilter == nil {
            manager.distanceFilter = 10
        }
        beaconExitPending = false
        beaconExitStreakStart = nil
        beaconExitGeneration += 1
    }

    /// Öffnet der Nutzer nach dem Abstellen die App, soll die Fahrt sofort erscheinen.
    private func finishBeaconTripIfParkedOnAppOpen() {
        guard beaconExitPending, isTracking, !beaconExitWasLight,
              case .stop(let reason) = Self.beaconExitDecision(
                fixes: locations, now: Date(), standstill: Self.beaconStandstillDurationOnAppOpen
              ) else { return }
        clearBeaconExit()
        AppLogger.shared.log("iBeacon: App geöffnet und Fahrzeug abgestellt (\(reason)), stoppe Fahrt", level: .gps)
        finalizeBeaconTrip(wasLight: false)
    }

    /// Prüft in `beaconExitCheckDelay`-Abständen wiederholt den Abstand zum Fahrzeug, statt nur
    /// einmalig – bleibt der erste Check mangels verlässlichem Fix ergebnislos (z. B. Tiefgarage,
    /// Funkloch), musste bisher bis zum harten `beaconExitMaxGraceSeconds`-Sicherheitsnetz
    /// gewartet werden, auch wenn ein zweiter Versuch dazwischen längst eine klare Antwort
    /// geliefert hätte (Analyse 2026-12-26). Endet implizit, sobald `beaconExitPending` durch
    /// eine Rückkehr (handleBeaconEnter), einen bestätigten Stopp oder das Sicherheitsnetz
    /// zurückgesetzt wird.
    private func scheduleBeaconExitDistanceCheck(wasLight: Bool, exitLocation: CLLocation?) {
        let generation = beaconExitGeneration
        let delay = isTracking && !wasLight ? Self.beaconExitTrackingCheckDelay : Self.beaconExitCheckDelay
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, self.beaconExitPending, self.beaconExitGeneration == generation else { return }
            guard self.isActive || self.isLightSessionActive else {
                self.clearBeaconExit()   // Fahrt wurde inzwischen anderweitig beendet
                return
            }

            // Während einer laufenden Aufzeichnung NICHT requestSingleFix() verwenden: das würde
            // über lightFixCompletion die eingehenden Standort-Updates abfangen und von der
            // Routenaufzeichnung fernhalten (Bugreport 2026-12-20: 0 km/1 Punkt). Die laufenden
            // Fixe reichen für die Entscheidung aus.
            if self.isTracking, !wasLight {
                switch Self.beaconExitDecision(fixes: self.locations, now: Date(), standstill: Self.beaconStandstillDuration) {
                case .keepWaiting(let reason):
                    AppLogger.shared.log("iBeacon: Fahrt läuft weiter (\(reason)), prüfe in \(Int(Self.beaconExitTrackingCheckDelay))s erneut", level: .gps)
                    self.scheduleBeaconExitDistanceCheck(wasLight: wasLight, exitLocation: exitLocation)
                case .stop(let reason):
                    self.clearBeaconExit()
                    AppLogger.shared.log("iBeacon: Fahrzeug abgestellt (\(reason)), stoppe Fahrt", level: .gps)
                    self.finalizeBeaconTrip(wasLight: wasLight)
                }
                return
            }

            func evaluate(_ fix: CLLocation?) {
                guard self.beaconExitPending, self.beaconExitGeneration == generation else { return }
                // Das Auto (mit Telefon darin) legt bei echter Fahrt in den 60s bis zu dieser
                // Prüfung meist schon selbst >100m zurück – ein reines Bluetooth-Aussetzer
                // (Funkloch, Tunnel) sähe dann fälschlich wie "Nutzer hat das Auto verlassen"
                // aus und beendete die Fahrt mitten in der Fahrt (Bugreport 2026-12-19: 0,54-km-
                // Phantomfahrt nach 28s Fahrzeit). Ein frischer Fix mit klarer Fahrgeschwindigkeit
                // zeigt zuverlässiger, dass noch gefahren wird, als der reine Abstand zur letzten
                // bekannten Position.
                let stillMoving = (fix?.speed ?? -1) >= Self.beaconMovementSpeedThreshold
                let stillNear: Bool
                if stillMoving {
                    stillNear = true
                } else if let exitLocation, let fix {
                    stillNear = fix.distance(from: exitLocation) < Self.beaconExitDistanceThreshold
                } else {
                    stillNear = true   // kein verlässlicher Fix, lieber erneut prüfen
                }
                if stillNear {
                    AppLogger.shared.log("iBeacon: noch unter \(Int(Self.beaconExitDistanceThreshold))m entfernt, noch in Fahrt, oder kein Fix – prüfe in \(Int(Self.beaconExitCheckDelay))s erneut", level: .gps)
                    self.scheduleBeaconExitDistanceCheck(wasLight: wasLight, exitLocation: exitLocation)
                    return
                }
                self.clearBeaconExit()
                AppLogger.shared.log("iBeacon: Abstand zum Fahrzeug bestätigt, stoppe Fahrt", level: .gps)
                self.finalizeBeaconTrip(wasLight: wasLight)
            }

            self.requestSingleFix(timeout: 10) { fix in evaluate(fix) }
        }
    }

    private func handleBeaconExit() {
        // Die kurze Bluetooth-Reichweite eines Fahrzeug-Beacons wird beim tatsächlichen
        // Losfahren oft schon verlassen, bevor CoreLocation überhaupt einen Standort-Fix mit
        // ausreichender Geschwindigkeit liefern konnte (siehe beginBeaconMovementConfirmation,
        // GPS-Kaltstart in Tiefgarage/zwischen Gebäuden). Das Verlassen der Region ist dabei
        // eher ein Indiz FÜR eine echte Fahrt als dagegen – ein sofortiger Abbruch an dieser
        // Stelle verschluckt dadurch gerade die Fahrten, bei denen alles wie vorgesehen abläuft,
        // nur eben etwas langsamer als die 8s-Nähe-Prüfung bzw. bevor ein schneller Fix da ist
        // (Bugreport 2026-12-23: erste Fahrt des Tages nicht erkannt, Region nach 59s verlassen,
        // während noch auf Bewegungsbestätigung gewartet wurde). Einziges verlässliches
        // Abbruchkriterium bleibt daher der Bewegungs-Timeout in beginBeaconMovementConfirmation
        // (keine ausreichende Geschwindigkeit innerhalb von 120s) – das Verlassen der Region
        // selbst bricht weder die Nähe-Prüfung noch die Bewegungsbestätigung mehr ab.
        if let constraint = monitoredBeaconConstraint, beaconRangingTimeoutWorkItem != nil {
            beaconRangingTimeoutWorkItem?.cancel()
            beaconRangingTimeoutWorkItem = nil
            manager.stopRangingBeacons(satisfying: constraint)
            AppLogger.shared.log("iBeacon: Region verlassen während Nähe-Prüfung, prüfe trotzdem auf Bewegung", level: .gps)
            beginBeaconMovementConfirmation()
            return
        }
        if beaconAwaitingMovementConfirmation {
            AppLogger.shared.log("iBeacon: Region verlassen während Bewegungsbestätigung wartet, Bestätigung läuft weiter", level: .gps)
            return
        }
        guard isActive || isLightSessionActive else {
            // Dieser Prozess kennt keine laufende Aufzeichnung (isActive=false) – das ist genau
            // der Fall, wenn iOS den Prozess zwischen Start und diesem Beacon-Austritt beendet
            // und für das Austritts-Ereignis neu gestartet hat: die frische LocationTracker-
            // Instanz hat kein isActive mehr, obwohl laut App Group noch eine Kurzbefehl-Fahrt
            // läuft. Ohne diese Prüfung verpufft der Austritt hier spurlos, die Fahrt bliebe für
            // immer "aktiv" und würde nie gespeichert (Bugreport 2026-12-26).
            recoverOrphanedBeaconTripIfNeeded()
            return
        }
        beaconExitPending = true
        beaconExitGeneration += 1
        let generation = beaconExitGeneration
        let exitLocation = manager.location
        let wasLight = isLightSessionActive
        beaconExitWasLight = wasLight
        if beaconExitStreakStart == nil { beaconExitStreakStart = Date() }
        // Im Stand kämen mit distanceFilter=10 keine neuen Fixe mehr, die letzte bekannte
        // Geschwindigkeit bliebe stehen und sähe weiter nach Fahrt aus.
        if isTracking && !wasLight { manager.distanceFilter = kCLDistanceFilterNone }
        let firstCheck = isTracking && !wasLight ? Self.beaconExitTrackingCheckDelay : Self.beaconExitCheckDelay
        AppLogger.shared.log("iBeacon: Region verlassen, prüfe in \(Int(firstCheck))s den Abstand (Sicherheitsnetz nach \(Int(Self.beaconExitMaxGraceSeconds))s)", level: .gps)

        scheduleBeaconExitDistanceCheck(wasLight: wasLight, exitLocation: exitLocation)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.beaconExitMaxGraceSeconds) { [weak self] in
            guard let self, self.beaconExitPending, self.beaconExitGeneration == generation else { return }
            self.clearBeaconExit()
            guard self.isActive || self.isLightSessionActive else { return }
            AppLogger.shared.log("iBeacon: Sicherheitsnetz nach \(Int(Self.beaconExitMaxGraceSeconds))s erreicht, stoppe Fahrt unabhängig vom Abstand", level: .gps)
            self.finalizeBeaconTrip(wasLight: wasLight)
        }
    }

    /// Beendet die aktuell laufende (automatische) Fahrt sofort – gemeinsamer Code für den
    /// regulären Exit-Grace-Ablauf (siehe handleBeaconExit) und den erzwungenen Abschluss bei
    /// Rückkehr nach Ablauf von beaconExitStreakMaxDuration (siehe handleBeaconEnter).
    private func finalizeBeaconTrip(wasLight: Bool) {
        // nil: Fahrt kam von CarPlay, Kurzbefehl oder dem Nutzer und wird immer gespeichert.
        if !wasLight, isActive, let check = beaconTripCheck {
            let displacement = locations.first.flatMap { first in locations.last.map { $0.distance(from: first) } } ?? 0
            if max(totalKm, displacement / 1000) < InterruptedTrip.minimumKm {
                discardBeaconTrip(reason: "keine nennenswerte Strecke")
                return
            }
            if check.verdict(now: Date()) != .ownCar {
                discardBeaconTrip(reason: "kein Beleg, dass der Beacon mitgefahren ist")
                return
            }
        }
        Task {
            if wasLight {
                await LocationTracker.stopLightSessionAndSave(note: "GPS-Fahrt (iBeacon)")
            } else {
                _ = try? await GPSFahrtStoppenIntent().perform()
            }
        }
    }
}

extension LocationTracker {
    /// Zurückgelegte Strecke in Metern.
    static func trackedDistance(_ fixes: [CLLocation]) -> CLLocationDistance {
        zip(fixes, fixes.dropFirst()).reduce(0) { sum, pair in
            let (previous, current) = pair
            let distance = current.distance(from: previous)
            // Nur Strecke zwischen zwei Punkten zählen, wenn an diesem Punkt echte Bewegung
            // gemessen wurde – sonst würde GPS-Rauschen im Stand (z. B. an der Ampel oder
            // beim Tanken, ohne dass pausiert wurde) als Phantom-Kilometer aufsummiert.
            if max(0, current.speed) * 3.6 > 2.0 { return sum + distance }
            // Ausnahme Aufzeichnungslücke: Fehlen Punkte und steht das Auto beim nächsten bereits,
            // zählt wenigstens die Luftlinie (Bugreport 2026-12-31: 0,01 km statt rund 4 km).
            let gap = current.timestamp.timeIntervalSince(previous.timestamp)
            return gap >= 60 && distance >= 200 ? sum + distance : sum
        }
    }
}

extension LocationTracker: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations newLocations: [CLLocation]) {
        // GPS-light: ein einzelner angeforderter Fix (requestLocation()) wird hier zuerst
        // bedient, unabhängig vom normalen Tracking-Zustand.
        if let pending = lightFixCompletion {
            lightFixCompletion = nil
            lightFixTimeoutWorkItem?.cancel()
            pending(newLocations.last)
            return
        }
        // iBeacon: wartet auf eine Bewegungsbestätigung nach Betreten der Fahrzeug-Region,
        // bevor offiziell eine Fahrt gestartet wird (siehe handleBeaconEnter).
        if beaconAwaitingMovementConfirmation {
            beaconMovementFixCount += newLocations.count
            if beaconMovementFixCount == newLocations.count, let first = newLocations.last {
                AppLogger.shared.log("iBeacon: erster Standort-Fix während Bewegungsbestätigung (\(String(format: "%.1f", max(0, first.speed) * 3.6)) km/h, Genauigkeit \(Int(first.horizontalAccuracy))m)", level: .gps)
            }
            // Echtzeit-Fallback: Der geplante DispatchWorkItem-Timeout allein kam teils erst
            // Minuten zu spät an, wenn der Prozess zwischenzeitlich suspendiert war und erst
            // durch ein zufälliges anderes Ereignis wieder lief (Bugreport 2026-12-28). Jedes
            // eingehende Standort-Update prüft die Zeit daher selbst gegen den Startzeitpunkt.
            // Nach Ablauf zählt nur noch ein frischer Fix mit Fahrgeschwindigkeit: Nachgelieferte
            // alte Fixe oder die Strecke seit dem ersten Fix könnten von einer Fahrt stammen, die
            // längst vorbei ist.
            if let startedAt = beaconMovementConfirmationStartedAt,
               Date().timeIntervalSince(startedAt) >= Self.beaconMovementTimeout {
                let freshFixes = newLocations.filter { Date().timeIntervalSince($0.timestamp) <= Self.beaconFreshFixMaxAge }
                if let driving = freshFixes.last(where: { $0.speed >= Self.beaconMovementSpeedThreshold }) {
                    confirmBeaconMovement(detail: "\(String(format: "%.1f", driving.speed * 3.6)) km/h, verspätet")
                } else if !freshFixes.isEmpty {
                    discardBeaconMovementConfirmation()
                }
                return
            }
            let accurateFixes = newLocations.filter { $0.horizontalAccuracy > 0 && $0.horizontalAccuracy < 65 }
            beaconMovementFixes.append(contentsOf: accurateFixes)
            if !accurateFixes.isEmpty, let detail = BeaconTripCheck.movementDetail(
                fixes: beaconMovementFixes, minSpeed: Self.beaconMovementSpeedThreshold, minDistance: Self.beaconMovementDistanceThreshold
            ) {
                confirmBeaconMovement(detail: detail)
            }
            return
        }
        // Pausiert wird nur noch manuell (Taste in App/CarPlay) – während der Pause gibt es
        // hier nichts zu tun, Fortsetzen ist eine bewusste Nutzer-Aktion statt Auto-Erkennung.
        guard isTracking else { return }
        let valid = newLocations.filter { $0.horizontalAccuracy > 0 && $0.horizontalAccuracy < 65 }
        guard !valid.isEmpty else { return }

        locations.append(contentsOf: valid)
        currentLocation  = valid.last
        routeCoordinates = locations.map { $0.coordinate }
        let dist = Self.trackedDistance(locations)
        DispatchQueue.main.async { self.totalKm = dist / 1000.0 }

        if let lastLocation = valid.last {
            let speedKmh = max(0, lastLocation.speed) * 3.6
            DispatchQueue.main.async { self.currentSpeedKmh = speedKmh }
            if beaconTripCheck != nil {
                updateBeaconTripCheck { check in valid.forEach { check.moved(to: $0, now: $0.timestamp) } }
                discardTripInOtherCar()
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let oldStatus = authStatus
        authStatus = manager.authorizationStatus
        if oldStatus != authStatus {
            // Diagnose-relevant, z. B. eine stille Rückstufung "Immer" → "Nur bei Nutzung" durch
            // ein iOS-Update oder einen nie beantworteten Erinnerungs-Dialog würde automatische
            // Starts sonst ohne jede sichtbare Spur im Protokoll scheitern lassen.
            AppLogger.shared.log("Standortberechtigung geändert: \(oldStatus.logText) → \(authStatus.logText)", level: .gps)
            startBeaconKeepAliveIfPossible()
        }
        if case .waitingForPermission = phase {
            switch manager.authorizationStatus {
            case .authorizedAlways, .authorizedWhenInUse: startInternal()
            case .denied, .restricted:
                phase = .idle
                errorMessage = "Standortzugriff verweigert."
            default: break
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let pending = lightFixCompletion {
            lightFixCompletion = nil
            lightFixTimeoutWorkItem?.cancel()
            pending(manager.location)
        }
        if let clErr = error as? CLError, clErr.code == .locationUnknown { return }
        let msg = "GPS-Fehler: \(error.localizedDescription)"
        AppLogger.shared.logError(msg)
        DispatchQueue.main.async { self.errorMessage = msg }
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard region.identifier == Self.beaconRegionIdentifier else { return }
        beaconContact()
        handleBeaconEnter()
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        guard region.identifier == Self.beaconRegionIdentifier else { return }
        beaconInRange = false
        beaconContactLost()
        handleBeaconExit()
    }

    func locationManager(_ manager: CLLocationManager, didDetermineState state: CLRegionState, for region: CLRegion) {
        guard region.identifier == Self.beaconRegionIdentifier else { return }
        let stateText: String
        switch state {
        case .inside:  stateText = "innerhalb"
        case .outside: stateText = "außerhalb"
        case .unknown: stateText = "unbekannt"
        @unknown default: stateText = "unbekannt(\(state))"
        }
        AppLogger.shared.log("iBeacon: Zustandsabfrage nach Monitoring-Start: \(stateText)", level: .gps)
        switch state {
        case .outside:
            // Diese Antwort kann deutlich verzögert eintreffen (siehe requestState in
            // updateBeaconMonitoring) – trifft sie erst ein, während im selben Prozess längst
            // regulär eine Fahrt läuft, darf sie diese nicht als "verwaist" stoppen. Nur wenn
            // dieser Prozess selbst nichts von einer laufenden Aufzeichnung weiß, wie es
            // recoverOrphanedBeaconTripIfNeeded eigentlich voraussetzt (Bugreport 2026-12-27:
            // echte, gerade gestartete Fahrt wurde nach 37s fälschlich als verwaist gestoppt).
            guard !isActive && !isLightSessionActive else { return }
            updateBeaconTripCheck { $0.beaconLost(at: nil, lastDrivingAt: nil, now: Date()) }
            recoverOrphanedBeaconTripIfNeeded()
        case .inside:
            // didEnterRegion feuert laut CoreLocation nur bei einem frischen Übergang
            // außerhalb→innerhalb – war man beim (Neu-)Start des Monitorings (z. B. gerade erst
            // in den Einstellungen aktiviert, oder App-Neustart) schon in Reichweite, bliebe die
            // ganze Bewegungsbestätigung sonst für immer unausgelöst, obwohl man kurz danach
            // tatsächlich losfährt (Bugreport 2026-12-30). handleBeaconEnter() hat dieselben
            // Schutz-Guards wie ein echter Region-Eintritt, ein Doppelstart ist also ausgeschlossen.
            beaconContact()
            handleBeaconEnter()
        case .unknown:
            break
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didRange beacons: [CLBeacon], satisfying beaconConstraint: CLBeaconIdentityConstraint) {
        // rssi 0 = nur noch zwischengespeichert, nicht wirklich empfangen.
        if beaconTripCheck != nil, beacons.contains(where: { $0.rssi != 0 }) { beaconContact() }
        guard beaconRangingTimeoutWorkItem != nil else { return }
        guard beacons.contains(where: { $0.proximity == .immediate }) else { return }
        beaconRangingTimeoutWorkItem?.cancel()
        beaconRangingTimeoutWorkItem = nil
        manager.stopRangingBeacons(satisfying: beaconConstraint)
        AppLogger.shared.log("iBeacon: Nähe (.immediate) bestätigt, warte jetzt auf Bewegung", level: .gps)
        beginBeaconMovementConfirmation()
    }

    // MARK: - Pause / Resume
    // Nur noch manuell (Taste in App/CarPlay) – keine automatische Erkennung von Stillstand
    // oder Bewegung mehr, da das bei reiner Bluetooth-/Kurzbefehl-Nutzung ohne Bildschirm
    // mehrfach zu nie beendeten bzw. nie fortgesetzten Fahrten geführt hat.

    func pauseTracking() {
        guard isTracking else { return }
        phase    = .paused
        pausedAt = Date()
        // Sicherheitsnetz, falls nach manueller Pause vergessen wird, fortzusetzen oder zu
        // stoppen (z. B. Nutzer geht einfach weg): speichert nach 15 Minuten direkt – wie
        // CarPlay- und Kurzbefehl-Stopp –, unabhängig davon, ob gerade eine FahrtenView lebt,
        // die eine Notification empfangen könnte.
        DispatchQueue.main.asyncAfter(deadline: .now() + 900) { [weak self] in
            guard let self, self.isPaused else { return }
            let autoStartDate = self.startedAt
            let autoEndDate   = Date()
            let routeCoords   = self.routeCoordinates
            self.stopAndGeocode { from, to, km in
                Self.saveAutoStoppedTrip(
                    from: from, to: to, km: km,
                    startDate: autoStartDate, endDate: autoEndDate,
                    routeCoordinates: routeCoords
                )
                AppLogger.shared.log("GPS-Fahrt auto-gestoppt und gespeichert: \(from) → \(to), \(String(format: "%.1f", km)) km", level: .gps)
            }
        }
        writeGPSStateToAppGroup(recording: true)
        NotificationCenter.default.post(name: .gpsTrackingPaused, object: nil)
        AppLogger.shared.log("GPS-Aufzeichnung pausiert")
    }

    func resumeTracking() {
        guard isPaused else { return }
        // Pausierte Sekunden aufaddieren
        if let p = pausedAt {
            pausedSeconds += Int(Date().timeIntervalSince(p))
        }
        pausedAt = nil
        phase = .tracking
        writeGPSStateToAppGroup(recording: true)
        NotificationCenter.default.post(name: .gpsTrackingResumed, object: nil)
        AppLogger.shared.log("GPS-Aufzeichnung fortgesetzt")
    }
}

extension Notification.Name {
    /// Start-/Zieladresse einer bereits gespeicherten Fahrt wurde in der App Group nachgetragen.
    static let gpsTripAddressUpdated    = Notification.Name("gpsTripAddressUpdated")
    static let gpsTrackingStatusChanged = Notification.Name("gpsTrackingStatusChanged")
    static let gpsTrackingPaused        = Notification.Name("gpsTrackingPaused")
    static let gpsTrackingResumed       = Notification.Name("gpsTrackingResumed")
}
