import XCTest
import UIKit
@testable import Fahrtkosten

/// Deckt ab, dass Tachofotos (Fahrtenbuchmodus, Zusatznachweis für Betriebsprüfungen) im
/// ZIP-Backup mitgesichert und wiederhergestellt werden, ihre Prüfsumme in die Hashkette
/// einfließt, und dass die Kompression vor dem Speichern die Bildgröße spürbar begrenzt.
final class OdometerPhotoTests: XCTestCase {

    private func makeTestImageData() -> Data {
        let size = CGSize(width: 40, height: 40)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            UIColor.blue.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
        return image.jpegData(compressionQuality: 0.8)!
    }

    @MainActor
    func testBackupAndRestoreIncludesOdometerPhotoAndImageFile() {
        let store = DataStore()
        store.odometerPhotos = []
        let imageData = makeTestImageData()

        XCTAssertTrue(store.addOdometerPhoto(date: Date(), km: 12345, note: "Werkstatt", imageData: imageData))
        XCTAssertEqual(store.odometerPhotos.count, 1)
        let sha = store.odometerPhotos[0].sha256
        XCTAssertEqual(sha, OdometerPhotoStore.sha256Hex(imageData))

        let manager = BackupManager()
        guard let (data, isZip) = manager.createBackupData(from: store) else {
            XCTFail("Backup konnte nicht erstellt werden")
            return
        }
        XCTAssertTrue(isZip, "Mit vorhandenen Tachofotos muss ein ZIP-Backup entstehen")

        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".zip")
        try? data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let restoredStore = DataStore()
        restoredStore.odometerPhotos = []

        XCTAssertTrue(manager.restore(from: url, into: restoredStore))
        XCTAssertEqual(restoredStore.odometerPhotos.count, 1)
        XCTAssertEqual(restoredStore.odometerPhotos.first?.km, 12345)
        XCTAssertEqual(restoredStore.odometerPhotos.first?.note, "Werkstatt")
        XCTAssertEqual(restoredStore.odometerPhotoImage(for: restoredStore.odometerPhotos[0]), imageData,
                       "Die Bilddatei muss nach dem Restore wieder lesbar sein")
    }

    @MainActor
    func testWithoutOdometerPhotosBackupStaysPlainJSON() {
        let store = DataStore()
        store.odometerPhotos = []
        let manager = BackupManager()
        guard let (_, isZip) = manager.createBackupData(from: store) else {
            XCTFail("Backup konnte nicht erstellt werden")
            return
        }
        XCTAssertFalse(isZip, "Ohne Tachofotos darf sich das Backup-Format für alle anderen Nutzer nicht ändern")
    }

    @MainActor
    func testAddingOdometerPhotoAddsChangeLogEntryWithChecksum() {
        let store = DataStore()
        store.fahrtenbuchModusEnabled = true
        store.odometerPhotos = []
        store.changeLog = []
        RollbackGuard.resetForTesting()

        let imageData = makeTestImageData()
        XCTAssertTrue(store.addOdometerPhoto(date: Date(), km: 500, note: "", imageData: imageData))

        XCTAssertEqual(store.changeLog.count, 1)
        let entry = store.changeLog[0]
        XCTAssertEqual(entry.entityType, .odometerPhoto)
        XCTAssertEqual(entry.changeType, .created)
        // Die Prüfsumme steckt im Snapshot und fließt damit in den Hash des Eintrags ein – eine
        // nachträgliche Veränderung des Fotos würde die Kette ab hier nachweisbar brechen.
        XCTAssertNotNil(entry.snapshotAfter)
        let decoded = try? JSONDecoder().decode(OdometerPhoto.self, from: entry.snapshotAfter!)
        XCTAssertEqual(decoded?.sha256, OdometerPhotoStore.sha256Hex(imageData))
    }

    @MainActor
    func testOlderBackupWithoutOdometerPhotosKeepsExisting() {
        let store = DataStore()
        store.odometerPhotos = [OdometerPhoto(date: Date(), km: 1, sha256: "x")]

        // Backup im alten Format (Version 6) ohne "odometerPhotos"-Feld.
        let oldFormatJSON = """
        {
            "version": 6, "exportedAt": "2026-01-01T00:00:00Z",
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
        XCTAssertEqual(store.odometerPhotos.count, 1, "Ohne odometerPhotos-Feld im Backup soll der bestehende Stand erhalten bleiben")
    }

    /// Build 178 hatte das Foto noch als Base64 direkt im Feld `imageBase64` ohne `sha256` –
    /// ein solches Backup darf beim Restore nicht an einem fehlenden `sha256`-Feld scheitern.
    func testLegacyBase64FieldIsMigratedOnDecode() throws {
        let imageData = "legacy-test-image".data(using: .utf8)!
        let id = UUID()
        let json = """
        {"id":"\(id.uuidString)","date":"2026-01-01T00:00:00Z","km":100,"imageBase64":"\(imageData.base64EncodedString())"}
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = BackupDateCoding.decoding
        let photo = try decoder.decode(OdometerPhoto.self, from: json.data(using: .utf8)!)
        XCTAssertEqual(photo.sha256, OdometerPhotoStore.sha256Hex(imageData))
        XCTAssertEqual(OdometerPhotoStore.load(filename: photo.filename), imageData)
        OdometerPhotoStore.delete(filename: photo.filename)
    }

    func testCompressionKeepsImageReasonablySmall() {
        let size = CGSize(width: 3000, height: 2000)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
        guard let data = OdometerPhotoCaptureView.compress(image) else {
            XCTFail("Kompression fehlgeschlagen")
            return
        }
        XCTAssertLessThan(data.count, 1_500_000, "Komprimiertes Tachofoto sollte deutlich unter 1,5 MB liegen")
        guard let decoded = UIImage(data: data) else {
            XCTFail("Komprimiertes Bild nicht dekodierbar")
            return
        }
        XCTAssertLessThanOrEqual(decoded.size.width, 1600)
    }
}
