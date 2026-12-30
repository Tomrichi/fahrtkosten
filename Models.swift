import Foundation

// MARK: - Constants
struct Constants {
    static let kmRate: Double = 0.38
    static let inlandMeal1to3:  Double = 0.0
    static let inlandMeal3to6:  Double = 0.0
    static let inlandMeal6plus: Double = 0.0
    // Schweiz-Verpflegungssätze sind in CHF, siehe eurChfRate für Umrechnung in €
    static let swissMeal1to3:   Double = 0.0
    static let swissMeal3to6:   Double = 65.0
    static let swissMeal6plus:  Double = 65.0
    static let abroadMeal1to3:  Double = 0.0
    static let abroadMeal3to6:  Double = 0.0
    static let abroadMeal6plus: Double = 0.0
    static let hotelFlat:       Double = 20.0
    static let breakfastFlat:   Double = 0.0
    static let defaultFuelConsumption: Double = 7.5
    // Monteurszulage: pauschale Zulage zusätzlich zur Verpflegungspauschale
    static let monteurszulageInland:  Double = 12.0
    static let monteurszulageSchweiz: Double = 18.0
    static let monteurszulageAusland: Double = 50.0
    static let werkOrt: String = "Steffisburg"
    // Wechselkurs für Schweiz-Verpflegung und -Monteurszulage: 1 EUR = eurChfRate CHF
    // (offizielle Notierungsrichtung, z. B. EZB-Referenzkurs). Wird automatisch alle
    // 14 Tage über die Frankfurter-API aktualisiert; dieser Wert ist nur der Startwert.
    static let eurChfRate: Double = 0.93
    // Wochenend-/Feiertagszulage: pauschal pro Tag, zusätzlich zur Verpflegungspauschale.
    // Inland + Schweiz gelten als "Europa"-Tarif (Schweiz in CHF, wie Monteurszulage),
    // Ausland als "Übrige Gebiete"-Tarif.
    static let wochenendzulageInland:  Double = 60.0
    static let wochenendzulageSchweiz: Double = 90.0
    static let wochenendzulageAusland: Double = 72.0
}

// MARK: - Verpflegungsmodus
enum MealMode: String, Codable, CaseIterable {
    case gesetzlich   = "Gesetzlich"
    case eigeneStufen = "Eigene Stufen"
    var localizedName: String { rawValue }
}

// MARK: - Tagesart (Mehrtägige Reise)
enum DayType: String, Codable, CaseIterable {
    case automatisch = "Automatisch"
    case eintaegig   = "Eintägig"
    case anreisetag  = "Anreisetag"
    case abreisetag  = "Abreisetag"
    case vollerTag   = "Voller Tag"
    var localizedName: String { rawValue }
    var shortLabel: String {
        switch self {
        case .automatisch: return "Auto"
        case .eintaegig:   return "Eintägig"
        case .anreisetag:  return "Anreisetag"
        case .abreisetag:  return "Abreisetag"
        case .vollerTag:   return "Voller Tag"
        }
    }
}

// MARK: - Reiseregion
enum TravelRegion: String, Codable, CaseIterable {
    case inland   = "Inland"
    case schweiz  = "Schweiz"
    case ausland  = "Ausland"
    var icon: String {
        switch self {
        case .inland:  return "flag.fill"
        case .schweiz: return "cross.fill"
        case .ausland: return "globe.europe.africa.fill"
        }
    }
    var localizedName: String {
        switch self {
        case .inland:  return L("region.inland")
        case .schweiz: return L("region.schweiz")
        case .ausland: return L("region.ausland")
        }
    }
}

struct MealRates {
    let rate1to3: Double
    let rate3to6: Double
    let rate6plus: Double
}

// MARK: - Trip Model
enum TripArt: String, Codable, CaseIterable {
    case geschaeftlich = "Geschäftlich"
    case privat        = "Privat"
    case gemischt      = "Gemischt"
}

struct Trip: Identifiable, Codable {
    var id = UUID()
    var from: String
    var to: String
    var date: Date
    var km: Double
    var note: String
    var art: TripArt = .geschaeftlich
    var distanceText: String?
    var durationText: String?
    var fahrzeitText: String?
    var fuelPricePerLiter: Double?  // Spritpreis €/L zum Fahrzeitpunkt
    var fuelConsumption: Double?    // Verbrauch L/100km
    var fuelTypeRaw: String?        // Kraftstoffart (e5 / e10 / diesel)
    var startTime: Date?            // Abfahrtszeit (Uhrzeit)
    var endTime: Date?              // Ankunftszeit (Uhrzeit)
    var purpose: String             // Fahrtgrund (z.B. Einzeltraining, Besprechung)
    var kunde: String = ""          // Kunde / Geschäftspartner (optional)
    var odometerStart: Double?      // Kilometerstand bei Fahrtbeginn (Fahrtenbuchmodus)
    var odometerEnd: Double?        // Kilometerstand bei Fahrtende (Fahrtenbuchmodus)
    var isCommute: Bool = false     // Wohnung–Arbeitsstätte (nur bei art == .privat relevant)
    var routeCoordinatesEncoded: String?  // GPS-Route "lat,lon;lat,lon;..." (Fahrtenbuchmodus)
    var odometerGapReason: String?  // Begründung, wenn Start-Kilometerstand vom Vorschlag abweicht
    var isStorno: Bool = false      // Fahrtenbuchmodus: Löschen storniert nur, statt zu entfernen
    // Gemischte Fahrt (art == .gemischt): privater Kilometeranteil; der geschäftliche Anteil
    // ergibt sich automatisch als Rest (km - privateKmPortion), siehe businessKm/privateKm.
    var privateKmPortion: Double?
    var mixedTripReason: String?    // Begründung der Aufteilung (Pflichtfeld bei .gemischt)

