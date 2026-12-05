import Foundation
import CoreLocation
import Combine
import MapKit
import UIKit
import ActivityKit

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
    private var stationaryTimer   : Timer?
    private let pauseAfterSeconds = 300              // 5 Min Stillstand → Pause
    private var lastMovedAt       : Date?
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
        guard !isActive else { return }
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

    /// Plant das automatische Stoppen nach Trennen von CarPlay, aber erst nach einer kurzen
    /// Gnadenfrist: (Wireless-)CarPlay trennt sich manchmal für wenige Sekunden und verbindet
    /// sich von selbst wieder – ohne Gnadenfrist würde jede solche Lücke die Fahrt vorzeitig
    /// beenden. Lebt hier im Singleton statt im CarPlaySceneDelegate, weil Letzterer von
    /// CarPlay nach dem Trennen jederzeit deallokiert werden kann und ein verzögerter Block,
    /// der auf ihn als `self` angewiesen wäre, dann nie ausgeführt würde.
    func scheduleCarPlayAutoStop(after seconds: TimeInterval, action: @escaping () -> Void) {
        carPlayAutoStopWorkItem?.cancel()
        let item = DispatchWorkItem(block: action)
        carPlayAutoStopWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: item)
    }

    /// Verbindet sich CarPlay innerhalb der Gnadenfrist wieder, wird der geplante Auto-Stopp verworfen.
    func cancelPendingCarPlayAutoStop() {
        carPlayAutoStopWorkItem?.cancel()
        carPlayAutoStopWorkItem = nil
    }

    func stopAndGeocode(completion: @escaping (String, String, Double) -> Void) {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        stopTimer()
        stopCarPlayUpdates()
        stationaryTimer?.invalidate()
        stationaryTimer = nil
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

    private func startInternal() {
        locations        = []
        routeCoordinates = []
        currentLocation  = nil
        totalKm          = 0
        elapsedSeconds   = 0
        pausedSeconds    = 0
        pausedAt         = nil
        startedAt        = Date()
        errorMessage     = nil
        lastMovedAt      = Date()
        phase            = .tracking

        UIApplication.shared.isIdleTimerDisabled = true
        manager.allowsBackgroundLocationUpdates  = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
        startTimer()
        startCarPlayUpdates()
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
        guard let endLoc = end,
              abs(endLoc.coordinate.latitude  - startLoc.coordinate.latitude)  > 0.0001 ||
              abs(endLoc.coordinate.longitude - startLoc.coordinate.longitude) > 0.0001
        else { return (fromAddr, "") }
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
    }

    // Direktes Speichern unabhängig von einer laufenden FahrtenView-Instanz – gleiches Prinzip
    // wie CarPlayDataAccess.saveTrip/IntentDataAccess.appendTrip, hier dupliziert, weil beide
    // dort `private` und nicht von hier aus erreichbar sind.
    private static func saveAutoStoppedTrip(
        from: String, to: String, km: Double,
        startDate: Date?, endDate: Date, routeCoordinates: [CLLocationCoordinate2D]
    ) {
        let start = startDate ?? endDate
        var trip = Trip(
            from: from.isEmpty ? "Startort" : from,
            to:   to.isEmpty   ? "Zielort"  : to,
            date: start, km: km,
            note: "GPS-Fahrt (automatisch nach Pause gestoppt)",
            startTime: start, endTime: endDate
        )
        applyDefaultFuelData(to: &trip)
        trip.routeCoordinatesEncoded = encodeRoute(routeCoordinates)

        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        var trips: [Trip] = []
        if let data = ud.data(forKey: "trips"),
           let decoded = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = decoded
        }
        trips.append(trip)
        if let data = try? JSONEncoder().encode(trips) {
            ud.set(data, forKey: "trips")
            NSUbiquitousKeyValueStore.default.set(data, forKey: "trips")
            NSUbiquitousKeyValueStore.default.synchronize()
        }

        // Marker, damit die App die Fahrt beim nächsten Öffnen/Vordergrund zur Kontrolle im
        // Bearbeiten-Sheet zeigt (gleicher Mechanismus wie beim CarPlay-/Kurzbefehl-Stopp).
        ud.set(trip.id.uuidString, forKey: "gpsReviewTripID")
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)
    }

    private func writeGPSStateToAppGroup(recording: Bool) {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        ud.set(recording,      forKey: "gpsIsRecording")
        ud.set(isPaused,       forKey: "gpsIsPaused")
        ud.set(totalKm,        forKey: "gpsKm")
        ud.set(elapsedSeconds, forKey: "gpsElapsed")
        ud.set(currentSpeedKmh, forKey: "gpsSpeedKmh")
        // Live Activity aktualisieren
        if recording {
            Task { @MainActor in LiveActivityManager.shared.update(
                km: self.totalKm, elapsedSeconds: self.elapsedSeconds, speedKmh: self.currentSpeedKmh) }
        }
    }
}

