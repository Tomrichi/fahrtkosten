import XCTest
import CoreLocation
@testable import Fahrtkosten

/// Bugreport 2027-01-01: Aufzeichnung ohne Fahrt (GPS-Messfehler) und im daneben geparkten
/// Auto ohne Beacon. Zeiten aus den Protokollen vom 31.12.2026 und 01.01.2027.
@MainActor
final class BeaconTripCheckTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_798_000_000)
    private func at(_ s: TimeInterval) -> Date { start.addingTimeInterval(s) }
    private func fix(_ meters: Double, _ s: TimeInterval, speed: Double = 12, accuracy: Double = 8) -> CLLocation {
        CLLocation(coordinate: CLLocationCoordinate2D(latitude: 48 + meters / 111_200, longitude: 10), altitude: 0,
                   horizontalAccuracy: accuracy, verticalAccuracy: 10, course: 0, speed: speed, timestamp: at(s))
    }
    private func check(inRange: Bool = true) -> BeaconTripCheck {
        var c = BeaconTripCheck(startedAt: start, beaconInRange: inRange)
        c.moved(to: fix(0, 0), now: start)
        return c
    }
    private func drive(_ c: inout BeaconTripCheck, from: Int, to: Int) {
        for s in from...to { c.moved(to: fix(Double(s) * 12, Double(s)), now: at(Double(s))) }
    }
    private func movement(_ fixes: [CLLocation]) -> String? {
        BeaconTripCheck.movementDetail(fixes: fixes, minSpeed: 2.5, minDistance: 60)
    }

    // MARK: Losfahren

    func testSingleSpeedSpikeIsNoMovement() {
        XCTAssertNil(movement([fix(0, 0, speed: 2.6, accuracy: 11)]))   // 18:12
        XCTAssertNil(movement([fix(0, 0, speed: 3.3, accuracy: 30)]))   // 05:13
        XCTAssertNil(movement([fix(0, 0, speed: 3.3), fix(3, 1, speed: 0), fix(1, 2, speed: 2.8)]))
        XCTAssertNil(movement((0..<5).map { fix(Double($0 % 2), Double($0), speed: 3) }))   // schnell, aber auf der Stelle
    }
    func testJumpBetweenInaccurateFixesIsNoMovement() {
        XCTAssertNil(movement([fix(0, 0, speed: 0, accuracy: 60), fix(80, 1, speed: 0, accuracy: 20)]))
    }
    func testRealDepartureIsMovement() {
        XCTAssertNotNil(movement([fix(0, 0, speed: 1), fix(5, 1, speed: 4), fix(15, 2, speed: 9), fix(30, 3, speed: 12)]))
        XCTAssertNotNil(movement([fix(0, 0, speed: 1.7, accuracy: 21), fix(62, 2, speed: -1, accuracy: 7)]))   // 16:44
    }

    // MARK: Eigenes oder anderes Auto

    func testOtherCarWithBeaconAlreadyOutOfRange() {   // 18:15
        var c = check(inRange: false)
        drive(&c, from: 1, to: 89)
        XCTAssertEqual(c.verdict(now: at(89)), .unknown)
        XCTAssertEqual(c.verdict(now: at(90)), .otherCar)
    }
    func testOtherCarParkedNextToBeaconLosesItOnTheWay() {
        var c = check()
        drive(&c, from: 1, to: 40)
        c.beaconLost(at: fix(480, 40), lastDrivingAt: at(40), now: at(40))
        drive(&c, from: 41, to: 130)
        XCTAssertEqual(c.verdict(now: at(130)), .otherCar)
    }
    func testOwnCarWithShortDropout() {   // 16:44: Austritt nach 67 s, 5 s später zurück
        var c = check()
        drive(&c, from: 1, to: 67)
        c.beaconLost(at: fix(804, 67), lastDrivingAt: at(67), now: at(67))
        XCTAssertEqual(c.verdict(now: at(67)), .unknown)
        c.beaconSeen(at: fix(864, 72))
        XCTAssertEqual(c.verdict(now: at(1000)), .ownCar)
    }
    func testOwnCarWithoutAnyDropout() {
        var c = check()
        drive(&c, from: 1, to: 120)
        XCTAssertEqual(c.verdict(now: at(120)), .ownCar)
    }
    func testFlappingAtTheParkingSpotProvesNothing() {
        var c = check()
        c.beaconLost(at: fix(30, 10), lastDrivingAt: at(10), now: at(10))
        c.beaconSeen(at: fix(50, 12))
        XCTAssertFalse(c.confirmed)
    }
    func testShortOwnTripConfirmedByGettingOut() {
        var c = check()
        drive(&c, from: 1, to: 50)   // 600 m
        c.beaconLost(at: fix(600, 50), lastDrivingAt: at(50), now: at(85))
        XCTAssertEqual(c.verdict(now: at(85)), .ownCar)
    }
    func testOtherCarWaitingAtTrafficLightIsNotConfirmed() {
        var c = check()
        drive(&c, from: 1, to: 25)   // 300 m, dann Ampel
        c.beaconLost(at: fix(300, 25), lastDrivingAt: at(25), now: at(40))
        XCTAssertFalse(c.confirmed)
        XCTAssertEqual(c.verdict(now: at(130)), .otherCar)
    }
    func testAppReopenedInOwnCarAfterKill() {
        var c = check()
        c.resumed(at: fix(4000, 400, speed: 0), now: at(400))
        XCTAssertEqual(c.verdict(now: at(400)), .ownCar)
    }
    func testOwnCarWhileAppWasSuspended() throws {   // 16:21: keine Punkte unterwegs, Austritt am Ziel
        var c = check()
        c = try JSONDecoder().decode(BeaconTripCheck.self, from: JSONEncoder().encode(c))
        c.beaconLost(at: nil, lastDrivingAt: nil, now: at(500))
        XCTAssertEqual(c.verdict(now: at(700)), .unknown)
        c.moved(to: fix(4000, 510, speed: 0), now: at(510))
        XCTAssertEqual(c.verdict(now: at(510)), .ownCar)
    }
}
