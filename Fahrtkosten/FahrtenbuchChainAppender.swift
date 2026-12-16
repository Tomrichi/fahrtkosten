import Foundation

/// Hängt Änderungsprotokoll-Einträge für Fahrten an, die außerhalb einer laufenden
/// DataStore-Instanz entstehen. Kurzbefehle, CarPlay, die Watch-Verbindung und der
/// GPS-light-/iBeacon-Auto-Stopp schreiben neu angelegte Fahrten direkt in den
/// App-Group-Speicher (siehe IntentDataAccess, CarPlayDataAccess, WatchSessionManager,
/// LocationTracker.saveAutoStoppedTrip), weil diese Prozesse oft keine laufende
/// DataStore-Instanz haben (deren @StateObject nie erzeugt wurde, wenn die App nur im
/// Hintergrund für den Kurzbefehl/die Automation gestartet wurde). Ohne diese Klasse würde
/// DataStore.logChange für sie nie durchlaufen – keine automatisch erfasste Fahrt bekäme je
/// einen Protokolleintrag, obwohl genau das der beworbene Hauptanwendungsfall von
/// Fahrtenbuch Plus (GPS-Automation) ist.
///
/// Spiegelt bewusst exakt dieselbe Verkettungs-/Signatur-/Rollback-Logik wie
/// DataStore.logChange, aber zustandslos direkt gegen den App-Group-Speicher statt gegen
/// eine @Published-Property. RFC-3161-Zeitstempel werden hier NICHT live angefragt (keine
/// zuverlässige Hintergrund-Laufzeit in diesen kurzlebigen Prozessen) – DataStore.
/// retryMissingTSATimestamps() holt sie beim nächsten normalen App-Start automatisch nach,
/// unabhängig vom Ursprung des Eintrags.
///
/// MUSS innerhalb desselben AppGroupTripsLock-Abschnitts wie die zugehörige
/// Fahrt-Mutation aufgerufen werden, damit Fahrt und Protokolleintrag nicht durch einen
/// parallelen Schreibvorgang eines anderen Prozesses auseinanderlaufen.
enum FahrtenbuchChainAppender {
    private static let appGroup = "group.de.tommwagner.fahrtkosten"
    private static var local: UserDefaults { UserDefaults(suiteName: appGroup) ?? .standard }

    static func logTripCreated(_ trip: Trip) {
        append(entityID: trip.id, before: Optional<Trip>.none, after: trip)
    }

    static func logTripUpdated(before: Trip, after: Trip) {
        append(entityID: after.id, before: before, after: after)
    }

    private static func append<E: Codable>(entityID: UUID, before: E?, after: E?) {
        guard local.object(forKey: "fahrtenbuchModusEnabled") as? Bool == true else { return }

        var entries: [ChangeLogEntry] = local.data(forKey: "changeLog").flatMap {
            try? JSONDecoder().decode([ChangeLogEntry].self, from: $0)
        } ?? []

        if RollbackGuard.checkForRollback(currentChainCount: entries.count) {
            let prevHash = entries.last?.hash ?? "genesis"
            let rollbackHash = DataStore.rollbackHash(previousHash: prevHash)
            let seq = entries.count + 1
            entries.append(ChangeLogEntry(
                id: UUID(), entityType: .trip, entityID: entityID, changeType: .rollbackDetected,
                timestamp: Date(), snapshotBefore: nil, snapshotAfter: nil,
                previousHash: prevHash, hash: rollbackHash, seq: seq,
                deviceSignature: FahrtenbuchSigner.sign(rollbackHash),
                devicePublicKey: FahrtenbuchSigner.publicKeyHex()
            ))
            RollbackGuard.record(seq: seq, hash: rollbackHash)
        }

        let changeType: ChangeType = before == nil ? .created : (after == nil ? .deleted : .updated)
        let enc = JSONEncoder()
        let beforeData = before.flatMap { try? enc.encode($0) }
        let afterData  = after.flatMap  { try? enc.encode($0) }
        let timestamp = Date()
        let previousHash = entries.last?.hash ?? "genesis"

        let hash = DataStore.changeHash(
            previousHash: previousHash, entityType: .trip, entityID: entityID,
            changeType: changeType, timestamp: timestamp,
            snapshotBefore: beforeData, snapshotAfter: afterData
        )
        let seq = entries.count + 1
        entries.append(ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: entityID, changeType: changeType,
            timestamp: timestamp, snapshotBefore: beforeData, snapshotAfter: afterData,
            previousHash: previousHash, hash: hash, seq: seq,
            deviceSignature: FahrtenbuchSigner.sign(hash),
            devicePublicKey: FahrtenbuchSigner.publicKeyHex()
        ))
        RollbackGuard.record(seq: seq, hash: hash)

        guard let data = try? JSONEncoder().encode(entries) else { return }
        local.set(data, forKey: "changeLog")
        NSUbiquitousKeyValueStore.default.set(data, forKey: "changeLog")
        NSUbiquitousKeyValueStore.default.synchronize()
    }
}