    /// Anzeigetext für Art/Kategorie – Arbeitsweg wird gesondert ausgewiesen (GoBD-Vorgabe),
    /// bleibt aber intern eine Privatfahrt (nicht erstattungsfähig, siehe tripReimbursement).
    var artLabel: String { art == .privat && isCommute ? "Wohnung – Arbeitsstätte" : art.rawValue }

    /// Für die Kilometerpauschale zählender Anteil: volle Strecke bei geschäftlichen Fahrten,
    /// 0 bei privaten Fahrten, bei gemischten Fahrten nur der geschäftliche Rest nach Abzug
    /// des privaten Anteils. Einzige Stelle, die diese Unterscheidung trifft – Erstattung,
    /// Statistik und Export rechnen alle darüber, damit sie nie auseinanderlaufen.
    var businessKm: Double {
        switch art {
        case .geschaeftlich: return km
        case .privat:         return 0
        case .gemischt:       return max(0, km - (privateKmPortion ?? 0))
        }
    }

    /// Gegenstück zu `businessKm`: der private Kilometeranteil derselben Fahrt.
    var privateKm: Double {
        switch art {
        case .geschaeftlich: return 0
        case .privat:         return km
        case .gemischt:       return min(km, max(0, privateKmPortion ?? 0))
        }
    }

    /// true für geschäftliche und gemischte Fahrten – für Zwecke, bei denen nur zählt, ob an
    /// diesem Tag überhaupt geschäftlich gefahren wurde (z. B. Verpflegungspauschale-
    /// Berechtigung), nicht der genaue Kilometeranteil.
    var isBusinessRelated: Bool { art != .privat }

    var fuelCost: Double? {
        guard km > 0 else { return nil }
        // Hybrid: fuelTypeRaw = "hybrid|benzinPreis|benzinVerbrauch"
        if let raw = fuelTypeRaw, raw.hasPrefix("hybrid|") {
            let parts = raw.split(separator: "|", maxSplits: 3).map(String.init)
            guard parts.count >= 3,
                  let benzinPreis = Double(parts[1].replacingOccurrences(of: ",", with: ".")),
                  let benzinCons  = Double(parts[2].replacingOccurrences(of: ",", with: ".")) else { return nil }
            let benzinCost = (km / 100.0) * benzinCons * benzinPreis
            // Strom-Anteil aus fuelPricePerLiter / fuelConsumption
            let stromCost: Double
            if let p = fuelPricePerLiter, let c = fuelConsumption {
                stromCost = (km / 100.0) * c * p
            } else { stromCost = 0 }
            return benzinCost + stromCost
        }
        guard let price = fuelPricePerLiter, let cons = fuelConsumption else { return nil }
        return (km / 100.0) * cons * price
    }

    enum CodingKeys: String, CodingKey {
        case id, from, to, date, km, note, art, distanceText, durationText, fahrzeitText
        case fuelPricePerLiter, fuelConsumption, fuelTypeRaw, startTime, endTime, purpose
        case odometerStart, odometerEnd, isCommute, routeCoordinatesEncoded
        case odometerGapReason, isStorno, kunde, privateKmPortion, mixedTripReason
    }

