import XCTest
import CoreLocation
@testable import Fahrtkosten

/// Streckenberechnung inkl. Aufzeichnungslücken (Bugreport 2026-12-31: 0,01 km statt rund 4 km).
@MainActor
final class TrackedDistanceTests: XCTestCase {

    private func fix(meters: Double, speed: Double, at seconds: TimeInterval) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 48.0 + meters / 111_200, longitude: 10.0),
            altitude: 0, horizontalAccuracy: 10, verticalAccuracy: 10,
            course: 0, speed: speed, timestamp: Date(timeIntervalSince1970: 1_798_000_000 + seconds)
        )
    }

    func testCountsMovingFixes() {
        let d = LocationTracker.trackedDistance([fix(meters: 0, speed: 10, at: 0), fix(meters: 100, speed: 10, at: 10), fix(meters: 200, speed: 10, at: 20)])
        XCTAssertEqual(d, 200, accuracy: 2)
    }

    func testIgnoresJitterWhileStanding() {
        let d = LocationTracker.trackedDistance([fix(meters: 0, speed: 0, at: 0), fix(meters: 15, speed: 0, at: 10), fix(meters: 0, speed: 0, at: 120)])
        XCTAssertEqual(d, 0)
    }

    func testCountsGapEvenIfCarAlreadyStands() {
        let d = LocationTracker.trackedDistance([fix(meters: 0, speed: 10, at: 0), fix(meters: 4000, speed: 0, at: 470)])
        XCTAssertEqual(d, 4000, accuracy: 20)
    }

    func testEmptyAndSingleFix() {
        XCTAssertEqual(LocationTracker.trackedDistance([]), 0)
        XCTAssertEqual(LocationTracker.trackedDistance([fix(meters: 0, speed: 5, at: 0)]), 0)
    }
}
