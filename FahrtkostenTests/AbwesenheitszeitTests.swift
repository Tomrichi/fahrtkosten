import XCTest
@testable import Fahrtkosten

/// Deckt die Abwesenheitszeit-Berechnung in DataStore.totalWorkHours(for:) ab: Summe der
/// Einzelzeiten, in beiden Modi gleich (seit Build 87 bzw. seit Build 125 auch im
/// Fahrtenbuchmodus – die frühere durchgehende Spannen-Berechnung dort führte bei mehreren,
/// zeitlich nicht zusammenhängenden Fahrten am selben Tag zu stark überhöhten Gesamtstunden).
final class AbwesenheitszeitTests: XCTestCase {

    private var store: DataStore!

    override func setUp() {
        super.setUp()
        store = DataStore()
        // DataStore persistiert über UserDefaults/iCloud – frühere Testläufe (oder die App
        // selbst) können bereits Daten hinterlassen haben. Für isolierte Tests explizit leeren.
        store.fahrtenbuchModusEnabled = false
        store.trips = []
        RollbackGuard.resetForTesting()
        store.meals = []
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    /// Fahrt 8–9 Uhr, Lücke (z. B. Kundentermin) 9–11 Uhr, Fahrt 11–12 Uhr.
    private func addGapTrips(on day: (Int, Int, Int)) {
        store.addTrip(Trip(
            from: "Start", to: "Kunde", date: date(day.0, day.1, day.2, 8),
            km: 20, startTime: date(day.0, day.1, day.2, 8), endTime: date(day.0, day.1, day.2, 9)
        ))
        store.addTrip(Trip(
            from: "Kunde", to: "Start", date: date(day.0, day.1, day.2, 11),
            km: 20, startTime: date(day.0, day.1, day.2, 11), endTime: date(day.0, day.1, day.2, 12)
        ))
    }

    func testSumModeIgnoresGapBetweenTrips() {
        addGapTrips(on: (2026, 11, 10))
        // Nulldauer-Probe: dient nur der Tagesverknüpfung (meal.date), nicht als eigener
        // Arbeitszeit-Beitrag – totalWorkHours(for:) zählt seit Build 157 die eigene Spanne des
        // übergebenen Eintrags mit (siehe Rupprecht-Fix "Pauschale 0,00 € trotz 15 Stunden"),
        // die hier bewusst 0 ist, um ausschließlich das Lücken-Verhalten der Fahrten zu testen.
        let probe = MealEntry(
            date: date(2026, 11, 10, 8), startTime: date(2026, 11, 10, 8), endTime: date(2026, 11, 10, 8),
            note: "", region: .inland
        )
        // Summe: 1h + 1h = 2h, die 2h Lücke beim Kunden zählen nicht mit.
        XCTAssertEqual(store.totalWorkHours(for: probe), 2.0, accuracy: 0.001)
    }

    func testFahrtenbuchModusAlsoIgnoresGapBetweenTrips() {
        store.fahrtenbuchModusEnabled = true
        addGapTrips(on: (2026, 11, 10))
        // Nulldauer-Probe, siehe Kommentar in testSumModeIgnoresGapBetweenTrips.
        let probe = MealEntry(
            date: date(2026, 11, 10, 8), startTime: date(2026, 11, 10, 8), endTime: date(2026, 11, 10, 8),
            note: "", region: .inland
        )
        // Summe: 1h + 1h = 2h, genau wie außerhalb des Fahrtenbuchmodus – keine durchgehende
        // Spanne mehr, die die 2h Lücke beim Kunden fälschlich mitzählen würde.
        XCTAssertEqual(store.totalWorkHours(for: probe), 2.0, accuracy: 0.001)
    }

    /// Regression für Rupprecht-Bugreport (2026-12-17): Eine brandneue, noch nicht gespeicherte
    /// Verpflegung ohne Fahrten und ohne weitere Einträge desselben Tages zeigte "Stufe: bis 8 h"
    /// und 0,00 € Pauschale, obwohl 15,1 Stunden Arbeitszeit eingetragen waren – weil die eigene
    /// Spanne des (noch nicht in store.meals enthaltenen) Eintrags komplett unterging.
    func testStandaloneNewEntryWithoutTripsCountsItsOwnHours() {
        let probe = MealEntry(
            date: date(2026, 12, 15, 17, 30), startTime: date(2026, 12, 15, 17, 30),
            endTime: date(2026, 12, 16, 8, 36), note: "", region: .inland
        )
        XCTAssertEqual(store.totalWorkHours(for: probe), 15.1, accuracy: 0.01)
    }

    /// Zweiter Eintrag desselben Tages (z. B. zwei getrennte Verpflegungen) muss zur Summe des
    /// bereits gespeicherten ersten Eintrags hinzukommen, nicht ihn verdrängen.
    func testSecondEntrySameDayAddsToExistingOnesHours() {
        let first = MealEntry(
            date: date(2026, 11, 10, 7), startTime: date(2026, 11, 10, 7), endTime: date(2026, 11, 10, 10),
            note: "", region: .inland
        )
        store.addMeal(first)
        let second = MealEntry(
            date: date(2026, 11, 10, 11), startTime: date(2026, 11, 10, 11), endTime: date(2026, 11, 10, 12, 30),
            note: "", region: .inland
        )
        // 3h (erster, bereits gespeicherter Eintrag) + 1,5h (zweiter, gerade in Bearbeitung/neu) = 4,5h.
        XCTAssertEqual(store.totalWorkHours(for: second), 4.5, accuracy: 0.001)
    }

    func testExcludeTripsShortCircuitsRegardlessOfMode() {
        store.fahrtenbuchModusEnabled = true
        addGapTrips(on: (2026, 11, 10))
        let probe = MealEntry(
            date: date(2026, 11, 10, 8), startTime: date(2026, 11, 10, 8), endTime: date(2026, 11, 10, 9, 30),
            note: "", region: .inland, excludeTrips: true
        )
        // excludeTrips: nur die eigene Arbeitszeit (1,5h), Fahrten werden ignoriert.
        XCTAssertEqual(store.totalWorkHours(for: probe), 1.5, accuracy: 0.001)
    }

    // MARK: - Tagessprung (Arbeitszeit über Mitternacht)

    func testRolledOverIfNeededAddsDayWhenEndBeforeStart() {
        // 06:00 Uhr Beginn, 01:00 Uhr "Ende" (eigentlich am Folgetag) – ohne Korrektur läge
        // das Ende vor dem Beginn.
        let start = date(2026, 11, 10, 6)
        let sameDayEnd = date(2026, 11, 10, 1)
        let corrected = rolledOverIfNeeded(sameDayEnd, after: start)
        XCTAssertGreaterThan(corrected, start)
        XCTAssertEqual(corrected.timeIntervalSince(start) / 3600, 19.0, accuracy: 0.001)
    }

    func testRolledOverIfNeededLeavesSameDayEndUnchanged() {
        let start = date(2026, 11, 10, 8)
        let end = date(2026, 11, 10, 17)
        XCTAssertEqual(rolledOverIfNeeded(end, after: start), end)
    }

    // MARK: - Gesetzliche Pauschale ab 24 Std. ohne Hoteleintrag (Bug-Fix)
    // Ohne passenden Hoteleintrag bleibt resolvedDayType bei .automatisch/.eintaegig – vor dem
    // Fix blieb die Pauschale dort unabhängig von der Stundenzahl beim einfachen Tagessatz
    // hängen, selbst bei einer über "Gesamtzeit manuell eingeben" erfassten, mehrtägigen
    // Abwesenheit (z. B. 25,5 Std.).

    func testLegalAllowanceAtOver24HoursAddsFullDayPlusRemainder() {
        let meal = MealEntry(date: date(2026, 12, 10, 0), startTime: date(2026, 12, 10, 0),
                              endTime: date(2026, 12, 11, 1, 30), note: "", region: .inland, excludeTrips: true)
        // 25,5 Std.: 1 voller Tag (28 €) + angebrochener Rest (14 €) = 42 €, nicht nur 14 €.
        let result = meal.legalAllowance(resolvedDayType: .automatisch, dayRate: 14, fullDayRate: 28, totalHours: 25.5)
        XCTAssertEqual(result, 42.0, accuracy: 0.001)
    }

    func testLegalAllowanceAtExactly24HoursIsExactlyOneFullDay() {
        let meal = MealEntry(date: date(2026, 12, 10, 0), startTime: date(2026, 12, 10, 0),
                              endTime: date(2026, 12, 11, 0), note: "", region: .inland, excludeTrips: true)
        let result = meal.legalAllowance(resolvedDayType: .automatisch, dayRate: 14, fullDayRate: 28, totalHours: 24.0)
        XCTAssertEqual(result, 28.0, accuracy: 0.001)
    }

    func testLegalAllowanceUnder24HoursUnchanged() {
        let meal = MealEntry(date: date(2026, 12, 10, 0), startTime: date(2026, 12, 10, 0),
                              endTime: date(2026, 12, 10, 9), note: "", region: .inland, excludeTrips: true)
        let result = meal.legalAllowance(resolvedDayType: .automatisch, dayRate: 14, fullDayRate: 28, totalHours: 9.0)
        XCTAssertEqual(result, 14.0, accuracy: 0.001)
    }

    // MARK: - editedAt (Nachvollziehbarkeit nachträglicher Bearbeitung)

    func testMealEntryEditedAtRoundTripsThroughCodable() throws {
        var meal = MealEntry(date: date(2026, 12, 10, 0), startTime: date(2026, 12, 10, 0),
                              endTime: date(2026, 12, 10, 9), note: "", region: .inland)
        meal.editedAt = date(2026, 12, 11, 8)
        let data = try JSONEncoder().encode(meal)
        let decoded = try JSONDecoder().decode(MealEntry.self, from: data)
        XCTAssertEqual(decoded.editedAt, meal.editedAt)
    }

    func testMealEntryDecodesOldDataWithoutEditedAtKey() throws {
        let meal = MealEntry(date: date(2026, 12, 10, 0), startTime: date(2026, 12, 10, 0),
                              endTime: date(2026, 12, 10, 9), note: "", region: .inland)
        let data = try JSONEncoder().encode(meal)
        var obj = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        obj.removeValue(forKey: "editedAt")
        let strippedData = try JSONSerialization.data(withJSONObject: obj)
        let decoded = try JSONDecoder().decode(MealEntry.self, from: strippedData)
        XCTAssertNil(decoded.editedAt)
    }
}
