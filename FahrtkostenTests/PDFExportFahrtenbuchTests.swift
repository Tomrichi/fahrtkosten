import XCTest
@testable import Fahrtkosten

/// Smoke-Test: PDF-Export mit aktivem Fahrtenbuchmodus (Kilometerstand-Zeile + Anhang
/// Änderungsprotokoll) darf nicht abstürzen und muss ein nicht-leeres PDF liefern.
final class PDFExportFahrtenbuchTests: XCTestCase {

    func testGeneratePDFWithFahrtenbuchModusAndChangeLog() {
        let store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.meals = []
        store.changeLog = []
        RollbackGuard.resetForTesting()

        let trip = Trip(
            from: "Start", to: "Ziel", date: Date(), km: 42, purpose: "Kundentermin",
            odometerStart: 10000, odometerEnd: 10042
        )
        store.addTrip(trip) // erzeugt automatisch einen changeLog-Eintrag (Modus aktiv)

        let data = PDFExportService.generatePDF(
            store: store, trips: store.trips, meals: [], hotels: [],
            vehicleCosts: [], reiseSpesen: [], privateExpenses: [], zeitraum: "Test"
        )

        XCTAssertFalse(data.isEmpty)
        XCTAssertGreaterThan(data.count, 500, "PDF wirkt verdächtig klein / möglicherweise leer gerendert")
        XCTAssertFalse(store.changeLog.isEmpty)
    }

    func testGenerateFahrtenbuchPDFAndCSV() {
        let store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.changeLog = []
        RollbackGuard.resetForTesting()

        let trip = Trip(
            from: "Start", to: "Ziel", date: Date(), km: 42, purpose: "Kundentermin",
            kunde: "Musterfirma GmbH", odometerStart: 10000, odometerEnd: 10042
        )
        store.addTrip(trip)

        let pdf = PDFExportService.generateFahrtenbuchPDF(store: store, trips: store.trips, zeitraum: "Test")
        XCTAssertFalse(pdf.isEmpty)
        XCTAssertGreaterThan(pdf.count, 500)

        let csv = CSVExportService.generateFahrtenbuch(store: store, trips: store.trips)
        XCTAssertTrue(csv.contains("Km-Stand Start"))
        XCTAssertTrue(csv.contains("Kunde"))
        XCTAssertTrue(csv.contains("Musterfirma GmbH"))
        XCTAssertTrue(csv.contains("10000"))
        XCTAssertTrue(csv.contains("Änderungsprotokoll"))
        XCTAssertFalse(csv.contains("Erstattung"), "Der eigenständige Fahrtenbuch-Export soll keine Euro-Beträge enthalten")
    }
}
