import XCTest
import CoreLocation
@testable import Fahrtkosten

@MainActor
final class InterruptedTripTests: XCTestCase {
    private let suite = "test.interrupted.trip"
    private var ud: UserDefaults!
    private let started = Date(timeIntervalSince1970: 1_800_000_000)
    // Gessertshausen → Diedorf, Fahrt vom 31.12.2026
    private let home = CLLocation(latitude: 48.3530, longitude: 10.7770)

    override func setUp() async throws {
        ud = UserDefaults(suiteName: suite)
        ud.removePersistentDomain(forName: suite)
    }
    override func tearDown() async throws { ud.removePersistentDomain(forName: suite) }

    private func writeState(km: Double, last: (Double, Double, TimeInterval)? = nil) {
        ud.set(true, forKey: "gpsIsRecording")
        ud.set(started.timeIntervalSince1970, forKey: "gpsStartedAt")
        ud.set(km, forKey: "gpsKm")
        ud.set(48.3320, forKey: "gpsStartLat"); ud.set(10.7330, forKey: "gpsStartLon")
        if let last {
            ud.set(last.0, forKey: "gpsLastLat"); ud.set(last.1, forKey: "gpsLastLon")
            ud.set(started.timeIntervalSince1970 + last.2, forKey: "gpsLastAt")
        }
    }

    func testNothingToRescueWithoutRunningRecording() {
        XCTAssertNil(InterruptedTrip(defaults: ud))
        writeState(km: 1)
        ud.set(false, forKey: "gpsIsRecording")
        XCTAssertNil(InterruptedTrip(defaults: ud))
    }

    func testTripWithoutRecordedKilometresIsEstimatedFromStart() throws {
        writeState(km: 0)
        let trip = try XCTUnwrap(InterruptedTrip(defaults: ud))
        let gap = trip.straightGapKm(to: home)
        XCTAssertEqual(gap, 4.0, accuracy: 0.3)
        XCTAssertGreaterThan(trip.totalKm(gapKm: gap), InterruptedTrip.minimumKm)
    }

    func testRecordedPartCountsAndOnlyTheRestIsEstimated() throws {
        writeState(km: 12, last: (48.3530, 10.7770, 600))
        let trip = try XCTUnwrap(InterruptedTrip(defaults: ud))
        XCTAssertEqual(trip.totalKm(gapKm: trip.straightGapKm(to: home)), 12, accuracy: 0.01)
    }

    func testUnknownDestinationAddsNothing() throws {
        writeState(km: 3)
        XCTAssertEqual(try XCTUnwrap(InterruptedTrip(defaults: ud)).straightGapKm(to: nil), 0)
    }

    func testEndTimeIsNowOnlyWhenPlausible() throws {
        writeState(km: 0)
        let trip = try XCTUnwrap(InterruptedTrip(defaults: ud))
        let soon = started.addingTimeInterval(9 * 60)
        XCTAssertEqual(trip.endTime(now: soon, gapTravelTime: 480), soon)
        // App erst drei Stunden später geöffnet: erwartete Ankunft statt "jetzt".
        XCTAssertEqual(trip.endTime(now: started.addingTimeInterval(3 * 3600), gapTravelTime: 480), started.addingTimeInterval(480))
    }

    func testEstimatedNotesAreRecognisedAsAutomaticTrips() {
        for note in [InterruptedTrip.noteRoute, InterruptedTrip.noteStraightLine, InterruptedTrip.noteNoEnd] {
            XCTAssertTrue(note.contains("GPS"))
            XCTAssertTrue(note.contains("bitte prüfen"))
        }
    }
}
