import XCTest
@testable import Fahrtkosten

/// Mehrere kurze automatische Stopps hintereinander (z. B. Brief einwerfen, kurz halten)
/// sollen zu einer Fahrt zusammengeführt werden statt als viele Mini-Fahrten gespeichert zu
/// werden. Kundenfeedback von Daniela Rupprecht, 2026-12-08.
final class AutoTripMergeTests: XCTestCase {

    private func date(_ h: Int, _ m: Int) -> Date {
        var c = DateComponents()
        c.year = 2026; c.month = 12; c.day = 8; c.hour = h; c.minute = m
        return Calendar.current.date(from: c)!
    }

    func testMergesTripStartingShortlyAfterPreviousAutoTripEnds() {
        var trips = [Trip(
            from: "A", to: "B", km: 1, note: "GPS via Kurzbefehl",
            startTime: date(17, 0), endTime: date(17, 5)
        )]
        let next = Trip(
            from: "B", to: "C", km: 2, note: "GPS via Kurzbefehl",
            startTime: date(17, 8), endTime: date(17, 15)
        )
        AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 1)
        XCTAssertEqual(trips[0].from, "A")
        XCTAssertEqual(trips[0].to, "C")
        XCTAssertEqual(trips[0].km, 3, accuracy: 0.001)
        XCTAssertEqual(trips[0].endTime, date(17, 15))
    }

    func testDoesNotMergeAcrossLongGap() {
        var trips = [Trip(
            from: "A", to: "B", km: 1, note: "GPS via Kurzbefehl",
            startTime: date(17, 0), endTime: date(17, 5)
        )]
        let next = Trip(
            from: "B", to: "C", km: 2, note: "GPS via Kurzbefehl",
            startTime: date(17, 20), endTime: date(17, 30)
        )
        AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 2)
    }

    func testDoesNotMergeIntoAlreadyReviewedTrip() {
        var reviewed = Trip(
            from: "A", to: "B", km: 1, note: "GPS via Kurzbefehl",
            startTime: date(17, 0), endTime: date(17, 5)
        )
        reviewed.purpose = "Kundentermin"
        var trips = [reviewed]
        let next = Trip(
            from: "B", to: "C", km: 2, note: "GPS via Kurzbefehl",
            startTime: date(17, 8), endTime: date(17, 15)
        )
        AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 2)
    }

    func testDoesNotMergeManuallyEnteredTrips() {
        var trips = [Trip(
            from: "A", to: "B", km: 1, note: "Via Siri gestartet",
            startTime: date(17, 0), endTime: date(17, 5)
        )]
        let next = Trip(
            from: "B", to: "C", km: 2, note: "Via Siri gestartet",
            startTime: date(17, 8), endTime: date(17, 15)
        )
        AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 2)
    }
}
