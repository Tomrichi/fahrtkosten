import AppIntents
import Foundation
import UIKit
import CoreLocation

// MARK: - Shared DataStore Zugriff für Intents
@MainActor
private struct IntentDataAccess {
    // App Group – selbe Daten wie Haupt-App, Widget und Watch
    static let local = UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten") ?? .standard

    static func loadTrips() -> [Trip] {
        guard let data = local.data(forKey: "trips") else { return [] }
        return (try? JSONDecoder().decode([Trip].self, from: data)) ?? []
    }

    static func saveTrips(_ trips: [Trip]) {
        guard let data = try? JSONEncoder().encode(trips) else { return }
        local.set(data, forKey: "trips")
        NSUbiquitousKeyValueStore.default.set(data, forKey: "trips")
        NSUbiquitousKeyValueStore.default.synchronize()
    }

    static func kmRate() -> Double {
        let rate = local.double(forKey: "kmRate")
        return rate == 0 ? 0.38 : rate
    }

    static func monthlyTotal() -> (total: Double, count: Int, km: Double) {
        let trips = loadTrips()
        let rate  = kmRate()
        let cal   = Calendar.current
        let now   = Date()
        let mt    = trips.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
        let sum   = mt.reduce(0.0) { $0 + $1.km * rate }
        let km    = mt.reduce(0.0) { $0 + $1.km }
        return (sum, mt.count, km)
    }

    static func activeTrip() -> Trip? {
        guard let data = local.data(forKey: "activeTrip") else { return nil }
        return try? JSONDecoder().decode(Trip.self, from: data)
    }

    static func saveActiveTrip(_ trip: Trip?) {
        if let trip, let data = try? JSONEncoder().encode(trip) {
            local.set(data, forKey: "activeTrip")
        } else {
            local.removeObject(forKey: "activeTrip")
        }
    }

    /// Gibt die ID der Fahrt zurück, unter der `trip` letztlich gespeichert wurde – bei einer
    /// Zusammenführung (siehe `AutoTripMerge`) ist das NICHT `trip.id` selbst, sondern die ID
    /// der bestehenden Fahrt, in die hinein zusammengeführt wurde (`trip` wird dabei verworfen).
    /// Eine spätere Adress-Nachtrag-Anfrage (`updateTripAddress`) muss diese ID verwenden, sonst
    /// verpufft sie wirkungslos, weil `trip.id` dann gar keiner gespeicherten Fahrt mehr entspricht.
    @discardableResult
    static func appendTrip(_ trip: Trip) -> UUID {
        // Gesperrt, da parallel auch die Haupt-App oder andere Automationen (GPS-light,
        // CarPlay, Watch) denselben App-Group-Datensatz lesen und schreiben können.
        AppGroupTripsLock.withLock {
            var trips = loadTrips()
            let resultID: UUID
            switch AutoTripMerge.appendOrMerge(trip, into: &trips) {
            case .appended(let newTrip):
                FahrtenbuchChainAppender.logTripCreated(newTrip)
                resultID = newTrip.id
            case .merged(let before, let after):
                FahrtenbuchChainAppender.logTripUpdated(before: before, after: after)
                resultID = after.id
            }
            saveTrips(trips)
            return resultID
        }
    }

    static func makeTrip(from: String, to: String, km: Double, note: String, startTime: Date?, endTime: Date?) -> Trip {
        var trip = Trip(from: from, to: to, date: Date(), km: km, note: note,
                         startTime: startTime, endTime: endTime)
        applyDefaultFuelData(to: &trip)
        return trip
    }

