import Foundation

/// Speichert das Änderungsprotokoll (Fahrtenbuchmodus) als eigene Datei in der App Group statt
/// in den geteilten UserDefaults. Grund: iOS hält UserDefaults nur bis 4 MB je Bereich dauerhaft.
/// Darüber sieht im laufenden Prozess alles normal aus, nach einem Neustart fehlen aber ALLE
/// seitdem geschriebenen Werte, auch neue Fahrten. Ein Protokolleintrag braucht durch die beiden
/// Zeitstempel rund 20 KB, ab etwa 200 Einträgen war die Grenze erreicht (Analyse 2026-12-31).
///
/// Eigene Sperrdatei: Aufrufer halten oft schon `AppGroupTripsLock`. Reihenfolge ist deshalb
/// immer erst trips.lock, dann changelog.lock, nie umgekehrt.
enum ChangeLogStore {
    private static let appGroup = "group.de.tommwagner.fahrtkosten"
    private static let legacyKey = "changeLog"

    /// Stand der letzten Version, die das Protokoll noch in den UserDefaults hielt.
    private static var defaults: UserDefaults { UserDefaults(suiteName: appGroup) ?? .standard }

    static var directory: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    }
    static var fileURL: URL { directory.appendingPathComponent("changeLog.json") }

    /// Lädt das Protokoll und zieht dabei einmalig den alten Stand aus den UserDefaults um.
    /// nil bedeutet: Es gibt eine Datei, sie ist aber gerade nicht lesbar. Dann darf der
    /// Aufrufer nichts schreiben, sonst würde die vorhandene Historie überschrieben.
    static func load() -> [ChangeLogEntry]? {
        withLock {
            let stored: [ChangeLogEntry]
            if FileManager.default.fileExists(atPath: fileURL.path) {
                guard let data = try? Data(contentsOf: fileURL) else {
                    AppLogger.shared.logError("Änderungsprotokoll nicht lesbar")
                    return nil
                }
                if let decoded = decode(data) {
                    stored = decoded
                } else {
                    guard setAside(data) else { return nil }
                    stored = []
                }
            } else {
                stored = []
            }
            return migrateLegacy(into: stored)
        }
    }

    /// Ersetzt das gespeicherte Protokoll. false, wenn das Schreiben fehlschlug – der bisherige
    /// Stand bleibt dann unverändert erhalten (atomares Schreiben).
    static func save(_ entries: [ChangeLogEntry]) -> Bool {
        withLock { write(entries) }
    }

    /// Nur für Unit-Tests.
    static func removeForTesting() {
        try? FileManager.default.removeItem(at: fileURL)
        defaults.removeObject(forKey: legacyKey)
    }

    // MARK: - Intern (nur unter Sperre aufrufen)

    private static func migrateLegacy(into stored: [ChangeLogEntry]) -> [ChangeLogEntry] {
        guard let legacyData = defaults.data(forKey: legacyKey) else { return stored }
        guard let legacy = decode(legacyData) else {
            if setAside(legacyData) { defaults.removeObject(forKey: legacyKey) }
            return stored
        }
        // Normalfall: Datei fehlt noch, alles übernehmen. Gibt es beides (z. B. zwischendurch
        // wieder eine ältere App-Version), nur die in der Datei fehlenden Einträge anhängen.
        let known = Set(stored.map(\.id))
        let merged = stored + legacy.filter { !known.contains($0.id) }
        // Erst nach erfolgreichem Zurücklesen den alten Stand entfernen.
        guard write(merged),
              let check = (try? Data(contentsOf: fileURL)).flatMap({ decode($0) }),
              check.map(\.hash) == merged.map(\.hash) else {
            AppLogger.shared.logError("Änderungsprotokoll: Umzug in eigene Datei fehlgeschlagen, alter Stand bleibt erhalten")
            return merged
        }
        defaults.removeObject(forKey: legacyKey)
        AppLogger.shared.logData("Änderungsprotokoll in eigene Datei umgezogen: \(merged.count) Einträge, \(legacyData.count / 1024) KB")
        return merged
    }

    private static func write(_ entries: [ChangeLogEntry]) -> Bool {
        do {
            let data = try JSONEncoder().encode(entries)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            // Nach dem ersten Entsperren lesbar: Automationen schreiben auch bei gesperrtem iPhone.
            try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        } catch {
            AppLogger.shared.logError("Änderungsprotokoll konnte nicht gespeichert werden: \(error.localizedDescription)")
            return false
        }
    }

    private static func decode(_ data: Data) -> [ChangeLogEntry]? {
        try? JSONDecoder().decode([ChangeLogEntry].self, from: data)
    }

    /// Legt einen nicht lesbaren Stand beiseite, statt ihn mit einem leeren zu überschreiben.
    private static func setAside(_ data: Data) -> Bool {
        let name = "changeLog-beschaedigt-\(Int(Date().timeIntervalSince1970)).json"
        AppLogger.shared.logError("Änderungsprotokoll beschädigt, gesichert als \(name)")
        do {
            try data.write(to: directory.appendingPathComponent(name), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    private static func withLock<T>(_ body: () -> T) -> T {
        let fd = open(directory.appendingPathComponent("changelog.lock").path, O_CREAT | O_RDWR, 0o666)
        guard fd >= 0 else { return body() }
        defer { close(fd) }
        flock(fd, LOCK_EX)
        defer { flock(fd, LOCK_UN) }
        return body()
    }
}
