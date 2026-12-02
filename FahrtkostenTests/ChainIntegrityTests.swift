import XCTest
@testable import Fahrtkosten

/// Deckt die nachträgliche Prüfung der Änderungsprotokoll-Kette ab (DataStore.verifyChangeLogIntegrity)
/// sowie die Signaturverifikation (FahrtenbuchSigner.verify). Vorher wurde die Hash-Kette zwar beim
/// Anlegen gebildet, aber nie nachgerechnet – eine nachträgliche Veränderung eines Eintrags wäre von
/// nichts in der App bemerkt worden.
final class ChainIntegrityTests: XCTestCase {

    private var store: DataStore!

    override func setUp() {
        super.setUp()
        store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.trips = []
        store.changeLog = []
        RollbackGuard.resetForTesting()
    }

    private func withModified(
        _ entry: ChangeLogEntry, previousHash: String? = nil, hash: String? = nil,
        snapshotAfter: Data? = nil, deviceSignature: String? = nil, devicePublicKey: String? = nil
    ) -> ChangeLogEntry {
        ChangeLogEntry(
            id: entry.id, entityType: entry.entityType, entityID: entry.entityID, changeType: entry.changeType,
            timestamp: entry.timestamp, snapshotBefore: entry.snapshotBefore,
            snapshotAfter: snapshotAfter ?? entry.snapshotAfter,
            previousHash: previousHash ?? entry.previousHash, hash: hash ?? entry.hash, seq: entry.seq,
            deviceSignature: deviceSignature ?? entry.deviceSignature,
            devicePublicKey: devicePublicKey ?? entry.devicePublicKey,
            tsaTokenBase64: entry.tsaTokenBase64, changeReason: entry.changeReason
        )
    }

    // MARK: - FahrtenbuchSigner.verify

    func testVerifyAcceptsValidSignature() {
        let hash = "deadbeef"
        let sig = FahrtenbuchSigner.sign(hash)
        let pubKey = FahrtenbuchSigner.publicKeyHex()
        XCTAssertTrue(FahrtenbuchSigner.verify(signatureHex: sig, hashHex: hash, publicKeyHex: pubKey))
    }

    func testVerifyRejectsTamperedHash() {
        let sig = FahrtenbuchSigner.sign("original")
        let pubKey = FahrtenbuchSigner.publicKeyHex()
        XCTAssertFalse(FahrtenbuchSigner.verify(signatureHex: sig, hashHex: "tampered", publicKeyHex: pubKey))
    }

    func testVerifyRejectsWrongPublicKey() {
        let sig = FahrtenbuchSigner.sign("abc")
        let bogusKey = String(repeating: "00", count: 65)
        XCTAssertFalse(FahrtenbuchSigner.verify(signatureHex: sig, hashHex: "abc", publicKeyHex: bogusKey))
    }

    // MARK: - DataStore.verifyChangeLogIntegrity

    func testValidChainReportsIntact() {
        var trip = Trip(from: "A", to: "B", km: 10)
        store.addTrip(trip)
        trip.km = 20
        store.updateTrip(trip, reason: "Korrektur")
        store.deleteTrip(trip.id)

        let result = store.verifyChangeLogIntegrity()
        XCTAssertTrue(result.isValid)
        XCTAssertNil(result.brokenAtSeq)
        XCTAssertEqual(result.totalEntries, store.changeLog.count)
        XCTAssertEqual(result.tripEntries, store.changeLog.count)
    }

    func testTamperedSnapshotIsDetected() {
        store.addTrip(Trip(from: "A", to: "B", km: 10))

        // Simuliert eine direkt in der gespeicherten Datei veränderte Fahrt: derselbe Hash wie
        // zuvor, aber ein anderer Snapshot-Inhalt – genau das muss die Prüfung erkennen.
        store.changeLog[0] = withModified(store.changeLog[0], snapshotAfter: Data("{\"manipuliert\":true}".utf8))

        let result = store.verifyChangeLogIntegrity()
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.brokenAtSeq, 1)
    }

    func testBrokenPreviousHashLinkIsDetected() {
        store.addTrip(Trip(from: "A", to: "B", km: 10))
        store.addTrip(Trip(from: "C", to: "D", km: 20))

        store.changeLog[1] = withModified(store.changeLog[1], previousHash: "irrelevant")

        let result = store.verifyChangeLogIntegrity()
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.brokenAtSeq, 2)
    }

    func testInvalidSignatureIsDetected() {
        store.addTrip(Trip(from: "A", to: "B", km: 10))
        store.changeLog[0] = withModified(store.changeLog[0], deviceSignature: "00112233445566778899")

        let result = store.verifyChangeLogIntegrity()
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.brokenAtSeq, 1)
    }

    func testLegacyEntryWithoutPublicKeySkipsSignatureCheck() {
        store.addTrip(Trip(from: "A", to: "B", km: 10))
        // Einträge von vor Einführung des Schlüssel-Felds haben eine leere devicePublicKey –
        // die Signatur lässt sich dann gar nicht prüfen und darf die Kette nicht fälschlich brechen.
        store.changeLog[0] = withModified(store.changeLog[0], deviceSignature: "garbage", devicePublicKey: "")

        let result = store.verifyChangeLogIntegrity()
        XCTAssertTrue(result.isValid)
    }
}