extension LocationTracker: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations newLocations: [CLLocation]) {
        // Auch im pausierten Zustand weiter auf Updates reagieren (s. u.) – sonst kann eine
        // automatisch pausierte Fahrt ohne CarPlay/Bedienmöglichkeit (z. B. reine Bluetooth-
        // Automation ohne CarPlay) nie mehr automatisch fortgesetzt werden, da genau dieser
        // Bewegungs-Check vorher durch ein zu frühes "guard isTracking" nie erreicht wurde.
        guard isTracking || isPaused else { return }
        let valid = newLocations.filter { $0.horizontalAccuracy > 0 && $0.horizontalAccuracy < 65 }
        guard !valid.isEmpty else { return }

        if isPaused {
            // Während der Pause keine Strecke aufsummieren, nur auf Bewegung prüfen, um
            // automatisch fortzusetzen.
            if let lastLocation = valid.last, max(0, lastLocation.speed) * 3.6 > 2.0 {
                lastMovedAt = Date()
                DispatchQueue.main.async { self.resumeTracking() }
            }
            return
        }

        locations.append(contentsOf: valid)
        currentLocation  = valid.last
        routeCoordinates = locations.map { $0.coordinate }
        var dist = 0.0
        for i in 1 ..< locations.count { dist += locations[i].distance(from: locations[i-1]) }
        DispatchQueue.main.async { self.totalKm = dist / 1000.0 }

        // Pause-Logik: Stillstand > 5 Min → pausieren, Bewegung → weiterfahren
        if let lastLocation = valid.last {
            let speedKmh = max(0, lastLocation.speed) * 3.6
            DispatchQueue.main.async { self.currentSpeedKmh = speedKmh }

            if speedKmh > 2.0 {
                // Bewegung erkannt
                lastMovedAt = Date()
                stationaryTimer?.invalidate()
                stationaryTimer = nil
            } else if stationaryTimer == nil {
                // Stillstand – Pause-Timer starten
                stationaryTimer = Timer.scheduledTimer(
                    withTimeInterval: TimeInterval(pauseAfterSeconds),
                    repeats: false
                ) { [weak self] _ in
                    guard let self, self.isTracking else { return }
                    DispatchQueue.main.async { self.pauseTracking() }
                }
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authStatus = manager.authorizationStatus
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
        if let clErr = error as? CLError, clErr.code == .locationUnknown { return }
        let msg = "GPS-Fehler: \(error.localizedDescription)"
        AppLogger.shared.logError(msg)
        DispatchQueue.main.async { self.errorMessage = msg }
    }

    // MARK: - Pause / Resume

    func pauseTracking() {
        guard isTracking else { return }
        phase    = .paused
        pausedAt = Date()
        // Auto-Stop nach 15 Minuten Pause (Fahrt vermutlich beendet). Speichert direkt – wie
        // CarPlay- und Kurzbefehl-Stopp –, unabhängig davon, ob gerade eine FahrtenView lebt,
        // die eine Notification empfangen könnte (bei reiner Bluetooth-/Kurzbefehl-Nutzung
        // ohne je geöffnete App läuft hier sonst niemand mit).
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
        stationaryTimer?.invalidate()
        stationaryTimer = nil
        writeGPSStateToAppGroup(recording: true)
        NotificationCenter.default.post(name: .gpsTrackingPaused, object: nil)
        AppLogger.shared.log("GPS-Aufzeichnung pausiert (Stillstand > \(pauseAfterSeconds / 60) Min)")
    }

    func resumeTracking() {
        guard isPaused else { return }
        // Pausierte Sekunden aufaddieren
        if let p = pausedAt {
            pausedSeconds += Int(Date().timeIntervalSince(p))
        }
        pausedAt = nil
        phase = .tracking
        lastMovedAt = Date()
        writeGPSStateToAppGroup(recording: true)
        NotificationCenter.default.post(name: .gpsTrackingResumed, object: nil)
        AppLogger.shared.log("GPS-Aufzeichnung fortgesetzt")
    }
}

extension Notification.Name {
    static let gpsTrackingStatusChanged = Notification.Name("gpsTrackingStatusChanged")
    static let gpsTrackingPaused        = Notification.Name("gpsTrackingPaused")
    static let gpsTrackingResumed       = Notification.Name("gpsTrackingResumed")
}
