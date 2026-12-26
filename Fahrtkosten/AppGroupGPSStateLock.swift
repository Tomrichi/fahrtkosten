import Foundation

/// Serialisiert Lese-Ändern-Schreiben-Zyklen auf die geteilten GPS-Status-Schlüssel
/// (gpsIsRecording/gpsStartedAt/gpsKm/…) in der App Group über Prozessgrenzen hinweg. Anders
/// als bei `AppGroupTripsLock` (Fahrten-Array) schrieben diese Schlüssel bisher ungesperrt –
/// Haupt-App, Kurzbefehl-Intents, CarPlay und iBeacon-Automatik laufen aber jeweils in eigenen
/// Prozess-Instanzen und können denselben Schlüssel gleichzeitig lesen/ändern/schreiben, z. B.
/// wenn ein Kurzbefehl-Prozess gerade ein verwaistes Flag zurücksetzt, während die Haupt-App im
/// selben Moment einen neuen Stand aus dem laufenden Tracking schreibt (Analyse 2026-12-26).
/// Eigene Sperrdatei statt `AppGroupTripsLock`, damit die sehr häufigen GPS-Status-Schreibzugriffe
/// (jede Sekunde während einer Fahrt) nicht mit den selteneren Fahrten-Schreibzugriffen um
/// dieselbe Sperre konkurrieren.
enum AppGroupGPSStateLock {
    private static let appGroup = "group.de.tommwagner.fahrtkosten"

    /// Führt `body` aus, während eine prozessübergreifende Dateisperre gehalten wird. Blockiert
    /// kurz, falls ein anderer Prozess gerade denselben Block ausführt. Ohne erreichbaren
    /// App-Group-Container läuft `body` ungesperrt weiter, statt den GPS-Status gar nicht erst
    /// zu aktualisieren. Nicht reentrant – `body` darf `withLock` nicht erneut aufrufen (z. B.
    /// über einen verschachtelten synchronen Aufruf), sonst blockiert der Prozess sich selbst.
    @discardableResult
    static func withLock<T>(_ body: () -> T) -> T {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            return body()
        }
        let lockPath = containerURL.appendingPathComponent("gpsstate.lock").path
        let fd = open(lockPath, O_CREAT | O_RDWR, 0o666)
        guard fd >= 0 else { return body() }
        defer { close(fd) }
        flock(fd, LOCK_EX)
        defer { flock(fd, LOCK_UN) }
        return body()
    }
}
