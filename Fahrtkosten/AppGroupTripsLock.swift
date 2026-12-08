import Foundation

/// Serialisiert Lese-Ändern-Schreiben-Zyklen auf den geteilten "trips"-Datensatz in der
/// App Group über Prozessgrenzen hinweg. Haupt-App, Kurzbefehle-Intents, CarPlay und die
/// Apple-Watch-Verbindung laufen jeweils in eigenen Prozess-Instanzen, greifen aber alle auf
/// dieselbe App-Group-Datei zu. Ohne Sperre kann ein Prozess den Stand eines anderen gerade
/// erst gespeicherten Schreibvorgangs überschreiben, z. B. wenn eine Automation kurz nach
/// einem Stornieren in der App noch eine neue Fahrt anhängt und dabei einen veralteten,
/// gerade erst überholten Stand zurückschreibt.
enum AppGroupTripsLock {
    private static let appGroup = "group.de.tommwagner.fahrtkosten"

    /// Führt `body` aus, während eine prozessübergreifende Dateisperre gehalten wird.
    /// Blockiert kurz, falls ein anderer Prozess (App, Kurzbefehl, CarPlay, Watch-Verbindung)
    /// gerade denselben Block ausführt. Ohne erreichbaren App-Group-Container läuft `body`
    /// ungesperrt weiter, statt die Fahrt gar nicht erst zu speichern.
    @discardableResult
    static func withLock<T>(_ body: () -> T) -> T {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            return body()
        }
        let lockPath = containerURL.appendingPathComponent("trips.lock").path
        let fd = open(lockPath, O_CREAT | O_RDWR, 0o666)
        guard fd >= 0 else { return body() }
        defer { close(fd) }
        flock(fd, LOCK_EX)
        defer { flock(fd, LOCK_UN) }
        return body()
    }
}
