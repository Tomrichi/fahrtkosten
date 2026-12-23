import Foundation
import CryptoKit

/// Dateibasierte Ablage der eigentlichen Tachofoto-Bilddaten (JPEG). Das zugehörige
/// `OdometerPhoto`-Modell speichert nur Metadaten + SHA-256, nicht die Bilddaten selbst – so
/// bleiben UserDefaults/Backup-JSON klein (siehe OdometerPhoto in Models.swift).
enum OdometerPhotoStore {
    // App-eigener Dokumente-Ordner (in Dateien-App sichtbar unter "Auf meinem iPhone"), analog
    // zu BackupManager.backupDirectory.
    private static var directory: URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let dir = docs.appendingPathComponent("OdometerPhotos", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    @discardableResult
    static func save(_ data: Data, filename: String) -> Bool {
        guard let dir = directory else { return false }
        return (try? data.write(to: dir.appendingPathComponent(filename))) != nil
    }

    static func load(filename: String) -> Data? {
        guard let dir = directory else { return nil }
        return try? Data(contentsOf: dir.appendingPathComponent(filename))
    }

    static func delete(filename: String) {
        guard let dir = directory else { return }
        try? FileManager.default.removeItem(at: dir.appendingPathComponent(filename))
    }

    static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
    }
}
