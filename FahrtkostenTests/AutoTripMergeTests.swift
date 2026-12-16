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
        let result = AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 1)
        XCTAssertEqual(trips[0].from, "A")
        XCTAssertEqual(trips[0].to, "C")
        XCTAssertEqual(trips[0].km, 3, accuracy: 0.001)
        XCTAssertEqual(trips[0].endTime, date(17, 15))

        // Rückgabewert muss die Zusammenführung widerspiegeln (für die Fahrtenbuch-
        // Protokollierung: ein .merged-Ergebnis wird als .updated statt .created geloggt).
        guard case .merged(let before, let after) = result else {
            return XCTFail("Erwartete .merged, bekam \(result)")
        }
        XCTAssertEqual(before.to, "B")
        XCTAssertEqual(after.to, "C")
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
        let result = AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 2)
        guard case .appended(let appended) = result else {
            return XCTFail("Erwartete .appended, bekam \(result)")
        }
        XCTAssertEqual(appended.id, next.id)
    }

    /// Stau/Stillstand: Automation stoppt und startet zwischenzeitlich fälschlich neu, obwohl
    /// sich das Fahrzeug nicht von der Stelle bewegt hat – Lücke liegt über `gapThreshold`
    /// (5 Min.), aber Start- und Endposition sind praktisch identisch. Kundenfeedback Tom,
    /// 2026-12-11.
    func testMergesAcrossLongGapWhenSameLocation() {
        var trips = [Trip(
            from: "A", to: "Stau", km: 1, note: "GPS via Kurzbefehl",
            startTime: date(17, 0), endTime: date(17, 5),
            routeCoordinatesEncoded: "48.00000,10.00000;48.00010,10.00010"
        )]
        let next = Trip(
            from: "Stau", to: "C", km: 0, note: "GPS via Kurzbefehl",
            startTime: date(17, 35), endTime: date(17, 36),
            routeCoordinatesEncoded: "48.00011,10.00011;48.00012,10.00012"
        )
        AutoTripMerge.appendOrMerge(next, into: &trips)

        XCTAssertEqual(trips.count, 1)
        XCTAssertEqual(trips[0].to, "C")
        XCTAssertEqual(trips[0].endTime, date(17, 36))
    }

    /// Großer Zeitabstand UND unterschiedlicher Ort (z. B. morgens und abends am selben
    /// Wochentag, aber andere Strecke) darf weiterhin nicht zusammengeführt werden.
    func testDoesNotMergeAcrossLongGapAtDifferentLocation() {
        var trips = [Trip(
            from: "A", to: "B", km: 1, note: "GPS via Kurzbefehl",
            startTime: date(17, 0), endTime: date(17, 5),
            routeCoordinatesEncoded: "48.00000,10.00000;48.00010,10.00010"
        )]
        let next = Trip(
            from: "D", to: "E", km: 2, note: "GPS via Kurzbefehl",
            startTime: date(17, 35), endTime: date(17, 45),
            routeCoordinatesEncoded: "49.50000,11.50000;49.50010,11.50010"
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
