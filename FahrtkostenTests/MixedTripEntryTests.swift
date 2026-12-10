import XCTest
@testable import Fahrtkosten

/// Deckt die rechtlich korrekte Erfassung einer Geschäftsfahrt mit privater Unterbrechung als
/// drei getrennte Fahrten mit fortlaufendem Kilometerstand ab (siehe MixedTripEntryView,
/// Ersatz für die alte "Gemischt"-Einzeilen-Eingabe mit geschätztem Privatanteil).
final class MixedTripEntryTests: XCTestCase {

    private var store: DataStore!

    override func setUp() {
        super.setUp()
        store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.changeLog = []
        store.kmRate = 0.38
    }

    /// Simuliert exakt, was MixedTripEntryView.save() beim Speichern anlegt: drei Trips mit
    /// fortlaufendem Kilometerstand (Ende einer Etappe = Start der nächsten), Arten
    /// geschäftlich/privat/geschäftlich.
    private func addThreeLegTrip(start: Double) {
        let trip1 = Trip(from: "Büro", to: "Kunde A", km: 30, note: "Fahrt mit privater Unterbrechung (Etappe 1/3)",
                          art: .geschaeftlich, purpose: "Kundentermin A",
                          odometerStart: start, odometerEnd: start + 30)
        let trip2 = Trip(from: "Kunde A", to: "Zuhause", km: 10, note: "Fahrt mit privater Unterbrechung (Etappe 2/3)",
                          art: .privat,
                          odometerStart: start + 30, odometerEnd: start + 40)
        let trip3 = Trip(from: "Zuhause", to: "Kunde B", km: 20, note: "Fahrt mit privater Unterbrechung (Etappe 3/3)",
                          art: .geschaeftlich, purpose: "Kundentermin B",
                          odometerStart: start + 40, odometerEnd: start + 60)
        store.addTrip(trip1)
        store.addTrip(trip2)
        store.addTrip(trip3)
    }

    func testThreeLegsHaveCorrectArtsAndChainedOdometer() {
        addThreeLegTrip(start: 10_000)
        XCTAssertEqual(store.trips.count, 3)
        let sorted = store.trips.sorted { $0.odometerStart! < $1.odometerStart! }
        XCTAssertEqual(sorted[0].art, .geschaeftlich)
        XCTAssertEqual(sorted[1].art, .privat)
        XCTAssertEqual(sorted[2].art, .geschaeftlich)
        // Jede Etappe beginnt exakt dort, wo die vorherige endete.
        XCTAssertEqual(sorted[0].odometerEnd, sorted[1].odometerStart)
        XCTAssertEqual(sorted[1].odometerEnd, sorted[2].odometerStart)
    }

    func testOnlyBusinessLegsAreReimbursed() {
        addThreeLegTrip(start: 10_000)
        // 30 km (Etappe 1) + 20 km (Etappe 3) geschäftlich, 10 km (Etappe 2) privat bleibt außen vor.
        XCTAssertEqual(tripReimbursement(store.trips, rate: store.kmRate), 50 * 0.38, accuracy: 0.001)
    }

    func testLastOdometerEndContinuesAfterThirdLeg() {
        addThreeLegTrip(start: 10_000)
        // Eine normale Folgefahrt muss nahtlos beim Ende der dritten Etappe weitermachen.
        XCTAssertEqual(store.lastOdometerEnd(before: Date().addingTimeInterval(60)), 10_060)
    }

    func testEachLegKeepsOwnPurposeAndNoMixedTripFieldsSet() {
        addThreeLegTrip(start: 10_000)
        for trip in store.trips {
            XCTAssertNil(trip.privateKmPortion)
            XCTAssertNil(trip.mixedTripReason)
        }
        let business = store.trips.filter { $0.art == .geschaeftlich }
        XCTAssertEqual(Set(business.map { $0.purpose }), Set(["Kundentermin A", "Kundentermin B"]))
    }
}