    init(id: UUID = UUID(), from: String, to: String, date: Date = Date(),
         km: Double, note: String = "", art: TripArt = .geschaeftlich,
         distanceText: String? = nil,
         durationText: String? = nil, fahrzeitText: String? = nil,
         fuelPricePerLiter: Double? = nil, fuelConsumption: Double? = nil,
         fuelTypeRaw: String? = nil, startTime: Date? = nil, endTime: Date? = nil,
         purpose: String = "", kunde: String = "", odometerStart: Double? = nil, odometerEnd: Double? = nil,
         isCommute: Bool = false, routeCoordinatesEncoded: String? = nil,
         odometerGapReason: String? = nil, isStorno: Bool = false,
         privateKmPortion: Double? = nil, mixedTripReason: String? = nil) {
        self.id = id; self.from = from; self.to = to; self.date = date
        self.km = km; self.note = note; self.art = art; self.distanceText = distanceText
        self.durationText = durationText; self.fahrzeitText = fahrzeitText
        self.fuelPricePerLiter = fuelPricePerLiter; self.fuelConsumption = fuelConsumption
        self.fuelTypeRaw = fuelTypeRaw; self.startTime = startTime; self.endTime = endTime
        self.purpose = purpose; self.kunde = kunde
        self.odometerStart = odometerStart; self.odometerEnd = odometerEnd
        self.isCommute = isCommute; self.routeCoordinatesEncoded = routeCoordinatesEncoded
        self.odometerGapReason = odometerGapReason; self.isStorno = isStorno
        self.privateKmPortion = privateKmPortion; self.mixedTripReason = mixedTripReason
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        from = try c.decode(String.self, forKey: .from)
        to = try c.decode(String.self, forKey: .to)
        date = try c.decode(Date.self, forKey: .date)
        km = try c.decode(Double.self, forKey: .km)
        note = try c.decode(String.self, forKey: .note)
        art  = try c.decodeIfPresent(TripArt.self, forKey: .art) ?? .geschaeftlich
        distanceText = try c.decodeIfPresent(String.self, forKey: .distanceText)
        durationText = try c.decodeIfPresent(String.self, forKey: .durationText)
        fahrzeitText = try c.decodeIfPresent(String.self, forKey: .fahrzeitText)
        fuelPricePerLiter = try c.decodeIfPresent(Double.self, forKey: .fuelPricePerLiter)
        fuelConsumption = try c.decodeIfPresent(Double.self, forKey: .fuelConsumption)
        fuelTypeRaw = try c.decodeIfPresent(String.self, forKey: .fuelTypeRaw)
        startTime = try c.decodeIfPresent(Date.self, forKey: .startTime)
        endTime   = try c.decodeIfPresent(Date.self, forKey: .endTime)
        purpose   = try c.decodeIfPresent(String.self, forKey: .purpose) ?? ""
        kunde     = try c.decodeIfPresent(String.self, forKey: .kunde) ?? ""
        odometerStart = try c.decodeIfPresent(Double.self, forKey: .odometerStart)
        odometerEnd   = try c.decodeIfPresent(Double.self, forKey: .odometerEnd)
        isCommute     = try c.decodeIfPresent(Bool.self, forKey: .isCommute) ?? false
        routeCoordinatesEncoded = try c.decodeIfPresent(String.self, forKey: .routeCoordinatesEncoded)
        odometerGapReason = try c.decodeIfPresent(String.self, forKey: .odometerGapReason)
        isStorno = try c.decodeIfPresent(Bool.self, forKey: .isStorno) ?? false
        privateKmPortion = try c.decodeIfPresent(Double.self, forKey: .privateKmPortion)
        mixedTripReason  = try c.decodeIfPresent(String.self, forKey: .mixedTripReason)
    }
}

// MARK: - Änderungsprotokoll (Fahrtenbuchmodus)
// Unveränderliches, verkettetes Protokoll aller Änderungen/Löschungen an Fahrten, Arbeitszeiten,
// Übernachtungen, KFZ-Kosten, Reisespesen und privaten Ausgaben. Nur aktiv, wenn
// DataStore.fahrtenbuchModusEnabled eingeschaltet ist (siehe DataStore.logChange).
// Jeder Eintrag referenziert per previousHash den Hash des vorherigen Eintrags – wird die lokal
// gespeicherte Historie nachträglich manipuliert, bricht die Kette nachweisbar.
enum ChangeType: String, Codable {
    case created, updated, deleted
    /// Von RollbackGuard eingefügt, wenn beim App-Start ein in der Keychain (geräte-
    /// gebunden, backup-ausgeschlossen) gespeicherter Ketten-Stand weiter fortgeschritten
    /// ist als die aktuell geladene changeLog – Hinweis auf ein eingespieltes altes Backup.
    case rollbackDetected
}

enum LoggedEntityType: String, Codable, CaseIterable {
    case trip, meal, hotel, vehicleCost, reiseSpese, privateExpense, odometerPhoto

    var localizedName: String {
        switch self {
        case .trip:           return L("tab.trips")
        case .meal:            return L("tab.meals")
        case .hotel:           return L("tab.accommodation")
        case .vehicleCost:     return L("tab.vehicle")
        case .reiseSpese:      return "Reisespesen"
        case .privateExpense:  return "Private Ausgaben"
        case .odometerPhoto:   return "Tachofoto"
        }
    }
}

struct ChangeLogEntry: Identifiable, Codable {
    let id: UUID
    let entityType: LoggedEntityType
    let entityID: UUID
    let changeType: ChangeType
    let timestamp: Date
    let snapshotBefore: Data?   // JSON-Snapshot vor der Änderung (nil bei .created)
    let snapshotAfter: Data?    // JSON-Snapshot nach der Änderung (nil bei .deleted)
    let previousHash: String
    let hash: String
    var seq: Int = 0                     // fortlaufende Nummer, für RollbackGuard
    var deviceSignature: String = ""     // ECDSA-Signatur von `hash`, siehe FahrtenbuchSigner
    // Öffentlicher Schlüssel, der zu `deviceSignature` gehört (hex, x9.63-Form) – pro Eintrag
    // mitgespeichert statt nur einmal zentral, damit jede Signatur auch nach einem Geräte- oder
    // Schlüsselwechsel noch für sich allein überprüfbar bleibt (siehe FahrtenbuchSigner.verify).
    var devicePublicKey: String = ""
    var tsaTokenBase64: String?          // RFC-3161-Zeitstempel-Token (freetsa.org), asynchron nachgetragen
    // Zweiter, unabhängiger Zeitstempel (DFN-Verein) – fällt ein Anbieter aus oder wird er
    // angezweifelt, bleibt die zeitliche Verankerung über den anderen trotzdem bestehen.
    var tsaTokenBase64DFN: String?
    var changeReason: String?            // Pflicht-Änderungsgrund bei .updated im Fahrtenbuchmodus