    /// Speichert eine per GPS-Kurzbefehl beendete Fahrt und setzt den Marker fürs
    /// Kontroll-Sheet (gleicher Mechanismus wie beim CarPlay-Auto-Stopp). Gibt die Fahrt-ID
    /// zurück, damit eine spätere Best-Effort-Adressermittlung sie wiederfinden kann.
    @discardableResult
    static func saveGPSTrip(km: Double, note: String, startDate: Date?, routeCoordinates: [CLLocationCoordinate2D]) -> UUID {
        let start = startDate ?? Date()
        var trip = makeTrip(from: "Startort", to: "Zielort", km: km, note: note, startTime: start, endTime: Date())
        trip.routeCoordinatesEncoded = encodeRoute(routeCoordinates)
        let resultID = appendTrip(trip)
        local.set(resultID.uuidString, forKey: "gpsReviewTripID")
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)
        return resultID
    }

    /// Prüft, ob ein als "läuft" markiertes gpsIsRecording-Flag verwaist ist: keine reale
    /// Aufzeichnung in diesem Prozess (kein tripStartDate) und entweder gar kein gpsStartedAt
    /// oder eines, das unplausibel lange zurückliegt (über 12 Stunden – keine normale Fahrt
    /// dauert so lange). Das passiert, wenn eine frühere Fahrt nie über einen der bekannten
    /// Stopp-Wege (iBeacon-Austritt, CarPlay-Trennen, manueller Kurzbefehl-Stopp) beendet
    /// wurde – ohne diese Prüfung blockiert das Flag jeden künftigen automatischen Start für
    /// immer, ohne jede Fehlermeldung (Bugreport 2026-12-25). Rettet dabei noch, was sich aus
    /// den laufend mitgeschriebenen gpsKm/gpsStartedAt-Werten retten lässt, bevor das Flag
    /// zurückgesetzt wird. Gibt eine Beschreibung fürs Protokoll zurück, oder nil, wenn das
    /// Flag (noch) nicht als verwaist gilt.
    static func recoverOrphanedStartFlagIfStale() -> String? {
        // Ganzer Lese-Entscheiden-Schreiben-Ablauf unter einer Sperre: ohne sie könnte ein
        // zweiter, parallel laufender Prozess (z. B. die Haupt-App beim regulären Schreiben
        // des laufenden GPS-Status) genau zwischen Lesen und Zurücksetzen hier einen neuen,
        // eigentlich gültigen Stand schreiben, der dann sofort wieder überschrieben würde
        // (Analyse 2026-12-26).
        AppGroupGPSStateLock.withLock {
            guard local.bool(forKey: "gpsIsRecording") else { return nil }
            guard LocationTracker.shared.tripStartDate == nil else { return nil }
            let startedAt = local.object(forKey: "gpsStartedAt") as? Double
            let maxAge: TimeInterval = 12 * 3600
            let age = startedAt.map { Date().timeIntervalSince1970 - $0 }
            guard startedAt == nil || (age ?? 0) > maxAge else { return nil }

            let km = local.double(forKey: "gpsKm")
            var detail = "kein gpsStartedAt vorhanden"
            if let startedAt {
                detail = "gestartet vor \(Int((age ?? 0) / 3600))h"
                if km > 0 {
                    saveGPSTrip(
                        km: km, note: "GPS via Kurzbefehl (verwaistes Flag erkannt, geborgen)",
                        startDate: Date(timeIntervalSince1970: startedAt), routeCoordinates: []
                    )
                }
            }
            local.set(false, forKey: "gpsIsRecording")
            local.removeObject(forKey: "gpsStartedAt")
            return detail
        }
    }

    /// Trägt Start-/Zielort nachträglich ein. `from` nur, solange noch der Platzhalter steht
    /// (das ist der echte Startort der GESAMTEN – ggf. aus mehreren automatisch
    /// zusammengeführten Etappen bestehenden – Fahrt und darf nie durch eine spätere Etappe
    /// überschrieben werden). `to` dagegen immer, außer der Nutzer hat die Fahrt bereits
    /// manuell bearbeitet (`purpose` nicht mehr leer): wurde zwischenzeitlich eine weitere
    /// Etappe automatisch angehängt (`AutoTripMerge`), ist der bisherige Zielort nur ein
    /// Zwischenstand der vorigen Etappe und muss durch den Zielort der neuesten Etappe ersetzt
    /// werden, sobald der feststeht – sonst bleibt er fälschlich auf dem alten Zwischenstand
    /// oder dem Platzhalter "Zielort" stehen (Bugreport 2026-12-19).
    static func updateTripAddress(id: UUID, from: String, to: String) {
        guard !(from.isEmpty && to.isEmpty) else { return }
        AppGroupTripsLock.withLock {
            var trips = loadTrips()
            guard let idx = trips.firstIndex(where: { $0.id == id }), trips[idx].purpose.isEmpty else { return }
            let before = trips[idx]
            if !from.isEmpty, trips[idx].from == "Startort" { trips[idx].from = from }
            if !to.isEmpty { trips[idx].to = to }
            guard trips[idx].from != before.from || trips[idx].to != before.to else { return }
            FahrtenbuchChainAppender.logTripUpdated(before: before, after: trips[idx])
            saveTrips(trips)
        }
        NotificationCenter.default.post(name: .gpsTripAddressUpdated, object: nil)
    }
}

