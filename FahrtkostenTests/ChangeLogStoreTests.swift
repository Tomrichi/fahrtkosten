import XCTest
@testable import Fahrtkosten

/// Umzug des Änderungsprotokolls aus den UserDefaults (4-MB-Grenze) in eine eigene Datei.
@MainActor
final class ChangeLogStoreTests: XCTestCase {
    private let local = UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten") ?? .standard

    override func setUp() async throws { ChangeLogStore.removeForTesting() }
    override func tearDown() async throws { ChangeLogStore.removeForTesting() }

    private func entry(_ n: Int, padding: Int = 0) -> ChangeLogEntry {
        ChangeLogEntry(id: UUID(), entityType: .trip, entityID: UUID(), changeType: .created,
                       timestamp: Date(timeIntervalSince1970: 1_700_000_000.123456 + Double(n)),
                       snapshotBefore: nil, snapshotAfter: Data("s\(n)".utf8), previousHash: "p\(n)", hash: "h\(n)",
                       seq: n, deviceSignature: "sig\(n)", devicePublicKey: "key",
                       tsaTokenBase64: String(repeating: "A", count: padding), tsaTokenBase64DFN: "dfn\(n)", changeReason: "Grund")
    }
    private func encoded(_ entries: [ChangeLogEntry]) throws -> Data {
        let enc = JSONEncoder(); enc.outputFormatting = .sortedKeys
        return try enc.encode(entries)
    }

    func testMigrationKeepsEveryFieldAndRemovesLegacyValue() throws {
        let old = [entry(1), entry(2), entry(3)]
        local.set(try JSONEncoder().encode(old), forKey: "changeLog")

        let loaded = try XCTUnwrap(ChangeLogStore.load())
        XCTAssertEqual(try encoded(loaded), try encoded(old))
        XCTAssertNil(local.data(forKey: "changeLog"))
        XCTAssertEqual(try encoded(try XCTUnwrap(ChangeLogStore.load())), try encoded(old))
    }

    func testLegacyValueNextToFileOnlyAddsMissingEntries() throws {
        let a = entry(1), b = entry(2), c = entry(3)
        XCTAssertTrue(ChangeLogStore.save([a, b]))
        local.set(try JSONEncoder().encode([b, c]), forKey: "changeLog")
        XCTAssertEqual(ChangeLogStore.load()?.map(\.id), [a.id, b.id, c.id])
        XCTAssertNil(local.data(forKey: "changeLog"))
    }

    func testLogBeyondFourMegabytesIsStoredCompletely() throws {
        let entries = (1...250).map { entry($0, padding: 20_000) }
        XCTAssertTrue(ChangeLogStore.save(entries))
        XCTAssertGreaterThan(try Data(contentsOf: ChangeLogStore.fileURL).count, 4_194_304)
        XCTAssertEqual(ChangeLogStore.load()?.count, 250)
    }

    func testDamagedFileIsSetAsideInsteadOfOverwritten() throws {
        let damaged = Data("kaputt".utf8)
        try damaged.write(to: ChangeLogStore.fileURL)
        func backups() throws -> [URL] {
            try FileManager.default.contentsOfDirectory(at: ChangeLogStore.directory, includingPropertiesForKeys: nil)
                .filter { $0.lastPathComponent.hasPrefix("changeLog-beschaedigt-") }
        }
        // Die parallel laufende Host-App kann dieselbe Datei ebenfalls sichern, auch aus einem früheren Lauf.
        for url in try backups() { try FileManager.default.removeItem(at: url) }
        XCTAssertEqual(ChangeLogStore.load()?.count, 0)
        let found = try backups()
        XCTAssertFalse(found.isEmpty)
        for url in found { XCTAssertEqual(try Data(contentsOf: url), damaged) }
        for url in found { try FileManager.default.removeItem(at: url) }
    }

    func testDataStoreReloadPicksUpEntriesFromBackgroundAndKeepsThem() {
        let store = DataStore()
        store.changeLog = [entry(1)]
        let background = entry(2)
        XCTAssertTrue(ChangeLogStore.save((ChangeLogStore.load() ?? []) + [background]))
        store.reloadFromWatch()
        XCTAssertEqual(store.changeLog.map(\.hash), ["h1", "h2"])
        XCTAssertEqual(ChangeLogStore.load()?.map(\.hash), ["h1", "h2"])
        XCTAssertNil(local.data(forKey: "changeLog"))
    }
}
