import Foundation
import CoreLocation

/// Prüft bei einer vom iBeacon gestarteten Fahrt, ob der Beacon wirklich mitfährt. Der Kontakt beim
/// Losfahren allein beweist nichts: Steht ein zweites Auto neben dem eigenen, ist der Beacon dort
/// ebenfalls zu empfangen (Bugreport 2027-01-01: 14 km im anderen Auto aufgezeichnet).
/// Codable, damit der Stand einen von iOS beendeten Prozess überlebt.
struct BeaconTripCheck: Codable, Equatable {
    /// So weit reicht kein Fahrzeug-Beacon, auch mit GPS-Ungenauigkeit. Kürzere Fahrten werden
    /// gar nicht erst gespeichert.
    static let ownCarDistance: CLLocationDistance = 200
    /// iOS meldet das Verlassen der Region erst rund 30 Sekunden nach dem letzten Kontakt. Erst
    /// wenn sie deutlich länger als das fern vom Startort noch "innerhalb" ist, zählt das als Beleg.
    static let exitReportDelay: TimeInterval = 90
    /// Dasselbe beim Aussteigen: Im anderen Auto kommt der Austritt spätestens gut 30 Sekunden nach
    /// dem Startort, auch wenn man dann gerade an einer Ampel steht.
    static let exitReportDelayStanding: TimeInterval = 45
    /// So lange darf der Beacon unterwegs fehlen (Funkaussetzer), bevor es als fremdes Auto gilt.
    static let maxLostDuration: TimeInterval = 90
    /// Kommt der Austritt erst nach dieser Zeit, war der Beacon unterwegs dabei, auch wenn
    /// dazwischen Standortpunkte fehlen.
    static let longContact: TimeInterval = 180

    enum Verdict { case ownCar, otherCar, unknown }

    let startedAt: Date
    private var startLat: Double?
    private var startLon: Double?
    private var farSince: Date?
    private var lostAt: Date?
    private(set) var confirmed = false

    init(startedAt: Date, beaconInRange: Bool) {
        self.startedAt = startedAt
        lostAt = beaconInRange ? nil : startedAt
    }

    private func isFar(_ location: CLLocation?) -> Bool {
        guard let location, let startLat, let startLon else { return false }
        return location.distance(from: CLLocation(latitude: startLat, longitude: startLon)) >= Self.ownCarDistance
    }

    mutating func moved(to location: CLLocation, now: Date) {
        if startLat == nil {
            startLat = location.coordinate.latitude
            startLon = location.coordinate.longitude
        }
        guard !confirmed, isFar(location) else { return }
        if let lostAt {
            if lostAt.timeIntervalSince(startedAt) >= Self.longContact { confirmed = true }
        } else if let farSince {
            if now.timeIntervalSince(farSince) >= Self.exitReportDelay { confirmed = true }
        } else {
            farSince = now
        }
    }

    /// Frischer Kontakt (Region betreten oder Ranging).
    mutating func beaconSeen(at location: CLLocation?) {
        if isFar(location) { confirmed = true }
        lostAt = nil
    }

    /// Region verlassen. `lastDrivingAt`: letzter Fix mit Fahrgeschwindigkeit. Steht das Auto dann
    /// schon, fern vom Startort, ist man gerade ausgestiegen – der Beacon war also dabei.
    mutating func beaconLost(at location: CLLocation?, lastDrivingAt: Date?, now: Date) {
        if let location { moved(to: location, now: now) }
        if isFar(location), lostAt == nil, let lastDrivingAt, now.timeIntervalSince(lastDrivingAt) >= 10,
           let farSince, now.timeIntervalSince(farSince) >= Self.exitReportDelayStanding { confirmed = true }
        if lostAt == nil { lostAt = now }
        farSince = nil
    }

    /// Nach einem Neustart der App: Einen Austritt hätte iOS gemeldet und dafür die App geweckt.
    /// Ohne diese Meldung ist der Beacon also noch da, auch fern vom Startort.
    mutating func resumed(at location: CLLocation, now: Date) {
        moved(to: location, now: now)
        if lostAt == nil, isFar(location), now.timeIntervalSince(startedAt) >= Self.longContact { confirmed = true }
    }

    func verdict(now: Date) -> Verdict {
        if confirmed { return .ownCar }
        guard let lostAt, now.timeIntervalSince(lostAt) >= Self.maxLostDuration,
              lostAt.timeIntervalSince(startedAt) < Self.longContact else { return .unknown }
        return .otherCar
    }

    // MARK: - Losfahren erkennen

    /// Beschreibung fürs Protokoll, sobald die Fixe seit dem Beacon-Kontakt echtes Losfahren
    /// zeigen, sonst nil. Ein einzelner Geschwindigkeitswert reicht nicht: Der erste Fix nach dem
    /// GPS-Start meldete im Stand 9 bzw. 12 km/h (Bugreport 2027-01-01).
    static func movementDetail(fixes: [CLLocation], minSpeed: CLLocationSpeed, minDistance: CLLocationDistance) -> String? {
        guard let first = fixes.first, let last = fixes.last else { return nil }
        let fast = Array(fixes.reversed().prefix(while: { $0.speed >= minSpeed }))
        if fast.count >= 3, let begin = fast.last, last.distance(from: begin) >= 20 {
            return String(format: "%.1f km/h, %d Fixe", last.speed * 3.6, fast.count)
        }
        // Ungenaue Fixe springen leicht um mehr als 60 m, ohne dass sich etwas bewegt.
        let needed = max(minDistance, first.horizontalAccuracy + last.horizontalAccuracy + 30)
        return last.distance(from: first) >= needed ? "Strecke ≥\(Int(needed))m" : nil
    }
}