// MARK: - 1. Fahrt starten
struct StartTripIntent: AppIntent {
    static var title: LocalizedStringResource = "Fahrt starten"
    static var description = IntentDescription("Startet eine neue Fahrt in Fahrtkosten")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Ziel", description: "Wohin fährst du?")
    var destination: String

    @Parameter(title: "Von", description: "Startort (optional)", default: "")
    var origin: String

    static var parameterSummary: some ParameterSummary {
        Summary("Fahrt nach \(\.$destination) starten") { \.$origin }
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let existingDest: String? = await MainActor.run {
            IntentDataAccess.activeTrip()?.to
        }
        if let dest = existingDest {
            return .result(dialog: "Es läuft bereits eine Fahrt nach \(dest). Bitte zuerst stoppen.")
        }

        let from = origin.isEmpty ? "Aktueller Standort" : origin
        let dest = destination

        await MainActor.run {
            let trip = IntentDataAccess.makeTrip(
                from: from, to: dest, km: 0,
                note: "Via Siri gestartet",
                startTime: Date(), endTime: nil
            )
            IntentDataAccess.saveActiveTrip(trip)
        }

        return .result(dialog: "Fahrt nach \(destination) gestartet. Gute Fahrt!")
    }
}

// MARK: - 2. Fahrt stoppen
struct StopTripIntent: AppIntent {
    static var title: LocalizedStringResource = "Fahrt stoppen"
    static var description = IntentDescription("Beendet die aktive Fahrt und speichert sie")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Kilometer", description: "Gefahrene Kilometer")
    var kilometers: Double

    static var parameterSummary: some ParameterSummary {
        Summary("Fahrt stoppen mit \(\.$kilometers) km")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let info: (to: String, rate: Double)? = await MainActor.run {
            guard let t = IntentDataAccess.activeTrip() else { return nil }
            return (t.to, IntentDataAccess.kmRate())
        }

        guard let info else {
            return .result(dialog: "Keine aktive Fahrt gefunden. Starte zuerst eine Fahrt.")
        }

        let km  = kilometers
        let now = Date()

        await MainActor.run {
            guard var trip = IntentDataAccess.activeTrip() else { return }
            trip.km      = km
            trip.endTime = now
            IntentDataAccess.appendTrip(trip)
            IntentDataAccess.saveActiveTrip(nil)
        }

        let betragText = String(format: "%.2f", km * info.rate)
        return .result(dialog: "Fahrt nach \(info.to) gespeichert. \(String(format: "%.1f", km)) km, \(betragText) Euro.")
    }
}

