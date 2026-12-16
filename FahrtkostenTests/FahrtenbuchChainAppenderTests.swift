import XCTest
@testable import Fahrtkosten

/// Deckt FahrtenbuchChainAppender ab: Kurzbefehl/CarPlay/Watch/GPS-light/iBeacon speichern
/// automatisch erfasste Fahrten direkt in den App-Group-Speicher, oft ohne laufende
/// DataStore-Instanz (siehe Kommentar in FahrtenbuchChainAppender.swift) – ohne diese Klasse
/// bekäme keine dieser Fahrten je einen Änderungsprotokoll-Eintrag. Läuft im Testrunner ohne
/// App-Group-Entitlement gegen denselben `.standard`-Fallback wie DataStore selbst
/// (`UserDefaults(suiteName:) ?? .standard`), deshalb dieselbe Schlüssel-Isolierung wie bei
/// den DataStore-Tests: expliziter Reset in setUp/tearDown.
final class FahrtenbuchChainAppenderTests: XCTestCase {

    // Dieselbe Auflösung wie FahrtenbuchChainAppender/DataStore selbst: im Testrunner (App
    // Group-Entitlement über den Host, der die Tests ausführt, vorhanden) ist das real die
    // App-Group-Suite, nicht .standard – deshalb hier exakt dieselbe Auflösung verwenden,
    // sonst beobachtet dieser Test eine andere Storage als die geprüfte Funktion.
    private let local = UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten") ?? .standard

    override func setUp() {
        super.setUp()
        local.removeObject(forKey: "changeLog")
        local.set(false, forKey: "fahrtenbuchModusEnabled")
        RollbackGuard.resetForTesting()
    }

    override func tearDown() {
        local.removeObject(forKey: "changeLog")
        local.removeObject(forKey: "fahrtenbuchModusEnabled")
        RollbackGuard.resetForTesting()
        super.tearDown()
    }

    private func loadLog() -> [ChangeLogEntry] {
        guard let data = local.data(forKey: "changeLog") else { return [] }
        return (try? JSONDecoder().decode([ChangeLogEntry].self, from: data)) ?? []
    }

    func testLogTripCreatedDoesNothingWhenModeDisabled() {
        let trip = Trip(from: "A", to: "B", km: 10, note: "GPS via Kurzbefehl")
        FahrtenbuchChainAppender.logTripCreated(trip)
        XCTAssertTrue(loadLog().isEmpty)
    }

    func testLogTripCreatedAppendsValidVerifiableEntryWhenModeEnabled() {
        local.set(true, forKey: "fahrtenbuchModusEnabled")
        let trip = Trip(from: "A", to: "B", km: 10, note: "GPS via Kurzbefehl")
        FahrtenbuchChainAppender.logTripCreated(trip)

        let log = loadLog()
        XCTAssertEqual(log.count, 1)
        let entry = log[0]
        XCTAssertEqual(entry.changeType, .created)
        XCTAssertEqual(entry.entityType, .trip)
        XCTAssertEqual(entry.entityID, trip.id)
        XCTAssertNil(entry.snapshotBefore)
        XCTAssertNotNil(entry.snapshotAfter)
        XCTAssertEqual(entry.previousHash, "genesis")
        XCTAssertFalse(entry.deviceSignature.isEmpty)
        XCTAssertTrue(FahrtenbuchSigner.verify(
            signatureHex: entry.deviceSignature, hashHex: entry.hash, publicKeyHex: entry.devicePublicKey
        ))
    }

    func testLogTripUpdatedAppendsEntryWithBeforeAndAfterSnapshot() {
        local.set(true, forKey: "fahrtenbuchModusEnabled")
        var before = Trip(from: "A", to: "Zielort", km: 1, note: "GPS via Kurzbefehl")
        FahrtenbuchChainAppender.logTripCreated(before)

        var after = before
        after.to = "Musterstraße 1, Musterstadt"
        before.to = "Zielort"
        FahrtenbuchChainAppender.logTripUpdated(before: before, after: after)

        let log = loadLog()
        XCTAssertEqual(log.count, 2)
        let entry = log[1]
        XCTAssertEqual(entry.changeType, .updated)
        XCTAssertEqual(entry.entityID, after.id)
        XCTAssertNotNil(entry.snapshotBefore)
        XCTAssertNotNil(entry.snapshotAfter)
        XCTAssertEqual(entry.previousHash, log[0].hash)
    }

    func testSecondCreatedEntryChainsToFirst() {
        local.set(true, forKey: "fahrtenbuchModusEnabled")
        FahrtenbuchChainAppender.logTripCreated(Trip(from: "A", to: "B", km: 1))
        FahrtenbuchChainAppender.logTripCreated(Trip(from: "C", to: "D", km: 2))

        let log = loadLog()
        XCTAssertEqual(log.count, 2)
        XCTAssertEqual(log[1].previousHash, log[0].hash)
    }
}