    init(id: UUID, entityType: LoggedEntityType, entityID: UUID, changeType: ChangeType,
         timestamp: Date, snapshotBefore: Data?, snapshotAfter: Data?, previousHash: String,
         hash: String, seq: Int = 0, deviceSignature: String = "", devicePublicKey: String = "",
         tsaTokenBase64: String? = nil, tsaTokenBase64DFN: String? = nil, changeReason: String? = nil) {
        self.id = id; self.entityType = entityType; self.entityID = entityID
        self.changeType = changeType; self.timestamp = timestamp
        self.snapshotBefore = snapshotBefore; self.snapshotAfter = snapshotAfter
        self.previousHash = previousHash; self.hash = hash
        self.seq = seq; self.deviceSignature = deviceSignature; self.devicePublicKey = devicePublicKey
        self.tsaTokenBase64 = tsaTokenBase64; self.tsaTokenBase64DFN = tsaTokenBase64DFN
        self.changeReason = changeReason
    }

    // Eigener Decoder: seq/deviceSignature/devicePublicKey/tsaTokenBase64/tsaTokenBase64DFN/
    // changeReason kamen erst später dazu – ohne decodeIfPresent-Fallback würde das Decodieren
    // bereits bestehender, gespeicherter Änderungsprotokolle (ohne diese Felder) komplett
    // fehlschlagen und die Historie verlieren.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        entityType = try c.decode(LoggedEntityType.self, forKey: .entityType)
        entityID = try c.decode(UUID.self, forKey: .entityID)
        changeType = try c.decode(ChangeType.self, forKey: .changeType)
        timestamp = try c.decode(Date.self, forKey: .timestamp)
        snapshotBefore = try c.decodeIfPresent(Data.self, forKey: .snapshotBefore)
        snapshotAfter = try c.decodeIfPresent(Data.self, forKey: .snapshotAfter)
        previousHash = try c.decode(String.self, forKey: .previousHash)
        hash = try c.decode(String.self, forKey: .hash)
        seq = try c.decodeIfPresent(Int.self, forKey: .seq) ?? 0
        deviceSignature = try c.decodeIfPresent(String.self, forKey: .deviceSignature) ?? ""
        devicePublicKey = try c.decodeIfPresent(String.self, forKey: .devicePublicKey) ?? ""
        tsaTokenBase64 = try c.decodeIfPresent(String.self, forKey: .tsaTokenBase64)
        tsaTokenBase64DFN = try c.decodeIfPresent(String.self, forKey: .tsaTokenBase64DFN)
        changeReason = try c.decodeIfPresent(String.self, forKey: .changeReason)
    }

    /// Feldweiser Vergleich der JSON-Snapshots vor/nach der Änderung – entitätsunabhängig, damit
    /// kein eigener Diff-Code pro Trip/Meal/Hotel/… nötig ist. Wird sowohl in der
    /// Änderungsprotokoll-Ansicht (ChangeLogView) als auch in den Fahrtenbuch-/Prüferexporten
    /// verwendet, damit ein Prüfer die geänderten Feldwerte direkt im Export sieht, ohne dafür
    /// ein Backup wiederherstellen zu müssen (Kundenanfrage über Verfahrensdokumentation).
    var fieldDiffLines: [String] {
        guard changeType == .updated else { return [] }
        let before = Self.jsonDict(snapshotBefore)
        let after  = Self.jsonDict(snapshotAfter)
        let keys = Set(before.keys).union(after.keys).sorted()
        var lines: [String] = []
        for key in keys where key != "id" {
            let b = before[key].map(Self.describeJSONValue) ?? "–"
            let a = after[key].map(Self.describeJSONValue) ?? "–"
            if b != a { lines.append("\(key): \(b) → \(a)") }
        }
        return lines
    }

    private static func jsonDict(_ data: Data?) -> [String: Any] {
        guard let data,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return [:] }
        return obj
    }

    private nonisolated static func describeJSONValue(_ value: Any) -> String {
        if let s = value as? String { return s }
        if let n = value as? NSNumber { return n.stringValue }
        if value is NSNull { return "–" }
        return "\(value)"
    }
}

// MARK: - Favorit-Fahrt
struct FavoriteTrip: Identifiable, Codable, Equatable {
    var id   = UUID()
    var from : String
    var to   : String
    var km   : Double
}

// MARK: - Wiederkehrende Fahrt
struct RecurringTrip: Identifiable, Codable, Equatable {
    var id       = UUID()
    var from     : String
    var to       : String
    var km       : Double
    var weekdays : [Int]    // Calendar.weekday: 1=So 2=Mo 3=Di 4=Mi 5=Do 6=Fr 7=Sa
    var note     : String   = ""
    var isActive : Bool     = true