// MARK: - 5. GPS-Fahrt starten (für Shortcuts-Automationen, z. B. Bluetooth-Verbindung zum
// Auto) – für Fahrzeuge ohne CarPlay. Ruft dieselbe LocationTracker-Funktion auf, die auch
// CarPlaySceneDelegate.startGPSFromCarPlay() für den automatischen GPS-Start nutzt.
struct GPSFahrtStartenIntent: AppIntent {
    static var title: LocalizedStringResource = "GPS-Fahrt starten"
    static var description = IntentDescription("Startet die automatische GPS-Streckenaufzeichnung – z. B. per Automation beim Verbinden mit dem Auto-Bluetooth, für Fahrzeuge ohne CarPlay.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        await AppLogger.shared.log("Kurzbefehl: GPS-Fahrt starten aufgerufen", level: .gps)

        // Automatischer Start per Kurzbefehl/Siri ist Teil von Fahrtenbuch Plus. Der normale
        // manuelle Start über die Fahrten-Liste bleibt davon unberührt (eigene Pro-Prüfung dort).
        guard await ProManager.fahrtenbuchPlusAccessGrantedStandalone() else {
            await AppLogger.shared.log("Kurzbefehl: GPS-Fahrt starten übersprungen, Fahrtenbuch Plus nicht aktiv", level: .gps)
            return .result()
        }

        if UserDefaults.standard.bool(forKey: "gpsLightModeEnabled") {
            let alreadyLight: Bool = await MainActor.run { LocationTracker.shared.isLightSessionActive }
            guard !alreadyLight else {
                await AppLogger.shared.log("Kurzbefehl: GPS-light-Start übersprungen, Session läuft schon", level: .gps)
                return .result()
            }
            nonisolated(unsafe) var lightBgTaskID: UIBackgroundTaskIdentifier = .invalid
            lightBgTaskID = await MainActor.run {
                UIApplication.shared.beginBackgroundTask(withName: "GPSLightFahrtStarten") {
                    UIApplication.shared.endBackgroundTask(lightBgTaskID)
                }
            }
            await MainActor.run { LocationTracker.shared.startLightSession() }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await MainActor.run {
                if lightBgTaskID != .invalid { UIApplication.shared.endBackgroundTask(lightBgTaskID) }
            }
            await AppLogger.shared.log("Kurzbefehl: GPS-light-Session gestartet", level: .gps)
            return .result()
        }

        let alreadyRecording: Bool = await MainActor.run {
            IntentDataAccess.local.bool(forKey: "gpsIsRecording")
        }
        if alreadyRecording {
            let recovered: String? = await MainActor.run {
                IntentDataAccess.recoverOrphanedStartFlagIfStale()
            }
            guard let recovered else {
                await AppLogger.shared.log("Kurzbefehl: Start übersprungen, läuft schon", level: .gps)
                return .result()
            }
            await AppLogger.shared.log("Kurzbefehl: verwaistes GPS-Flag erkannt und zurückgesetzt (\(recovered)), Start wird fortgesetzt", level: .gps)
        }

        // Verlängert das Hintergrund-Ausführungsfenster dieses Intents kurz, damit
        // CoreLocation Zeit hat, den ersten Standort-Fix zu bekommen und sich damit beim
        // System als aktiver Hintergrund-Standort-Verbraucher zu registrieren, bevor der
        // Prozess (der hier ggf. komplett neu für diesen Kurzbefehl gestartet wurde) wieder
        // beendet werden könnte.
        nonisolated(unsafe) var bgTaskID: UIBackgroundTaskIdentifier = .invalid
        bgTaskID = await MainActor.run {
            UIApplication.shared.beginBackgroundTask(withName: "GPSFahrtStarten") {
                UIApplication.shared.endBackgroundTask(bgTaskID)
            }
        }

        await MainActor.run {
            LocationTracker.shared.requestAndStart()
        }
        let (status, err): (CLAuthorizationStatus, String?) = await MainActor.run {
            (LocationTracker.shared.authStatus, LocationTracker.shared.errorMessage)
        }
        await AppLogger.shared.log("Kurzbefehl: requestAndStart() aufgerufen, Berechtigung: \(status.logText)\(err.map { ", Fehler: \($0)" } ?? "")", level: .gps)

        // Statt einer festen 3-Sekunden-Pause: so lange warten, bis tatsächlich ein frischer
        // Standort-Fix eingetroffen ist (das braucht CoreLocation, um die App beim System als
        // aktiven Hintergrund-Standort-Verbraucher zu registrieren) – höchstens aber 10
        // Sekunden, damit eine dauerhaft schlechte GPS-Lage (z. B. Tiefgarage) den Kurzbefehl
        // nicht unnötig blockiert. 3 Sekunden waren hierfür bei einem kalten GPS-Start zu knapp
        // bemessen und ließen Fahrten mit 0 km/1 Standort-Punkt zurück (Bugreport 2026-12-18).
        let initialPointCount: Int = await MainActor.run { LocationTracker.shared.routeCoordinates.count }
        for _ in 0 ..< 20 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            let count: Int = await MainActor.run { LocationTracker.shared.routeCoordinates.count }
            if count > initialPointCount { break }
        }

        await MainActor.run {
            if bgTaskID != .invalid {
                UIApplication.shared.endBackgroundTask(bgTaskID)
            }
        }

        return .result()
    }
}

