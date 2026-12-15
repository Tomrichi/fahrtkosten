import Foundation
import Combine

// MARK: - Log-Level
enum LogLevel: String {
    case info  = "INFO "
    case warn  = "WARN "
    case error = "ERROR"
    case gps   = "GPS  "
    case store = "DATA "
    case pro   = "PRO  "
    case scan  = "SCAN "
    case fuel  = "FUEL "
    case action = "TAP  "
    case input  = "INPUT"
    case nav    = "NAV  "
}

// MARK: - Log-Eintrag
struct LogEntry: Identifiable {
    let id    = UUID()
    let time  : Date
    let level : LogLevel
    let msg   : String

    private static let fmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    var formatted: String {
        "[\(Self.fmt.string(from: time))][\(level.rawValue)] \(msg)"
    }
}

// MARK: - Prozessübergreifende Dateisperre
// Kurzbefehle, CarPlay und iBeacon-Automationen können die App in einem eigenen,
// kurzlebigen Hintergrund-Prozess starten, den iOS nach Erledigung oft sofort wieder
// beendet. Mehrere solcher Prozesse (plus die normale App) könnten gleichzeitig in die
// geteilte Protokolldatei schreiben – ohne Sperre könnte ein Prozess den gerade erst
// geschriebenen Stand eines anderen verlieren. Gleiches Muster wie AppGroupTripsLock,
// aber mit eigener Sperrdatei, damit häufige Log-Schreibzugriffe nicht mit den
// selteneren Fahrten-Schreibzugriffen um dieselbe Sperre konkurrieren.
nonisolated private enum AppLogFileLock {
    private static let appGroup = "group.de.tommwagner.fahrtkosten"

    @discardableResult
    static func withLock<T>(_ body: () -> T) -> T {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            return body()
        }
        let lockPath = containerURL.appendingPathComponent("applog.lock").path
        let fd = open(lockPath, O_CREAT | O_RDWR, 0o666)
        guard fd >= 0 else { return body() }
        defer { close(fd) }
        flock(fd, LOCK_EX)
        defer { flock(fd, LOCK_UN) }
        return body()
    }
}

// MARK: - AppLogger
/// Protokoll, prozessübergreifend in einer Datei der geteilten App Group gespeichert
/// (siehe AppLogFileLock), damit auch Einträge aus kurzlebigen Hintergrund-Prozessen
/// (Kurzbefehl, CarPlay, iBeacon) beim nächsten normalen App-Start noch sichtbar und per
/// Protokoll-Export/Mail mitsendbar sind – vorher rein In-Memory, dadurch beim nächsten
/// App-Start (bzw. sobald iOS einen Hintergrund-Prozess wieder beendet hat) verloren.
/// Die Datei wird automatisch auf ca. die letzten \(maxEntries) Einträge gekürzt.
/// Zusätzlich ein kleiner In-Memory-Cache je Prozess, der bei fehlendem App-Group-Zugriff
/// (z. B. Simulator ohne Entitlement) als Fallback dient und SwiftUI live benachrichtigt.
final class AppLogger: ObservableObject {
    static let shared = AppLogger()

    // Von den nonisolated static Hilfsfunktionen weiter unten (appendToSharedLog etc.)
    // gelesen, die absichtlich auf einer Hintergrund-Queue laufen – daher nonisolated,
    // sonst erzwingt die Projekt-weite MainActor-Standardisolation einen Actor-Hop.
    nonisolated private static let maxEntries = 2000
    nonisolated private static let appGroup = "group.de.tommwagner.fahrtkosten"
    nonisolated private static let logFileName = "fahrtkosten_log.txt"
    nonisolated private static let maxLogFileBytes = 2 * 1024 * 1024
    private static let ioQueue = DispatchQueue(label: "AppLogger.io", qos: .utility)

    private var entries: [LogEntry] = []

    // Reaktiv für SwiftUI (signalisiert neue Einträge aus diesem Prozess, Anzeige liest
    // danach den aktuellen, prozessübergreifenden Stand über logContents neu ein)
    @Published private(set) var entryCount: Int = 0

    private init() {
        // Crash-Handler: letzte Chance, Fehler zu protokollieren
        NSSetUncaughtExceptionHandler { ex in
            let syms = ex.callStackSymbols.prefix(6).joined(separator: " | ")
            AppLogger.shared.log("CRASH \(ex.name.rawValue): \(ex.reason ?? "?") | \(syms)", level: .error)
        }
        log("App gestartet", level: .info)
    }

    // MARK: - Schreiben

    func log(_ msg: String, level: LogLevel = .info) {
        let entry = LogEntry(time: Date(), level: level, msg: msg)
        entries.append(entry)
        if entries.count > Self.maxEntries {
            entries.removeFirst(Self.maxEntries / 2)
            entries.insert(LogEntry(time: Date(), level: .info,
                msg: "--- Log gekürzt (älteste \(Self.maxEntries / 2) Einträge entfernt) ---"), at: 0)
        }
        DispatchQueue.main.async { self.entryCount = self.entries.count }

        // Auf eigene Hintergrund-Queue ausgelagert, damit der Datei-/Sperrzugriff
        // (der bei jedem Tap/jeder Navigation anfallen kann) nicht den Hauptthread blockiert.
        let line = entry.formatted
        Self.ioQueue.async { Self.appendToSharedLog(line) }
    }