    static let weekdayNames = ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]

    var weekdayLabel: String {
        weekdays
            .sorted()
            .map { $0 >= 1 && $0 <= 7 ? Self.weekdayNames[$0 - 1] : "?" }
            .joined(separator: ", ")
    }

    func matchesToday() -> Bool {
        guard isActive else { return false }
        let wd = Calendar.current.component(.weekday, from: Date())
        return weekdays.contains(wd)
    }
}

// MARK: - Tachofoto (Fahrtenbuchmodus, Zusatznachweis für Betriebsprüfungen)
// Enthält bewusst NICHT die Bilddaten selbst: die liegen als eigene, auf ca. 1600px Breite
// skalierte und komprimierte JPEG-Datei im Dateisystem (siehe OdometerPhotoStore). Dieses
// Metadaten-Objekt ist klein genug, um zusammen mit `sha256` in die Hashkette des
// Fahrtenbuchmodus einzufließen (DataStore.logChange, LoggedEntityType.odometerPhoto) und
// bleibt auch im Backup-JSON winzig, selbst wenn Jahre an Fotos existieren.
struct OdometerPhoto: Identifiable, Codable, Equatable {
    var id     = UUID()
    var date   : Date
    var km     : Double
    /// SHA-256 der komprimierten JPEG-Bytes – beweist zusammen mit dem Hashketten-Eintrag,
    /// dass genau dieses Foto zu diesem Zeitpunkt existierte und seither unverändert ist.
    var sha256 : String
    var note   : String = ""

    var filename: String { "\(id.uuidString).jpg" }

    init(id: UUID = UUID(), date: Date, km: Double, sha256: String, note: String = "") {
        self.id = id; self.date = date; self.km = km; self.sha256 = sha256; self.note = note
    }

    enum CodingKeys: String, CodingKey { case id, date, km, sha256, note, imageBase64 }

    // Eigener Decoder: Backups aus Build 178 (Base64-Bild direkt im Feld `imageBase64`, noch
    // ohne `sha256`) sollen beim Restore nicht stillschweigend das Foto verlieren – das Bild
    // wird einmalig als Datei übernommen (OdometerPhotoStore) und der Hash nachträglich daraus
    // berechnet, statt die ganze Backup-Datei an einem fehlenden `sha256`-Feld scheitern zu
    // lassen.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        km = try c.decode(Double.self, forKey: .km)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        if let hash = try c.decodeIfPresent(String.self, forKey: .sha256) {
            sha256 = hash
        } else if let legacyBase64 = try c.decodeIfPresent(String.self, forKey: .imageBase64),
                  let imageData = Data(base64Encoded: legacyBase64) {
            sha256 = OdometerPhotoStore.sha256Hex(imageData)
            OdometerPhotoStore.save(imageData, filename: "\(id.uuidString).jpg")
        } else {
            sha256 = ""
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(date, forKey: .date)
        try c.encode(km, forKey: .km)
        try c.encode(sha256, forKey: .sha256)
        try c.encode(note, forKey: .note)
    }
}

// MARK: - Meal Model
struct MealEntry: Identifiable, Codable {
    var id = UUID()
    var date: Date; var startTime: Date; var endTime: Date; var note: String
    var region: TravelRegion
    var breakfastAmount: Double = 0.0
    var ownBreakfastAmount: Double = 0.0
    var pauseMinutes: Int = 0
    var excludeTrips: Bool = false
    var workedAtPlant: Bool = false
    var isHoliday: Bool = false
    var isTraining: Bool = false
    var weekendAwayOnly: Bool = false
    // v1.18 – Gesetzlicher Modus
    var dayType: DayType = .automatisch
    var providedBreakfast: Bool = false
    var providedLunch:     Bool = false
    var providedDinner:    Bool = false
    /// Zeitpunkt der letzten nachträglichen Bearbeitung (nicht der Ersterfassung) – rein
    /// informativ zur Nachvollziehbarkeit, kein kryptografisches Änderungsprotokoll wie im
    /// Fahrtenbuchmodus (das gilt nur für Trips/changeReason, nicht für Verpflegungseinträge).
    var editedAt: Date? = nil

