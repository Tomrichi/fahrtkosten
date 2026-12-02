import XCTest
@testable import Fahrtkosten

/// Deckt ab, dass das Backup (Settings → Backup) das Änderungsprotokoll des Fahrtenbuchmodus
/// mit sichert und wiederherstellt – vorher ging beim Restore die komplette
/// Nachvollziehbarkeits-Historie verloren, obwohl die Fahrten selbst erhalten blieben.
final class BackupManagerTests: XCTestCase {

    @MainActor
    func testBackupAndRestoreIncludesChangeLog() {
        let store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.changeLog = []
        RollbackGuard.resetForTesting()

        let trip = Trip(from: "A", to: "B", date: Date(), km: 10, purpose: "Termin")
        store.addTrip(trip)
        XCTAssertFalse(store.changeLog.isEmpty)

        let manager = BackupManager()
        guard let data = manager.createBackupData(from: store) else {
            XCTFail("Backup konnte nicht erstellt werden")
            return
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        try? data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let restoredStore = DataStore()
        restoredStore.fahrtenbuchModusEnabled = true
        restoredStore.trips = []
        restoredStore.changeLog = []

        XCTAssertTrue(manager.restore(from: url, into: restoredStore))
        XCTAssertEqual(restoredStore.changeLog.count, store.changeLog.count)
        XCTAssertEqual(restoredStore.changeLog.first?.hash, store.changeLog.first?.hash)
    }

    @MainActor
    func testOlderBackupWithoutChangeLogKeepsExistingHistory() {
        let store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.changeLog = [ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: UUID(), changeType: .created,
            timestamp: Date(), snapshotBefore: nil, snapshotAfter: nil,
            previousHash: "genesis", hash: "abc"
        )]

        // Backup im alten Format (Version 5) ohne "changeLog"-Feld.
        let oldFormatJSON = """
        {
            "version": 5, "exportedAt": "2026-01-01T00:00:00Z",
            "trips": [], "meals": [], "hotels": [], "vehicleCosts": [],
            "reiseSpesen": [], "privateExpenses": [],
            "kmRate": 0.3, "defaultFuelConsumption": 7,
            "inlandMeal1to3": 0, "inlandMeal3to6": 0, "inlandMeal6plus": 0,
            "swissMeal1to3": 0, "swissMeal3to6": 0, "swissMeal6plus": 0,
            "abroadMeal1to3": 0, "abroadMeal3to6": 0, "abroadMeal6plus": 0,
            "hotelFlat": 0, "breakfastFlat": 0
        }
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        try? oldFormatJSON.data(using: .utf8)?.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let manager = BackupManager()
        XCTAssertTrue(manager.restore(from: url, into: store))
        XCTAssertEqual(store.changeLog.count, 1, "Ohne changeLog-Feld im Backup soll die bestehende Historie erhalten bleiben")
    }
}
