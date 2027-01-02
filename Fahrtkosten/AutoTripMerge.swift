import Foundation
import CoreLocation

/// Führt kurz aufeinanderfolgende automatisch erfasste Fahrten (CarPlay/Kurzbefehl/iBeacon/
/// GPS-light/Watch) zu einer einzigen Fahrt zusammen, statt für jeden kurzen Zwischenstopp
/// (z. B. Brief einwerfen, kurzes Halten) eine eigene Mini-Fahrt anzulegen. Nur Fahrten mit
/// "GPS" im Notiztext gelten als automatisch erfasst – rein manuell eingetragene/diktierte
/// Fahrten (z. B. "Via Siri gestartet", "Via Apple Watch") werden nie zusammengeführt.
enum AutoTripMerge {
    /// Maximaler Abstand zwischen Ankunft der letzten und Abfahrt der neuen Fahrt, innerhalb
    /// dessen beide noch als eine zusammenhängende Fahrt gelten statt als zwei getrennte.
    static let gapThreshold: TimeInterval = 5 * 60

    /// Ergebnis von `appendOrMerge` – sagt dem Aufrufer, ob eine neue Fahrt entstanden ist
    /// (für einen ".created"-Protokolleintrag) oder eine bestehende erweitert wurde (für
    /// einen ".updated"-Eintrag mit Vorher-/Nachher-Zustand). Ohne diese Unterscheidung ließe
    /// sich eine zusammengeführte Fahrt nicht korrekt protokollieren.
    enum MergeResult {
        case appended(Trip)
        case merged(before: Trip, after: Trip)
    }

    /// Hängt `trip` an `trips` an – oder führt es, falls es kurz nach einer anderen noch nicht
    /// überprüften automatisch erfassten Fahrt beginnt, stattdessen in diese vorherige Fahrt
    /// zusammen (deren Endzeit, Strecke und Route werden entsprechend erweitert, `trip` selbst
    /// wird dann verworfen statt separat gespeichert). Eine bereits vom Nutzer bearbeitete
    /// vorherige Fahrt (Zweck schon eingetragen) wird nie als Ziel herangezogen, damit keine
    /// bereits geprüften Daten unbemerkt überschrieben werden.
    @discardableResult
    static func appendOrMerge(_ trip: Trip, into trips: inout [Trip]) -> MergeResult {
        guard trip.note.contains("GPS"), let newStart = trip.startTime,
              let idx = mostRecentMergeableIndex(in: trips, before: newStart) else {
            trips.append(trip)
            return .appended(trip)
        }
        let before = trips[idx]
        let pause = Int(newStart.timeIntervalSince(before.endTime ?? newStart))
        Task { @MainActor in
            AppLogger.shared.log("Fahrt an vorherige angehängt statt neu gespeichert (Pause \(pause / 60) min \(pause % 60) s)", level: .gps)
        }
        trips[idx].endTime = trip.endTime
        trips[idx].km += trip.km
        trips[idx].to = trip.to
        trips[idx].routeCoordinatesEncoded = mergedRoute(trips[idx].routeCoordinatesEncoded, trip.routeCoordinatesEncoded)
        return .merged(before: before, after: trips[idx])
    }

    private static func mostRecentMergeableIndex(in trips: [Trip], before newStart: Date) -> Int? {
        var bestIdx: Int?
        var bestEnd: Date?
        for i in trips.indices {
            guard trips[i].note.contains("GPS"), trips[i].purpose.isEmpty,
                  let end = trips[i].endTime else { continue }
            let gap = newStart.timeIntervalSince(end)
            guard gap >= 0, gap <= gapThreshold else { continue }
            if bestEnd == nil || end > bestEnd! { bestEnd = end; bestIdx = i }
        }
        return bestIdx
    }

    private static func mergedRoute(_ a: String?, _ b: String?) -> String? {
        switch (a, b) {
        case (nil, nil): return nil
        case (let a?, nil): return a
        case (nil, let b?): return b
        case (let a?, let b?):
            if a.isEmpty { return b }
            if b.isEmpty { return a }
            return a + ";" + b
        }
    }
}