    enum CodingKeys: String, CodingKey {
        case id, date, startTime, endTime, note, region, breakfastAmount, ownBreakfastAmount
        case pauseMinutes, excludeTrips, workedAtPlant, isHoliday, isTraining, weekendAwayOnly
        case dayType, providedBreakfast, providedLunch, providedDinner, editedAt
    }
    init(id: UUID = UUID(), date: Date, startTime: Date, endTime: Date, note: String,
         region: TravelRegion = .inland, breakfastAmount: Double = 0.0,
         ownBreakfastAmount: Double = 0.0, pauseMinutes: Int = 0, excludeTrips: Bool = false,
         workedAtPlant: Bool = false, isHoliday: Bool = false, isTraining: Bool = false,
         weekendAwayOnly: Bool = false,
         dayType: DayType = .automatisch,
         providedBreakfast: Bool = false, providedLunch: Bool = false, providedDinner: Bool = false,
         editedAt: Date? = nil) {
        self.id = id; self.date = date; self.startTime = startTime; self.endTime = endTime
        self.note = note; self.region = region; self.breakfastAmount = breakfastAmount
        self.ownBreakfastAmount = ownBreakfastAmount; self.pauseMinutes = pauseMinutes
        self.excludeTrips = excludeTrips; self.workedAtPlant = workedAtPlant
        self.isHoliday = isHoliday; self.isTraining = isTraining
        self.weekendAwayOnly = weekendAwayOnly
        self.dayType = dayType
        self.providedBreakfast = providedBreakfast; self.providedLunch = providedLunch
        self.providedDinner = providedDinner
        self.editedAt = editedAt
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        startTime = try c.decode(Date.self, forKey: .startTime)
        endTime = try c.decode(Date.self, forKey: .endTime)
        note = try c.decode(String.self, forKey: .note)
        region = try c.decodeIfPresent(TravelRegion.self, forKey: .region) ?? .inland
        breakfastAmount = try c.decodeIfPresent(Double.self, forKey: .breakfastAmount) ?? 0.0
        ownBreakfastAmount = try c.decodeIfPresent(Double.self, forKey: .ownBreakfastAmount) ?? 0.0
        pauseMinutes = try c.decodeIfPresent(Int.self, forKey: .pauseMinutes) ?? 0
        excludeTrips = try c.decodeIfPresent(Bool.self, forKey: .excludeTrips) ?? false
        workedAtPlant = try c.decodeIfPresent(Bool.self, forKey: .workedAtPlant) ?? false
        isHoliday = try c.decodeIfPresent(Bool.self, forKey: .isHoliday) ?? false
        isTraining = try c.decodeIfPresent(Bool.self, forKey: .isTraining) ?? false
        weekendAwayOnly = try c.decodeIfPresent(Bool.self, forKey: .weekendAwayOnly) ?? false
        dayType = try c.decodeIfPresent(DayType.self, forKey: .dayType) ?? .automatisch
        providedBreakfast = try c.decodeIfPresent(Bool.self, forKey: .providedBreakfast) ?? false
        providedLunch     = try c.decodeIfPresent(Bool.self, forKey: .providedLunch)     ?? false
        providedDinner    = try c.decodeIfPresent(Bool.self, forKey: .providedDinner)    ?? false
        editedAt          = try c.decodeIfPresent(Date.self, forKey: .editedAt)
    }

    // Stunden ohne Pausenabzug (gesetzlicher Modus: Pausen zählen zur Abwesenheit)
    var rawHours: Double {
        var h = endTime.timeIntervalSince(startTime) / 3600
        if h < 0 { h += 24 } // Nachtschicht (z.B. 22:00–06:00)
        return max(0, h)
    }
    // Stunden mit Pausenabzug (eigene Stufen)
    var hours: Double {
        var h = endTime.timeIntervalSince(startTime) / 3600
        if h < 0 { h += 24 }
        return max(0, h - Double(pauseMinutes) / 60)
    }
    var isNightShift: Bool { endTime.timeIntervalSince(startTime) / 3600 < 0 }

    // Eigene-Stufen-Berechnung (unverändert)
    func mealAllowance(rates: MealRates) -> Double {
        if weekendAwayOnly { return rates.rate6plus }
        switch hours { case ..<3: return rates.rate1to3; case ..<6: return rates.rate3to6; default: return rates.rate6plus }
    }
    func allowance(rates: MealRates) -> Double { max(0, mealAllowance(rates: rates) - breakfastAmount) + ownBreakfastAmount }
    func allowanceLabel(rates: MealRates) -> String {
        if weekendAwayOnly { return L("meals.level.3") }
        switch hours { case ..<3: return L("meals.level.none"); case ..<6: return L("meals.level.2"); default: return L("meals.level.3") }
    }

    // Gesetzliche Berechnung nach § 9 Abs. 4a EStG
    func legalAllowance(resolvedDayType: DayType, dayRate: Double, fullDayRate: Double, totalHours: Double? = nil) -> Double {
        let h = totalHours ?? rawHours
        let base: Double
        if weekendAwayOnly {
            base = fullDayRate
        } else {
            switch resolvedDayType {
            case .anreisetag, .abreisetag: base = dayRate
            case .vollerTag:               base = fullDayRate
            case .eintaegig, .automatisch:
                // Ohne passenden Hoteleintrag lässt sich eine einzelne Tagesart nicht auflösen
                // (siehe resolvedDayType). Ab 24 Std. ist die Abwesenheit aber zwangsläufig
                // keine eintägige Reise mehr, auch ohne Übernachtungseintrag – jede volle
                // 24-Std.-Spanne zählt als voller Tag, der angebrochene Rest wie ein An-/
                // Abreisetag (14 €, unabhängig von dessen Stundenzahl), statt weiterhin nur
                // den einfachen Satz für die gesamte Abwesenheit anzusetzen.
                if h >= 24 {
                    let wholeDays = Int(h / 24)
                    let remainder = h - Double(wholeDays) * 24
                    base = Double(wholeDays) * fullDayRate + (remainder > 0 ? dayRate : 0)
                } else {
                    base = h > 8 ? dayRate : 0
                }
            }
        }
        let deduction = (providedBreakfast ? fullDayRate * 0.20 : 0)
                      + (providedLunch     ? fullDayRate * 0.40 : 0)
                      + (providedDinner    ? fullDayRate * 0.40 : 0)
        return max(0, base - deduction)
    }
    func legalAllowanceLabel(resolvedDayType: DayType, totalHours: Double? = nil) -> String {
        let h = totalHours ?? rawHours
        if weekendAwayOnly { return "Voller Tag" }
        switch resolvedDayType {
        case .anreisetag:  return "Anreisetag"
        case .abreisetag:  return "Abreisetag"
        case .vollerTag:   return "Voller Tag"
        case .eintaegig, .automatisch:
            if h >= 24 { return "> 24 h" }
            return h > 8 ? "> 8 h" : "bis 8 h"
        }
    }
}