// MARK: - 6. GPS-Fahrt stoppen (für Shortcuts-Automationen, z. B. Trennen der Bluetooth-
// Verbindung zum Auto). Baut aus Start-/Zielort und Kilometern eine Fahrt zusammen und
// speichert sie – analog zu CarPlaySceneDelegate.stopGPSFromCarPlay().
struct GPSFahrtStoppenIntent: AppIntent {
    static var title: LocalizedStringResource = "GPS-Fahrt stoppen"
    static var description = IntentDescription("Beendet die laufende GPS-Streckenaufzeichnung, ermittelt Start-/Zielort und speichert die Fahrt – z. B. per Automation beim Trennen vom Auto-Bluetooth.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        await AppLogger.shared.log("Kurzbefehl: GPS-Fahrt stoppen aufgerufen", level: .gps)

        let isLight: Bool = await MainActor.run { LocationTracker.shared.isLightSessionActive }
        if isLight {
            nonisolated(unsafe) var lightBgTaskID: UIBackgroundTaskIdentifier = .invalid
            lightBgTaskID = await MainActor.run {
                UIApplication.shared.beginBackgroundTask(withName: "GPSLightFahrtStoppen") {
                    UIApplication.shared.endBackgroundTask(lightBgTaskID)
                }
            }
            await LocationTracker.stopLightSessionAndSave(note: "GPS-Fahrt (GPS-light via Kurzbefehl)")
            await MainActor.run {
                if lightBgTaskID != .invalid { UIApplication.shared.endBackgroundTask(lightBgTaskID) }
            }
            return .result()
        }

        let wasRecording: Bool = await MainActor.run {
            IntentDataAccess.local.bool(forKey: "gpsIsRecording")
        }
        guard wasRecording else {
            let status: CLAuthorizationStatus = await MainActor.run { LocationTracker.shared.authStatus }
            await AppLogger.shared.log("Kurzbefehl: Stopp übersprungen, lief nichts (gpsIsRecording=false), Berechtigung: \(status.logText)", level: .gps)
            return .result()
        }

        // gpsIsRecording kann veraltet sein, wenn der Prozess seit dem Start neu gestartet
        // wurde (z. B. von iOS beendet, weil die Fahrt länger dauerte als der Prozess im
        // Hintergrund am Leben blieb) – dann kennt die frische LocationTracker-Instanz in
        // diesem Prozess kein tripStartDate mehr, obwohl die App Group noch "läuft" sagt.
        let hasRealSession: Bool = await MainActor.run { LocationTracker.shared.tripStartDate != nil }

        if hasRealSession {
            // Normalfall: dieser Prozess hat die Fahrt selbst getrackt. Zuerst sofort ohne
            // Geocoding speichern (kein Netzwerk-Umweg vor dem Speichern – genau der ließ
            // zuvor Fahrten verloren gehen, wenn der Prozess währenddessen beendet wurde).
            // Start-/Zielort bleiben zunächst Platzhalter.
            let (km, startLoc, endLoc, tripID, pointCount, status): (Double, CLLocation?, CLLocation?, UUID, Int, CLAuthorizationStatus) = await MainActor.run {
                let startDate   = LocationTracker.shared.tripStartDate
                let routeCoords = LocationTracker.shared.routeCoordinates
                let status      = LocationTracker.shared.authStatus
                let (km, startLoc, endLoc) = LocationTracker.shared.stopImmediately()
                let tripID = IntentDataAccess.saveGPSTrip(km: km, note: "GPS via Kurzbefehl", startDate: startDate, routeCoordinates: routeCoords)
                return (km, startLoc, endLoc, tripID, routeCoords.count, status)
            }
            // Punkte-Anzahl + Berechtigung mitloggen: bei 0 km/0 Punkten zeigt das, ob die
            // Berechtigung still zurückgestuft wurde oder ob einfach keine Standort-Updates
            // angekommen sind (z. B. CoreLocation hat den Hintergrund-Prozess nicht aufgeweckt).
            await AppLogger.shared.log("Kurzbefehl: Fahrt gespeichert, \(String(format: "%.2f", km)) km, \(pointCount) Standort-Punkte, Berechtigung: \(status.logText)", level: .gps)

            // Jetzt, da die Fahrt bereits sicher gespeichert ist, Adresse als Kür nachtragen –
            // mit Zeitlimit, damit ein langsames/fehlendes Netzwerk nicht den ganzen Kurzbefehl
            // blockiert. Schlägt das fehl oder dauert zu lange, bleiben die Platzhalter stehen;
            // die bereits gespeicherte Fahrt ist davon nicht betroffen. Eigene Background-Task
            // nötig, da eine stille Automation (ohne Bildschirm) sonst schon vor Ablauf des
            // Zeitlimits suspendiert werden kann – gleiches Prinzip wie bei GPSFahrtStarten/
            // GPSLightFahrtStoppen oben.
            nonisolated(unsafe) var geoBgTaskID: UIBackgroundTaskIdentifier = .invalid
            geoBgTaskID = await MainActor.run {
                UIApplication.shared.beginBackgroundTask(withName: "GPSFahrtStoppenAdresse") {
                    UIApplication.shared.endBackgroundTask(geoBgTaskID)
                }
            }
            if let geo = await LocationTracker.shared.geocodeWithTimeout(startLoc: startLoc, endLoc: endLoc, timeout: 8) {
                await MainActor.run { IntentDataAccess.updateTripAddress(id: tripID, from: geo.from, to: geo.to) }
                await AppLogger.shared.log("Kurzbefehl: Adresse nachträglich ergänzt: \(geo.from) → \(geo.to)", level: .gps)
            } else {
                await AppLogger.shared.log("Kurzbefehl: Adressermittlung übersprungen/zu langsam, Platzhalter bleiben stehen", level: .gps)
            }
            await MainActor.run {
                if geoBgTaskID != .invalid { UIApplication.shared.endBackgroundTask(geoBgTaskID) }
            }
            return .result()
        }

        // Kein tripStartDate in diesem Prozess – aber solange die Aufzeichnung lief, wurden
        // km/Startzeit laufend (für CarPlay) in die App Group geschrieben. Daraus lässt sich
        // die Fahrt trotzdem retten (ohne Route/Adresse, aber mit korrekten Kilometern),
        // statt sie beim Prozess-Neustart stillschweigend zu verwerfen. Lesen, Entscheiden und
        // Zurücksetzen des Flags laufen dafür unter einer Sperre als ein einziger Vorgang,
        // sonst könnte ein paralleler Prozess dazwischen einen neuen, gültigen Stand schreiben,
        // der hier sofort wieder überschrieben würde (Analyse 2026-12-26).
        let recoveredKm: Double? = await MainActor.run {
            AppGroupGPSStateLock.withLock {
                let km = IntentDataAccess.local.double(forKey: "gpsKm")
                let startedAt = IntentDataAccess.local.object(forKey: "gpsStartedAt") as? Double
                guard let startedAt, km > 0 else {
                    IntentDataAccess.local.set(false, forKey: "gpsIsRecording")
                    return nil
                }
                IntentDataAccess.saveGPSTrip(
                    km: km, note: "GPS via Kurzbefehl (nach Prozess-Neustart wiederhergestellt)",
                    startDate: Date(timeIntervalSince1970: startedAt), routeCoordinates: []
                )
                IntentDataAccess.local.set(false, forKey: "gpsIsRecording")
                IntentDataAccess.local.removeObject(forKey: "gpsStartedAt")
                return km
            }
        }
        guard let km = recoveredKm else {
            await AppLogger.shared.log("Kurzbefehl: Stopp übersprungen, keine aktive Aufzeichnung und keine wiederherstellbaren Daten (vermutlich Prozess-Neustart seit dem Start) – veraltete Markierung zurückgesetzt", level: .gps)
            return .result()
        }
        await AppLogger.shared.log("Kurzbefehl: Fahrt aus gespeichertem Zwischenstand wiederhergestellt (Prozess-Neustart), \(String(format: "%.2f", km)) km", level: .gps)

        return .result()
    }
}

