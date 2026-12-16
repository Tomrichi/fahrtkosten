import XCTest
import CoreLocation
@testable import Fahrtkosten

/// Deckt die GoBD-Nachbesserungen ab: GPS-Routen-Kodierung (encodeRoute) und die
/// Zeitnähe-Prüfung (wasCreatedLate), die den "angelegt"-Zeitstempel aus dem
/// Änderungsprotokoll gegen das (frei editierbare) Fahrtdatum abgleicht.
final class GoBDComplianceTests: XCTestCase {

    private var store: DataStore!

    override func setUp() {
        super.setUp()
        store = DataStore()
        store.fahrtenbuchModusEnabled = false
        store.trips = []
        store.changeLog = []
    }

    // MARK: - encodeRoute

    func testEncodeRouteReturnsNilForSingleOrNoPoints() {
        XCTAssertNil(encodeRoute([]))
        XCTAssertNil(encodeRoute([CLLocationCoordinate2D(latitude: 48.775, longitude: 9.182)]))
    }

    func testEncodeRouteJoinsPointsWithSemicolon() {
        let coords = [
            CLLocationCoordinate2D(latitude: 48.775, longitude: 9.182),
            CLLocationCoordinate2D(latitude: 48.776, longitude: 9.183)
        ]
        XCTAssertEqual(encodeRoute(coords), "48.77500,9.18200;48.77600,9.18300")
    }

    func testEncodeRouteDecimatesLongRoutesToMaxPoints() {
        let coords = (0..<1000).map { CLLocationCoordinate2D(latitude: Double($0) / 1000, longitude: 9.0) }
        let encoded = encodeRoute(coords, maxPoints: 200)!
        let pointCount = encoded.split(separator: ";").count
        XCTAssertLessThanOrEqual(pointCount, 200)
        XCTAssertGreaterThan(pointCount, 1)
    }

    // MARK: - wasCreatedLate

    private func sampleTrip(date: Date) -> Trip {
        Trip(from: "A", to: "B", date: date, km: 10)
    }

    func testNotLateWithoutChangeLogEntry() {
        let trip = sampleTrip(date: Date().addingTimeInterval(-30 * 86400))
        XCTAssertFalse(store.wasCreatedLate(trip))
    }

    func testNotLateWhenCreatedWithinThreshold() {
        let tripDate = Date().addingTimeInterval(-3 * 86400)
        let trip = sampleTrip(date: tripDate)
        store.changeLog = [ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: trip.id, changeType: .created,
            timestamp: Date(), snapshotBefore: nil, snapshotAfter: nil,
            previousHash: "genesis", hash: "abc"
        )]
        XCTAssertFalse(store.wasCreatedLate(trip))
    }

    func testLateWhenCreatedAfterThreshold() {
        let tripDate = Date().addingTimeInterval(-10 * 86400)
        let trip = sampleTrip(date: tripDate)
        store.changeLog = [ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: trip.id, changeType: .created,
            timestamp: Date(), snapshotBefore: nil, snapshotAfter: nil,
            previousHash: "genesis", hash: "abc"
        )]
        XCTAssertTrue(store.wasCreatedLate(trip))
    }

    /// Das Verspätet-Flag darf sich nicht durch bloßes nachträgliches Ändern des Datumsfelds
    /// entfernen lassen – entscheidend ist das Datum, wie es im unveränderlichen
    /// ".created"-Snapshot festgehalten wurde, nicht der aktuelle, frei editierbare Wert.
    func testStillLateAfterDateFieldWasEditedToLookRecent() {
        let originalDate = Date().addingTimeInterval(-10 * 86400)
        var trip = sampleTrip(date: originalDate)
        store.changeLog = [ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: trip.id, changeType: .created,
            timestamp: Date(), snapshotBefore: nil, snapshotAfter: try? JSONEncoder().encode(trip),
            previousHash: "genesis", hash: "abc"
        )]
        // Datum nachträglich "korrigiert" – der Prüfer sieht nur noch den bearbeiteten Wert.
        trip.date = Date().addingTimeInterval(-1 * 86400)
        XCTAssertTrue(store.wasCreatedLate(trip))
    }

    // MARK: - wasPurposeAddedLate (GPS-Fahrten: Zweck darf nur 7 Tage nachträglich eingetragen werden)

    private func gpsTrip(id: UUID, date: Date, purpose: String) -> Trip {
        Trip(id: id, from: "A", to: "B", date: date, km: 10, note: "GPS via Kurzbefehl", purpose: purpose)
    }

    func testNotLateWhenPurposeAddedWithinThreshold() {
        let tripDate = Date().addingTimeInterval(-10 * 86400)
        let id = UUID()
        let before = gpsTrip(id: id, date: tripDate, purpose: "")
        let after  = gpsTrip(id: id, date: tripDate, purpose: "Kundentermin")
        store.changeLog = [
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .created,
                           timestamp: tripDate, snapshotBefore: nil, snapshotAfter: nil,
                           previousHash: "genesis", hash: "a"),
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .updated,
                           timestamp: tripDate.addingTimeInterval(3 * 86400),
                           snapshotBefore: try? JSONEncoder().encode(before),
                           snapshotAfter:  try? JSONEncoder().encode(after),
                           previousHash: "a", hash: "b")
        ]
        XCTAssertFalse(store.wasCreatedLate(after))
    }

    func testLateWhenPurposeAddedAfterThreshold() {
        let tripDate = Date().addingTimeInterval(-20 * 86400)
        let id = UUID()
        let before = gpsTrip(id: id, date: tripDate, purpose: "")
        let after  = gpsTrip(id: id, date: tripDate, purpose: "Kundentermin")
        store.changeLog = [
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .created,
                           timestamp: tripDate, snapshotBefore: nil, snapshotAfter: nil,
                           previousHash: "genesis", hash: "a"),
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .updated,
                           timestamp: tripDate.addingTimeInterval(15 * 86400),
                           snapshotBefore: try? JSONEncoder().encode(before),
                           snapshotAfter:  try? JSONEncoder().encode(after),
                           previousHash: "a", hash: "b")
        ]
        XCTAssertTrue(store.wasCreatedLate(after))
    }

    func testNotLateForManuallyEnteredTripWithLatePurposeChange() {
        // Nur bei automatisch erfassten (GPS-)Fahrten gilt die Ausnahme für den Zweck – eine
        // rein manuell eingetragene Fahrt muss weiterhin als Ganzes zeitnah erfasst sein.
        let tripDate = Date().addingTimeInterval(-20 * 86400)
        let id = UUID()
        let before = Trip(id: id, from: "A", to: "B", date: tripDate, km: 10, note: "", purpose: "")
        let after  = Trip(id: id, from: "A", to: "B", date: tripDate, km: 10, note: "", purpose: "Kundentermin")
        store.changeLog = [
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .created,
                           timestamp: tripDate, snapshotBefore: nil, snapshotAfter: nil,
                           previousHash: "genesis", hash: "a"),
            ChangeLogEntry(id: UUID(), entityType: .trip, entityID: id, changeType: .updated,
                           timestamp: tripDate.addingTimeInterval(15 * 86400),
                           snapshotBefore: try? JSONEncoder().encode(before),
                           snapshotAfter:  try? JSONEncoder().encode(after),
                           previousHash: "a", hash: "b")
        ]
        XCTAssertFalse(store.wasCreatedLate(after))
    }
}