// MARK: - Hotel Model
enum HotelMode: String, Codable, CaseIterable {
    case flat   = "Pauschale"
    case actual = "Tatsächlicher Betrag"
    var localizedName: String {
        switch self { case .flat: return L("hotel.mode.flat"); case .actual: return L("hotel.mode.actual") }
    }
}

struct HotelEntry: Identifiable, Codable {
    var id             = UUID()
    var date           : Date    // Check-in
    var checkOutDate   : Date?   // Check-out (NEU)
    var city           : String
    var hotelName      : String
    var mode           : HotelMode
    var actualCost     : Double  // Gesamtbetrag inkl. MwSt (NEU: immer Gesamtbetrag)
    var numberOfNights       : Int     // Anzahl Nächte (NEU)
    /// Frühstück im Hotelpreis inbegriffen → 20 % der Tagespauschale werden abgezogen
    var breakfastIncluded    : Bool = false
    /// Kosten vom Arbeitgeber erstattet → nicht in die steuerliche Erstattung einrechnen
    var paidByEmployer       : Bool = false

    enum CodingKeys: String, CodingKey {
        case id, date, checkOutDate, city, hotelName, mode, actualCost, numberOfNights, breakfastIncluded, paidByEmployer
    }
    init(id: UUID = UUID(), date: Date, checkOutDate: Date? = nil,
         city: String, hotelName: String, mode: HotelMode,
         actualCost: Double, numberOfNights: Int = 1, breakfastIncluded: Bool = false,
         paidByEmployer: Bool = false) {
        self.id = id; self.date = date; self.checkOutDate = checkOutDate
        self.city = city; self.hotelName = hotelName; self.mode = mode
        self.actualCost = actualCost; self.numberOfNights = max(1, numberOfNights)
        self.breakfastIncluded = breakfastIncluded
        self.paidByEmployer = paidByEmployer
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        checkOutDate = try c.decodeIfPresent(Date.self, forKey: .checkOutDate)
        city = try c.decode(String.self, forKey: .city)
        hotelName = try c.decode(String.self, forKey: .hotelName)
        mode = try c.decode(HotelMode.self, forKey: .mode)
        actualCost = try c.decode(Double.self, forKey: .actualCost)
        numberOfNights = try c.decodeIfPresent(Int.self, forKey: .numberOfNights) ?? 1
        breakfastIncluded = try c.decodeIfPresent(Bool.self, forKey: .breakfastIncluded) ?? false
        paidByEmployer = try c.decodeIfPresent(Bool.self, forKey: .paidByEmployer) ?? false
    }
    /// Erstattungsfähiger Betrag: 0 wenn AG die Kosten trägt.
    func amount(flat: Double) -> Double {
        if paidByEmployer { return 0 }
        switch mode { case .flat: return flat * Double(numberOfNights); case .actual: return actualCost }
    }
    /// Tatsächliche Kosten unabhängig von der Kostenübernahme (für Anzeige/PDF).
    func rawAmount(flat: Double) -> Double {
        switch mode { case .flat: return flat * Double(numberOfNights); case .actual: return actualCost }
    }
    func amountPerNight(flat: Double) -> Double {
        switch mode { case .flat: return flat; case .actual: return actualCost / Double(max(1, numberOfNights)) }
    }
}

// MARK: - Fahrzeugkosten Model
enum VehicleCostCategory: String, Codable, CaseIterable {
    case werkstatt       = "Werkstatt / Reparatur"
    case leasing         = "Leasing"
    case versicherung    = "Versicherung"
    case tuvHu           = "TÜV / HU"
    case steuer          = "KFZ-Steuer"
    case reifen          = "Reifen"
    case strom           = "Strom / Laden"
    case fahrzeugwaesche = "Fahrzeugwäsche"
    case sonstiges       = "Sonstiges"