    func logWarn(_ msg: String)  { log(msg, level: .warn)  }
    func logError(_ msg: String) { log(msg, level: .error) }
    func logGPS(_ msg: String)   { log(msg, level: .gps)   }
    func logData(_ msg: String)  { log(msg, level: .store) }
    func logPro(_ msg: String)   { log(msg, level: .pro)   }
    func logScan(_ msg: String)  { log(msg, level: .scan)  }
    func logFuel(_ msg: String)  { log(msg, level: .fuel)  }
    func logTap(_ element: String)                { log("Tap: \(element)", level: .action) }
    func logInput(_ field: String, value: String) { log("Eingabe '\(field)': \(value)", level: .input) }
    func logNav(_ destination: String)            { log("→ \(destination)", level: .nav) }

    // MARK: - Geteilte Datei (prozessübergreifend)

    nonisolated private static func appendToSharedLog(_ line: String) {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else { return }
        let fileURL = containerURL.appendingPathComponent(logFileName)
        AppLogFileLock.withLock {
            if !FileManager.default.fileExists(atPath: fileURL.path) {
                FileManager.default.createFile(atPath: fileURL.path, contents: nil)
            }
            guard let handle = try? FileHandle(forWritingTo: fileURL) else { return }
            defer { try? handle.close() }
            handle.seekToEndOfFile()
            if let data = (line + "\n").data(using: .utf8) {
                handle.write(data)
            }
            let size = (try? FileManager.default.attributesOfItem(atPath: fileURL.path))?[.size] as? Int
            if let size, size > maxLogFileBytes {
                trimLogFile(at: fileURL)
            }
        }
    }

    nonisolated private static func trimLogFile(at fileURL: URL) {
        guard let data = try? Data(contentsOf: fileURL),
              let text = String(data: data, encoding: .utf8) else { return }
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        let trimmed = lines.suffix(maxEntries).joined(separator: "\n") + "\n"
        try? trimmed.data(using: .utf8)?.write(to: fileURL, options: .atomic)
    }

    nonisolated private static func readSharedLogText() -> String? {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else { return nil }
        let fileURL = containerURL.appendingPathComponent(logFileName)
        return AppLogFileLock.withLock {
            guard let data = try? Data(contentsOf: fileURL) else { return nil }
            return String(data: data, encoding: .utf8)
        }
    }

    nonisolated private static func clearSharedLog() {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else { return }
        AppLogFileLock.withLock {
            try? FileManager.default.removeItem(at: containerURL.appendingPathComponent(logFileName))
        }
    }

    // MARK: - Lesen

    /// Vollständiger Log-Text für Export / Anzeige – prozessübergreifend aus der geteilten
    /// App-Group-Datei (enthält auch Einträge aus bereits beendeten Hintergrund-Prozessen),
    /// mit In-Memory-Fallback, falls die App Group nicht erreichbar ist.
    var logContents: String {
        let sharedBody = Self.readSharedLogText()?.trimmingCharacters(in: .newlines)
        let body: String
        if let sharedBody, !sharedBody.isEmpty {
            body = sharedBody
        } else if !entries.isEmpty {
            body = entries.map(\.formatted).joined(separator: "\n")
        } else {
            return "Keine Protokolleinträge vorhanden."
        }
        let header = """
        Fahrtkosten App – Protokoll
        Erstellt: \(ISO8601DateFormatter().string(from: Date()))
        Einträge: \(body.components(separatedBy: "\n").count)
        ──────────────────────────────────────

        """
        return header + body
    }

    /// Für Export als Data
    var logData: Data? { logContents.data(using: .utf8) }

    var hasEntries: Bool {
        if let shared = Self.readSharedLogText(), !shared.trimmingCharacters(in: .newlines).isEmpty { return true }
        return !entries.isEmpty
    }

    /// Gesamtanzahl der Einträge über alle Prozesse hinweg (für Anzeige in der UI) –
    /// anders als `entryCount`, das nur die Einträge dieses einen Prozesses zählt und
    /// primär als SwiftUI-Änderungssignal dient.
    var totalEntries: Int {
        if let shared = Self.readSharedLogText()?.trimmingCharacters(in: .newlines), !shared.isEmpty {
            return shared.components(separatedBy: "\n").count
        }
        return entries.count
    }

    var sizeText: String {
        let bytes = logContents.utf8.count
        return bytes < 1024 ? "\(bytes) B" : String(format: "%.1f KB", Double(bytes) / 1024)
    }

    // MARK: - Löschen (manuell durch Nutzer)
    func clearLog() {
        entries.removeAll()
        Self.ioQueue.async { Self.clearSharedLog() }
        log("Protokoll manuell geleert", level: .info)
        DispatchQueue.main.async { self.entryCount = self.entries.count }
    }

    // MARK: - Rückwärtskompatibilität (FeedbackView nutzt diese)
    var logFileExists: Bool  { hasEntries }
    var logFileSizeText: String { sizeText }
    var logFileContents: String { logContents }
}
