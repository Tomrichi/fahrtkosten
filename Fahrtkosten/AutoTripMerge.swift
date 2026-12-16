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

    /// Deutlich größeres Zeitfenster, das nur gilt, wenn zusätzlich die Endposition der
    /// vorherigen und die Startposition der neuen Fahrt praktisch identisch sind (siehe
    /// `locationMergeDistance`) – deckt einen langen Stau-/Stillstand ab, bei dem eine
    /// Automation (CarPlay/Kurzbefehl/iBeacon) zwischenzeitlich fälschlich stoppt und neu
    /// startet, ohne dass sich das Fahrzeug tatsächlich bewegt hat. Kundenfeedback Tom,
    /// 2026-12-11: Fahrt im Stau wurde als eigene 0-km-Mini-Fahrt mit Platzhalter-Adressen
    /// gespeichert, weil der Stau länger als `gapThreshold` dauerte.
    static let stationaryGapThreshold: TimeInterval = 60 * 60
    /// Ab welchem Abstand zwei Positionen noch als "derselbe Ort" gelten, für die erweiterte
    /// Stillstands-Zusammenführung oben.
    static let locationMergeDistance: CLLocationDistance = 150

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
              let idx = mostRecentMergeableIndex(in: trips, before: newStart, newRoute: trip.routeCoordinatesEncoded) else {
            trips.append(trip)
            return .appended(trip)
        }
        let before = trips[idx]
        trips[idx].endTime = trip.endTime
        trips[idx].km += trip.km
        trips[idx].to = trip.to
        trips[idx].routeCoordinatesEncoded = mergedRoute(trips[idx].routeCoordinatesEncoded, trip.routeCoordinatesEncoded)
        return .merged(before: before, after: trips[idx])
    }

    private static func mostRecentMergeableIndex(in trips: [Trip], before newStart: Date, newRoute: String?) -> Int? {
        var bestIdx: Int?
        var bestEnd: Date?
        for i in trips.indices {
            guard trips[i].note.contains("GPS"), trips[i].purpose.isEmpty,
                  let end = trips[i].endTime else { continue }
            let gap = newStart.timeIntervalSince(end)
            guard gap >= 0 else { continue }
            let withinNormalGap = gap <= gapThreshold
            let withinStationaryGap = gap <= stationaryGapThreshold
                && samePlace(lastCoordinate(of: trips[i].routeCoordinatesEncoded), firstCoordinate(of: newRoute))
            guard withinNormalGap || withinStationaryGap else { continue }
            if bestEnd == nil || end > bestEnd! { bestEnd = end; bestIdx = i }
        }
        return bestIdx
    }

    private static func samePlace(_ a: CLLocationCoordinate2D?, _ b: CLLocationCoordinate2D?) -> Bool {
        guard let a, let b else { return false }
        return CLLocation(latitude: a.latitude, longitude: a.longitude)
            .distance(from: CLLocation(latitude: b.latitude, longitude: b.longitude)) <= locationMergeDistance
    }

    private static func firstCoordinate(of encoded: String?) -> CLLocationCoordinate2D? {
        encoded?.split(separator: ";").first.flatMap { parseCoordinate(String($0)) }
    }

    private static func lastCoordinate(of encoded: String?) -> CLLocationCoordinate2D? {
        encoded?.split(separator: ";").last.flatMap { parseCoordinate(String($0)) }
    }

    private static func parseCoordinate(_ point: String) -> CLLocationCoordinate2D? {
        let parts = point.split(separator: ",")
        guard parts.count == 2, let lat = Double(parts[0]), let lon = Double(parts[1]) else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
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
