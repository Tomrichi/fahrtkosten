import XCTest
@testable import Fahrtkosten

/// Deckt den minimalen, selbst geschriebenen ZIP-Writer/-Reader ab (BackupManager bündelt
/// damit Backup-JSON + Tachofotos in einer Datei, siehe ZipArchive.swift).
final class ZipArchiveTests: XCTestCase {

    func testRoundtripPreservesMultipleEntriesExactly() {
        let entries = [
            ZipArchive.Entry(name: "backup.json", data: "{\"a\":1}".data(using: .utf8)!),
            ZipArchive.Entry(name: "OdometerPhotos/one.jpg", data: Data([0xFF, 0xD8, 0x01, 0x02, 0x03])),
            ZipArchive.Entry(name: "OdometerPhotos/two.jpg", data: Data(repeating: 0xAB, count: 5000))
        ]
        let zipped = ZipArchive.create(entries: entries)
        XCTAssertTrue(zipped.starts(with: [0x50, 0x4B, 0x03, 0x04]), "Muss mit der ZIP-Magic beginnen")

        guard let read = ZipArchive.read(zipped) else {
            XCTFail("ZIP konnte nicht gelesen werden")
            return
        }
        XCTAssertEqual(read.count, 3)
        for entry in entries {
            XCTAssertEqual(read[entry.name], entry.data)
        }
    }

    func testEmptyArchiveStillParses() {
        let zipped = ZipArchive.create(entries: [])
        XCTAssertEqual(ZipArchive.read(zipped)?.count, 0)
    }
}
