import Foundation
import CoreLocation

/// Zwischenstand einer Aufzeichnung, deren Prozess iOS vor dem Fahrtende beendet hat – aus den
/// laufend in die App Group geschriebenen Werten (siehe LocationTracker.writeGPSStateToAppGroup).
/// Reine Rechenlogik ohne Zugriffe, damit sie testbar bleibt.
struct InterruptedTrip {
    let startedAt: Date
    let recordedKm: Double
    let start: CLLocation?
    /// Letzter aufgezeichneter Punkt, `timestamp` ist dessen Zeitpunkt.
    let last: CLLocation?

    /// Länger dauert keine normale Fahrt – der heutige Standort sagt dann nichts mehr über das Ziel.
    static let maxPlausibleDuration: TimeInterval = 12 * 3600
    /// Darunter war es nur GPS-Rauschen am abgestellten Auto.
    static let minimumKm = 0.2
    /// Grobe Annahme für die Ankunftszeit, solange keine berechnete Fahrzeit vorliegt.
    static let assumedSpeedKmh = 50.0

    static let noteStraightLine = "GPS-Fahrt (geschätzt, bitte prüfen: Aufzeichnung unterbrochen, Strecke teils Luftlinie)"
    static let noteRoute        = "GPS-Fahrt (geschätzt, bitte prüfen: Aufzeichnung unterbrochen, Strecke teils berechnet)"
    static let noteNoEnd        = "GPS-Fahrt (unvollständig, bitte prüfen: Aufzeichnung unterbrochen, Ziel unbekannt)"

    init(startedAt: Date, recordedKm: Double, start: CLLocation?, last: CLLocation?) {
        self.startedAt = startedAt
        self.recordedKm = recordedKm
        self.start = start
        self.last = last
    }

    /// nil, wenn laut App Group keine Aufzeichnung läuft oder die Startzeit fehlt.
    init?(defaults ud: UserDefaults) {
        guard ud.bool(forKey: "gpsIsRecording"), let startedAt = ud.object(forKey: "gpsStartedAt") as? Double else { return nil }
        func location(_ prefix: String, at time: Double) -> CLLocation? {
            guard let lat = ud.object(forKey: prefix + "Lat") as? Double,
                  let lon = ud.object(forKey: prefix + "Lon") as? Double else { return nil }
            return CLLocation(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon), altitude: 0,
                              horizontalAccuracy: 0, verticalAccuracy: -1, timestamp: Date(timeIntervalSince1970: time))
        }
        self.init(
            startedAt: Date(timeIntervalSince1970: startedAt),
            recordedKm: ud.double(forKey: "gpsKm"),
            start: location("gpsStart", at: startedAt),
            last: location("gpsLast", at: ud.object(forKey: "gpsLastAt") as? Double ?? startedAt)
        )
    }

    /// Ab hier fehlt die Aufzeichnung.
    var gapStart: CLLocation? { last ?? start }

    /// Aufgezeichnete Strecke plus fehlendes Stück (Luftlinie oder berechnete Route).
    func totalKm(gapKm: Double) -> Double { recordedKm + gapKm }

    func straightGapKm(to destination: CLLocation?) -> Double {
        guard let destination, let gapStart else { return 0 }
        return gapStart.distance(from: destination) / 1000
    }

    /// Die App wird oft erst lange nach der Ankunft wieder gestartet. Liegt "jetzt" deutlich nach
    /// der erwarteten Ankunft, gilt die erwartete Zeit.
    func endTime(now: Date, gapTravelTime: TimeInterval) -> Date {
        let expected = (last?.timestamp ?? startedAt).addingTimeInterval(gapTravelTime)
        return now.timeIntervalSince(expected) > 15 * 60 ? expected : max(now, startedAt)
    }

    static func assumedTravelTime(km: Double) -> TimeInterval { km / assumedSpeedKmh * 3600 }
}