    var icon: String {
        switch self {
        case .werkstatt:       return "wrench.and.screwdriver.fill"
        case .leasing:         return "car.fill"
        case .versicherung:    return "shield.fill"
        case .tuvHu:           return "checkmark.seal.fill"
        case .steuer:          return "eurosign.circle.fill"
        case .reifen:          return "circle.circle.fill"
        case .strom:           return "bolt.fill"
        case .fahrzeugwaesche: return "sparkles"
        case .sonstiges:       return "car.fill"
        }
    }
    var colorName: String {
        switch self {
        case .werkstatt:       return "orange"
        case .leasing:         return "indigo"
        case .versicherung:    return "blue"
        case .tuvHu:           return "green"
        case .steuer:          return "purple"
        case .reifen:          return "teal"
        case .strom:           return "yellow"
        case .fahrzeugwaesche: return "cyan"
        case .sonstiges:       return "gray"
        }
    }
    var localizedName: String {
        switch self {
        case .werkstatt:       return L("vehicle.cat.werkstatt")
        case .leasing:         return L("vehicle.cat.leasing")
        case .versicherung:    return L("vehicle.cat.versicherung")
        case .tuvHu:           return L("vehicle.cat.tuev")
        case .steuer:          return L("vehicle.cat.steuer")
        case .reifen:          return L("vehicle.cat.reifen")
        case .strom:           return L("vehicle.cat.strom")
        case .fahrzeugwaesche: return L("vehicle.cat.waesche")
        case .sonstiges:       return L("vehicle.cat.sonstiges")
        }
    }
}

struct VehicleCost: Identifiable, Codable {
    var id       = UUID()
    var date     : Date
    var category : VehicleCostCategory
    var title    : String
    var amount   : Double
    var note     : String
    var mileage  : Int?
}

// MARK: - Private Ausgaben (NEU – nicht in Gesamterstattung)
struct PrivateExpense: Identifiable, Codable {
    var id = UUID()
    var date: Date; var title: String; var amount: Double; var note: String
    enum CodingKeys: String, CodingKey { case id, date, title, amount, note }
    init(id: UUID = UUID(), date: Date, title: String = "", amount: Double, note: String = "") {
        self.id = id; self.date = date; self.title = title; self.amount = amount; self.note = note
    }
}

// MARK: - Reisespesen Model
enum ReisespesenKategorie: String, Codable, CaseIterable, Identifiable {
    var id: String { rawValue }
    case werkstatt       = "Werkstatt"
    case leasing         = "Leasing"
    case vignetteMaut    = "Vignette / Maut"
    case benzin          = "Benzin"
    case strom           = "Strom / Laden"
    case kfzSteuer       = "KFZ-Steuer"
    case kfzVersicherung = "KFZ-Versicherung"
    case verpflegung     = "Verpflegung"
    case sonstiges       = "Sonstiges"

    var icon: String {
        switch self {
        case .werkstatt:       return "wrench.and.screwdriver.fill"
        case .leasing:         return "car.fill"
        case .vignetteMaut:    return "road.lanes"
        case .benzin:          return "fuelpump.fill"
        case .strom:           return "bolt.fill"
        case .kfzSteuer:       return "eurosign.circle.fill"
        case .kfzVersicherung: return "shield.fill"
        case .verpflegung:     return "fork.knife.circle.fill"
        case .sonstiges:       return "creditcard.fill"
        }
    }
    var color: String {
        switch self {
        case .werkstatt:       return "orange"
        case .leasing:         return "indigo"
        case .vignetteMaut:    return "blue"
        case .benzin:          return "red"
        case .strom:           return "green"
        case .kfzSteuer:       return "purple"
        case .kfzVersicherung: return "teal"
        case .verpflegung:     return "brown"
        case .sonstiges:       return "gray"
        }
    }
    var localizedName: String {
        switch self {
        case .werkstatt:       return L("kfz.cat.werkstatt")
        case .leasing:         return L("kfz.cat.leasing")
        case .vignetteMaut:    return L("kfz.cat.vignette")
        case .benzin:          return L("kfz.cat.benzin")
        case .strom:           return L("kfz.cat.strom")
        case .kfzSteuer:       return L("kfz.cat.steuer")
        case .kfzVersicherung: return L("kfz.cat.versicherung")
        case .verpflegung:     return L("kfz.cat.verpflegung")
        case .sonstiges:       return L("kfz.cat.sonstiges")
        }
    }

    /// true = gehört zu KFZ-Kosten, false = sonstige Reisespesen
    var isKFZ: Bool {
        switch self {
        case .werkstatt, .leasing, .vignetteMaut, .kfzSteuer, .kfzVersicherung, .strom, .sonstiges:
            return true
        case .benzin, .verpflegung:
            return false
        }
    }
}

struct ReiseSpese: Identifiable, Codable {
    var id = UUID()
    var date: Date; var kategorie: ReisespesenKategorie
    var title: String; var amount: Double; var note: String
    enum CodingKeys: String, CodingKey { case id, date, kategorie, title, amount, note }
    init(id: UUID = UUID(), date: Date, kategorie: ReisespesenKategorie = .sonstiges,
         title: String = "", amount: Double, note: String = "") {
        self.id = id; self.date = date; self.kategorie = kategorie
        self.title = title; self.amount = amount; self.note = note
    }
}
