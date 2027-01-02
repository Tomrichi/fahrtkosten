import XCTest
import CoreLocation
@testable import Fahrtkosten

/// Fahrtende nach Verlassen der iBeacon-Region: Abstand zum Parkplatz oder Standzeit.
/// Bugreport Tom, 2026-12-30: rund 50 m vom Auto entfernt dauerte es immer volle 3 Minuten.
@MainActor
final class BeaconExitDecisionTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_798_000_000)

    /// `meters` nördlich eines festen Punkts, `age` Sekunden vor `now`.
    private func fix(meters: Double, speed: Double, age: TimeInterval, accuracy: Double = 10) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 48.0 + meters / 111_200, longitude: 10.0),
            altitude: 0, horizontalAccuracy: accuracy, verticalAccuracy: 10,
            course: 0, speed: speed, timestamp: now.addingTimeInterval(-age)
        )
    }

    private func stops(_ fixes: [CLLocation], standstill: TimeInterval? = nil) -> Bool {
        let standstill = standstill ?? LocationTracker.beaconStandstillDuration
        if case .stop = LocationTracker.beaconExitDecision(fixes: fixes, now: now, standstill: standstill) { return true }
        return false
    }

    func testStopsFiftyMetersFromParkedCar() {
        XCTAssertTrue(stops([fix(meters: 0, speed: 5, age: 30), fix(meters: 50, speed: 1.2, age: 1)]))
    }

    func testStopsWhenStandingLongEnoughNearCar() {
        XCTAssertTrue(stops([fix(meters: 0, speed: 5, age: 50), fix(meters: 8, speed: 0, age: 1)]))
    }

    func testKeepsRunningDuringShortStop() {
        XCTAssertFalse(stops([fix(meters: 0, speed: 5, age: 25), fix(meters: 8, speed: 0, age: 1)]))
    }

    func testKeepsRunningWhileDriving() {
        XCTAssertFalse(stops([fix(meters: 0, speed: 15, age: 60), fix(meters: 900, speed: 15, age: 1)]))
    }

    func testStaleFixNeverStops() {
        XCTAssertFalse(stops([fix(meters: 0, speed: 15, age: 120), fix(meters: 50, speed: 0, age: 60)]))
        XCTAssertFalse(stops([]))
    }

    func testInaccurateFixDoesNotCountAsDistance() {
        XCTAssertFalse(stops([fix(meters: 0, speed: 5, age: 20), fix(meters: 50, speed: 0, age: 1, accuracy: 60)]))
    }

    func testAppOpenNeedsOnlyShortStandstill() {
        let fixes = [fix(meters: 0, speed: 5, age: 15), fix(meters: 5, speed: 0, age: 1)]
        XCTAssertFalse(stops(fixes))
        XCTAssertTrue(stops(fixes, standstill: LocationTracker.beaconStandstillDurationOnAppOpen))
    }

    func testArrivalIsLastDrivingFixNotSaveTime() {
        let now = Date()
        let fixes = [fix(meters: 0, speed: 15, age: 400), fix(meters: 900, speed: 5, age: 188), fix(meters: 905, speed: 0, age: 1)]
        XCTAssertEqual(LocationTracker.arrivalDate(fixes: fixes, start: nil, now: now), fixes[1].timestamp)
        XCTAssertEqual(LocationTracker.arrivalDate(fixes: [fixes[2]], start: nil, now: now), now)
        let lateStart = fixes[1].timestamp.addingTimeInterval(10)
        XCTAssertEqual(LocationTracker.arrivalDate(fixes: fixes, start: lateStart, now: now), lateStart)
    }
}