// MARK: - Automatischen CarPlay-GPS-Start umschalten
struct GPSAutoStartUmschaltenIntent: AppIntent {
    static var title: LocalizedStringResource = "Automatischen GPS-Start umschalten"
    static var description = IntentDescription("Schaltet die Einstellung „GPS bei CarPlay-Verbindung automatisch starten\" an oder aus – z. B. per Automation, um das Verhalten temporär zu ändern.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        let newValue = !UserDefaults.standard.bool(forKey: "carPlayAutoStartGPS")
        UserDefaults.standard.set(newValue, forKey: "carPlayAutoStartGPS")
        await AppLogger.shared.log("Kurzbefehl: Automatischer CarPlay-GPS-Start umgeschaltet auf \(newValue ? "an" : "aus")", level: .gps)
        return .result()
    }
}

// MARK: - 3. Monatssumme abfragen
struct MonthlySummaryIntent: AppIntent {
    static var title: LocalizedStringResource = "Monatssumme abfragen"
    static var description = IntentDescription("Zeigt die Fahrtkosten-Summe des aktuellen Monats")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let result = await MainActor.run { IntentDataAccess.monthlyTotal() }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        formatter.locale = Locale(identifier: "de_DE")
        let monthName = formatter.string(from: Date())

        return .result(
            dialog: "Im \(monthName) hast du \(result.count) Fahrten mit insgesamt \(String(format: "%.0f", result.km)) Kilometern. Das ergibt \(String(format: "%.2f", result.total)) Euro Erstattung."
        )
    }
}

