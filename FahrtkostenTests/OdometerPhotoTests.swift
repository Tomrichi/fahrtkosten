import XCTest
import UIKit
@testable import Fahrtkosten

/// Deckt ab, dass Tachofotos (Fahrtenbuchmodus, Zusatznachweis für Betriebsprüfungen) im
/// Backup mitgesichert und wiederhergestellt werden, und dass die Kompression vor dem
/// Speichern die Bildgröße spürbar begrenzt.
final class OdometerPhotoTests: XCTestCase {

    @MainActor
    func testBackupAndRestoreIncludesOdometerPhotos() {
        let store = DataStore()
        store.odometerPhotos = []

        let photo = OdometerPhoto(date: Date(), km: 12345, imageBase64: "dGVzdA==", note: "Werkstatt")
        store.addOdometerPhoto(photo)
        XCTAssertEqual(store.odometerPhotos.count, 1)

        let manager = BackupManager()
        guard let data = manager.createBackupData(from: store) else {
            XCTFail("Backup konnte nicht erstellt werden")
            return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        try? data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let restoredStore = DataStore()
        restoredStore.odometerPhotos = []

        XCTAssertTrue(manager.restore(from: url, into: restoredStore))
        XCTAssertEqual(restoredStore.odometerPhotos.count, 1)
        XCTAssertEqual(restoredStore.odometerPhotos.first?.km, 12345)
        XCTAssertEqual(restoredStore.odometerPhotos.first?.note, "Werkstatt")
    }

    @MainActor
    func testOlderBackupWithoutOdometerPhotosKeepsExisting() {
        let store = DataStore()
        store.odometerPhotos = [OdometerPhoto(date: Date(), km: 1, imageBase64: "x")]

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

    func testCompressionKeepsImageReasonablySmall() {
        let size = CGSize(width: 3000, height: 2000)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
        guard let base64 = OdometerPhotoCaptureView.compress(image) else {
            XCTFail("Kompression fehlgeschlagen")
            return
        }
        guard let data = Data(base64Encoded: base64) else {
            XCTFail("Base64 nicht dekodierbar")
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