// MARK: - 4. Neuen Eintrag diktieren
struct NewEntryIntent: AppIntent {
    static var title: LocalizedStringResource = "Neuen Fahrt-Eintrag erstellen"
    static var description = IntentDescription("Erstellt direkt einen neuen Fahrt-Eintrag")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Von") var origin: String
    @Parameter(title: "Nach") var destination: String
    @Parameter(title: "Kilometer") var kilometers: Double
    @Parameter(title: "Notiz", default: "") var note: String

    static var parameterSummary: some ParameterSummary {
        Summary("Fahrt von \(\.$origin) nach \(\.$destination), \(\.$kilometers) km") { \.$note }
    }

    func perform() async throws -> some IntentResult & ProvidesDialog & OpensIntent {
        let km   = kilometers
        let from = origin
        let to   = destination
        let n    = note

        let rate = await MainActor.run { () -> Double in
            let trip = IntentDataAccess.makeTrip(
                from: from, to: to, km: km,
                note: n.isEmpty ? "Via Siri" : n,
                startTime: nil, endTime: nil
            )
            IntentDataAccess.appendTrip(trip)
            return IntentDataAccess.kmRate()
        }

        let betragText = String(format: "%.2f", km * rate)
        return .result(
            opensIntent: OpenAppIntent(),
            dialog: "Fahrt von \(origin) nach \(destination), \(String(format: "%.1f", km)) km, \(betragText) Euro wurde gespeichert."
        )
    }
}

// MARK: - App öffnen Intent
struct OpenAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Fahrtkosten öffnen"
    static var openAppWhenRun: Bool = true
    func perform() async throws -> some IntentResult { .result() }
}

// MARK: - Shortcut-Vorschläge
// Wichtig: AppShortcut-Phrases dürfen NUR AppEntity/AppEnum-Parameter als Platzhalter enthalten,
// keine String-Parameter — daher hier nur generische Phrases ohne $destination
struct FahrtkostenShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTripIntent(),
            phrases: [
                "Fahrt starten in \(.applicationName)",
                "Neue Fahrt in \(.applicationName)"
            ],
            shortTitle: "Fahrt starten",
            systemImageName: "car.fill"
        )
        AppShortcut(
            intent: StopTripIntent(),
            phrases: [
                "Fahrt stoppen in \(.applicationName)",
                "Fahrt beenden in \(.applicationName)"
            ],
            shortTitle: "Fahrt stoppen",
            systemImageName: "stop.fill"
        )
        AppShortcut(
            intent: MonthlySummaryIntent(),
            phrases: [
                "Fahrtkosten diesen Monat in \(.applicationName)",
                "Monatssumme in \(.applicationName)"
            ],
            shortTitle: "Monatssumme",
            systemImageName: "eurosign.circle.fill"
        )
        AppShortcut(
            intent: NewEntryIntent(),
            phrases: [
                "Neue Fahrt eingeben in \(.applicationName)",
                "Fahrt diktieren in \(.applicationName)"
            ],
            shortTitle: "Fahrt diktieren",
            systemImageName: "mic.fill"
        )
        AppShortcut(
            intent: GPSFahrtStartenIntent(),
            phrases: [
                "GPS-Fahrt starten in \(.applicationName)"
            ],
            shortTitle: "GPS-Fahrt starten",
            systemImageName: "location.fill"
        )
        AppShortcut(
            intent: GPSFahrtStoppenIntent(),
            phrases: [
                "GPS-Fahrt stoppen in \(.applicationName)"
            ],
            shortTitle: "GPS-Fahrt stoppen",
            systemImageName: "location.slash.fill"
        )
        AppShortcut(
            intent: GPSAutoStartUmschaltenIntent(),
            phrases: [
                "Automatischen GPS-Start umschalten in \(.applicationName)"
            ],
            shortTitle: "Auto-Start umschalten",
            systemImageName: "switch.2"
        )
    }
}
