import Foundation
import Combine
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Backup-Datenstruktur
struct AppBackup: Codable {
    let version: Int
    let exportedAt: Date
    let trips: [Trip]
    let meals: [MealEntry]
    let hotels: [HotelEntry]
    let vehicleCosts: [VehicleCost]
    let reiseSpesen: [ReiseSpese]
    let privateExpenses: [PrivateExpense]
    let kmRate: Double
    let defaultFuelConsumption: Double
    let inlandMeal1to3: Double
    let inlandMeal3to6: Double
    let inlandMeal6plus: Double
    let swissMeal1to3: Double
    let swissMeal3to6: Double
    let swissMeal6plus: Double
    let abroadMeal1to3: Double
    let abroadMeal3to6: Double
    let abroadMeal6plus: Double
    let hotelFlat: Double
    let breakfastFlat: Double
    // Version 3: Einstellungen
    let homeAddress: String?
    let defaultFuelType: String?
    let defaultFuelPriceE5: String?
    let defaultFuelPriceE10: String?
    let defaultFuelPriceDiesel: String?
    let defaultFuelPriceElektro: String?
    let defaultFuelPriceHybrid: String?
    let defaultConsumptionE5: String?
    let defaultConsumptionE10: String?
    let defaultConsumptionDiesel: String?
    let defaultConsumptionElektro: String?
    let defaultConsumptionHybrid: String?
    // Version 4: Gesetzlicher Modus
    let mealMode: String?
    let legalInlandDay: Double?
    let legalInlandFullDay: Double?
    let legalSwissDay: Double?
    let legalSwissFullDay: Double?
    let legalAbroadDay: Double?
    let legalAbroadFullDay: Double?
    // Version 5: Favoriten & Wiederkehrende Fahrten
    let favorites: [FavoriteTrip]?
    let recurringTrips: [RecurringTrip]?
    // Version 6: Änderungsprotokoll (Fahrtenbuchmodus) – Hash-Kette, Signaturen, TSA-Zeitstempel.
    // Ohne dieses Feld ging beim Wiederherstellen eines Backups die komplette
    // Nachvollziehbarkeits-Historie verloren, obwohl die Fahrten selbst erhalten blieben.
    let changeLog: [ChangeLogEntry]?
    // Version 7: Tachofotos (Fahrtenbuchmodus) – ursprünglich mit Base64-eingebetteten Fotos
    // (Build 178). Version 8: nur noch die schlanken Metadaten inkl. SHA-256, die Fotos selbst
    // liegen als eigene Dateien im begleitenden ZIP (siehe createBackupData/restore) – hält die
    // JSON klein und lässt keine Datei beim Verschieben der Sicherung zurück, da ZIP und JSON
    // ein einziges Archiv bilden (Kundenanfrage).
    let odometerPhotos: [OdometerPhoto]?

    static let currentVersion = 8

    var totalEntries: Int {
        trips.count + meals.count + hotels.count + vehicleCosts.count + reiseSpesen.count + privateExpenses.count
    }
}

// MARK: - Datumscodierung mit Sekundenbruchteilen
// Die Hashes im Änderungsprotokoll rechnen den Zeitstempel bis auf die Millisekunde genau ein
// (siehe DataStore.logChange: String(timestamp.timeIntervalSince1970)). Reines ISO-8601 ohne
// Sekundenbruchteile (Swifts .iso8601-Strategie) würde beim Zurückspielen eines Backups den
// Zeitstempel auf volle Sekunden runden – die nachträgliche Kettenprüfung würde dann jeden
// restaurierten Eintrag fälschlich als manipuliert melden, obwohl nur gerundet wurde. Beim
// Decodieren wird trotzdem auch das knappere Format akzeptiert (Alt-Backups, Android-Import).
enum BackupDateCoding {
    private static let fractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let plain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static let encoding = JSONEncoder.DateEncodingStrategy.custom { date, encoder in
        var container = encoder.singleValueContainer()
        try container.encode(fractional.string(from: date))
    }

    static let decoding = JSONDecoder.DateDecodingStrategy.custom { decoder in
        let container = try decoder.singleValueContainer()
        let s = try container.decode(String.self)
        if let d = fractional.date(from: s) ?? plain.date(from: s) { return d }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Ungültiges Datum: \(s)")
    }
}

// MARK: - Android-Backup → iOS-Format
/// Wandelt eine Sicherung der Android-App (snake_case, Zeitstempel in ms) in das iOS-Backup-Format
/// um, damit sie sich beim Gerätewechsel (Android → iPhone) einspielen lässt.
enum AndroidBackupConverter {

    /// Android-Sicherungen haben `settings` als Unterobjekt und kein `kmRate` auf oberster Ebene.
    static func isAndroidBackup(_ root: [String: Any]) -> Bool {
        guard root["kmRate"] == nil, root["settings"] is [String: Any] else { return false }
        return root["vehicle_costs"] != nil || root["travel_expenses"] != nil || root["exported_at"] != nil
    }

    // ── Hilfen ──────────────────────────────────────────────────────────────
    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static func double(_ v: Any?, _ fallback: Double = 0) -> Double {
        if let n = v as? NSNumber { return n.doubleValue }
        if let s = v as? String, let d = Double(s.replacingOccurrences(of: ",", with: ".")) { return d }
        return fallback
    }
    private static func int(_ v: Any?, _ fallback: Int = 0) -> Int {
        if let n = v as? NSNumber { return n.intValue }
        if let s = v as? String, let i = Int(s) { return i }
        return fallback
    }
    private static func bool(_ v: Any?) -> Bool {
        if let n = v as? NSNumber { return n.intValue != 0 }
        if let s = v as? String { return s == "1" || s.lowercased() == "true" }
        return false
    }
    private static func string(_ v: Any?) -> String { (v as? String) ?? "" }

    private static let isoFractionalFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    /// Dart schreibt z. B. „2026-10-10T13:00:00.123456“ (ohne Zeitzone) – für iOS in ein lesbares Format bringen.
    private static func isoString(from text: String) -> String? {
        if let d = isoFormatter.date(from: text) ?? isoFractionalFormatter.date(from: text) {
            return isoFormatter.string(from: d)
        }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        for pattern in ["yyyy-MM-dd'T'HH:mm:ss.SSSSSS", "yyyy-MM-dd'T'HH:mm:ss.SSS", "yyyy-MM-dd'T'HH:mm:ss"] {
            f.dateFormat = pattern
            if let d = f.date(from: text) { return isoFormatter.string(from: d) }
        }
        return nil
    }

    /// ms seit 1970 (Android) → ISO-8601-Text; Text-Daten werden ins iOS-Format gebracht.
    private static func iso(_ v: Any?) -> String? {
        if let s = v as? String { return s.isEmpty ? nil : isoString(from: s) }
        guard let n = v as? NSNumber else { return nil }
        let raw = n.doubleValue
        // Werte unter 10 Mrd. sind Sekunden, sonst Millisekunden
        let seconds = raw < 10_000_000_000 ? raw : raw / 1000
        return isoFormatter.string(from: Date(timeIntervalSince1970: seconds))
    }
    private static func isoOrNow(_ v: Any?) -> String { iso(v) ?? isoFormatter.string(from: Date()) }

    /// Gültige UUIDs bleiben erhalten, alles andere bekommt eine neue ID (sonst scheitert das Einlesen).
    private static func uuid(_ v: Any?) -> String {
        if let s = v as? String, UUID(uuidString: s) != nil { return s }
        return UUID().uuidString
    }

    private static func objects(_ v: Any?) -> [[String: Any]] { (v as? [[String: Any]]) ?? [] }

    // ── Zuordnungen ─────────────────────────────────────────────────────────
    private static let regionMap = ["inland": "Inland", "schweiz": "Schweiz", "ausland": "Ausland"]
    private static let dayTypeMap = [
        "automatisch": "Automatisch", "eintaegig": "Eintägig", "anreisetag": "Anreisetag",
        "abreisetag": "Abreisetag", "vollerTag": "Voller Tag",
    ]
    /// Android-Fahrzeugkosten-Kategorie → iOS-Fahrzeugkosten
    private static let vehicleMap = [
        "werkstatt": "Werkstatt / Reparatur", "leasing": "Leasing", "versicherung": "Versicherung",
        "tuvHu": "TÜV / HU", "steuer": "KFZ-Steuer", "reifen": "Reifen", "strom": "Strom / Laden",
        "fahrzeugwaesche": "Fahrzeugwäsche", "sonstiges": "Sonstiges",
    ]
    /// Android-Fahrzeugkosten-Kategorien, die es auf iOS nur als Reisespesen gibt
    private static let vehicleAsSpesenMap = [
        "vignetteUndMaut": "Vignette / Maut", "benzin": "Benzin", "verpflegung": "Verpflegung",
    ]
    private static let travelMap = [
        "werkstatt": "Werkstatt", "leasing": "Leasing", "vignetteMaut": "Vignette / Maut",
        "benzin": "Benzin", "strom": "Strom / Laden", "kfzSteuer": "KFZ-Steuer",
        "kfzVersicherung": "KFZ-Versicherung", "verpflegung": "Verpflegung", "sonstiges": "Sonstiges",
    ]
    /// Android: 1 = Mo … 7 = So  →  iOS: 1 = So, 2 = Mo … 7 = Sa
    nonisolated static func iosWeekday(fromAndroid d: Int) -> Int { (d % 7) + 1 }

    // ── Umwandlung ──────────────────────────────────────────────────────────
    static func convert(_ a: [String: Any]) -> [String: Any] {
        let s = (a["settings"] as? [String: Any]) ?? [:]

        let trips: [[String: Any]] = objects(a["trips"]).map { t in
            var o: [String: Any] = [
                "id": uuid(t["id"]),
                "from": string(t["from_location"]),
                "to": string(t["to_location"]),
                "date": isoOrNow(t["date"]),
                "km": double(t["km"]),
                "note": string(t["note"]),
                "art": string(t["art"]) == "privat" ? "Privat" : "Geschäftlich",
                "purpose": string(t["purpose"]),
            ]
            if t["fuel_price_per_liter"] is NSNumber { o["fuelPricePerLiter"] = double(t["fuel_price_per_liter"]) }
            if t["fuel_consumption"] is NSNumber { o["fuelConsumption"] = double(t["fuel_consumption"]) }
            if let raw = t["fuel_type_raw"] as? String { o["fuelTypeRaw"] = raw }
            if let st = iso(t["start_time"]) { o["startTime"] = st }
            if let en = iso(t["end_time"]) { o["endTime"] = en }
            return o
        }

        let meals: [[String: Any]] = objects(a["meals"]).map { m in
            [
                "id": uuid(m["id"]),
                "date": isoOrNow(m["date"]),
                "startTime": isoOrNow(m["start_time"]),
                "endTime": isoOrNow(m["end_time"]),
                "note": string(m["note"]),
                "region": regionMap[string(m["region"])] ?? "Inland",
                "breakfastAmount": double(m["breakfast_amount"]),
                "ownBreakfastAmount": double(m["own_breakfast_amount"]),
                "pauseMinutes": int(m["pause_minutes"]),
                "workedAtPlant": bool(m["worked_at_plant"]),
                "isHoliday": bool(m["is_holiday"]),
                "isTraining": bool(m["is_training"]),
                "weekendAwayOnly": bool(m["weekend_away_only"]),
                "dayType": dayTypeMap[string(m["day_type"])] ?? "Automatisch",
                "providedBreakfast": bool(m["provided_breakfast"]),
                "providedLunch": bool(m["provided_lunch"]),
                "providedDinner": bool(m["provided_dinner"]),
            ]
        }

        let hotels: [[String: Any]] = objects(a["hotels"]).map { h in
            var o: [String: Any] = [
                "id": uuid(h["id"]),
                "date": isoOrNow(h["date"]),
                "city": string(h["city"]),
                "hotelName": string(h["hotel_name"]),
                "mode": string(h["mode"]) == "actual" ? "Tatsächlicher Betrag" : "Pauschale",
                "actualCost": double(h["actual_cost"]),
                "numberOfNights": max(1, int(h["number_of_nights"], 1)),
                "breakfastIncluded": bool(h["breakfast_included"]),
                "paidByEmployer": bool(h["paid_by_employer"]),
            ]
            if let out = iso(h["check_out_date"]) { o["checkOutDate"] = out }
            return o
        }

        // Fahrzeugkosten: Kategorien ohne iOS-Pendant wandern in die Reisespesen
        var vehicleCosts: [[String: Any]] = []
        var reiseSpesen: [[String: Any]] = []
        for v in objects(a["vehicle_costs"]) {
            let cat = string(v["category"])
            var o: [String: Any] = [
                "id": uuid(v["id"]),
                "date": isoOrNow(v["date"]),
                "title": string(v["title"]),
                "amount": double(v["amount"]),
                "note": string(v["note"]),
            ]
            if let spese = vehicleAsSpesenMap[cat] {
                o["kategorie"] = spese
                reiseSpesen.append(o)
            } else {
                o["category"] = vehicleMap[cat] ?? "Sonstiges"
                if v["mileage"] is NSNumber { o["mileage"] = int(v["mileage"]) }
                vehicleCosts.append(o)
            }
        }
        for t in objects(a["travel_expenses"]) {
            reiseSpesen.append([
                "id": uuid(t["id"]),
                "date": isoOrNow(t["date"]),
                "kategorie": travelMap[string(t["category"])] ?? "Sonstiges",
                "title": string(t["title"]),
                "amount": double(t["amount"]),
                "note": string(t["note"]),
            ])
        }

        let privateExpenses: [[String: Any]] = objects(a["private_expenses"]).map { p in
            [
                "id": uuid(p["id"]),
                "date": isoOrNow(p["date"]),
                "title": string(p["title"]),
                "amount": double(p["amount"]),
                "note": string(p["note"]),
            ]
        }

        let favorites: [[String: Any]] = objects(a["favorites"]).map { f in
            [
                "id": uuid(f["id"]),
                "from": string(f["from_location"]),
                "to": string(f["to_location"]),
                "km": double(f["km"]),
            ]
        }

        let recurring: [[String: Any]] = objects(a["recurring_trips"]).map { r in
            let days = string(r["weekdays"]).split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            return [
                "id": uuid(r["id"]),
                "from": string(r["from_location"]),
                "to": string(r["to_location"]),
                "km": double(r["km"]),
                "weekdays": days.filter { (1...7).contains($0) }.map(iosWeekday(fromAndroid:)),
                "note": string(r["note"]),
                "isActive": r["is_active"] == nil ? true : bool(r["is_active"]),
            ]
        }

        // ── Einstellungen ───────────────────────────────────────────────────
        let fuelType = string(s["defaultFuelType"]).isEmpty ? "e10" : string(s["defaultFuelType"])
        func price(_ k: String) -> String? {
            guard s[k] is NSNumber else { return nil }
            return String(format: "%.2f", double(s[k])).replacingOccurrences(of: ".", with: ",")
        }
        func cons(_ k: String) -> String? {
            guard s[k] is NSNumber else { return nil }
            return String(format: "%.1f", double(s[k])).replacingOccurrences(of: ".", with: ",")
        }
        let consumptionKey: [String: String] = [
            "e5": "consumptionE5", "e10": "consumptionE10", "diesel": "consumptionDiesel",
            "elektro": "consumptionElektro", "hybrid": "consumptionHybrid",
        ]
        let mealMode = string(s["mealMode"]) == "eigeneStufen" ? "Eigene Stufen" : "Gesetzlich"

        var out: [String: Any] = [
            "version": AppBackup.currentVersion,
            "exportedAt": isoOrNow(a["exported_at"]),
            "trips": trips,
            "meals": meals,
            "hotels": hotels,
            "vehicleCosts": vehicleCosts,
            "reiseSpesen": reiseSpesen,
            "privateExpenses": privateExpenses,
            "favorites": favorites,
            "recurringTrips": recurring,
            "kmRate": double(s["kmRate"], Constants.kmRate),
            "defaultFuelConsumption": double(s[consumptionKey[fuelType] ?? "consumptionE10"], Constants.defaultFuelConsumption),
            "inlandMeal1to3": double(s["inlandMeal1to3"]),
            "inlandMeal3to6": double(s["inlandMeal3to6"]),
            "inlandMeal6plus": double(s["inlandMeal6plus"]),
            "swissMeal1to3": double(s["swissMeal1to3"]),
            "swissMeal3to6": double(s["swissMeal3to6"]),
            "swissMeal6plus": double(s["swissMeal6plus"]),
            "abroadMeal1to3": double(s["abroadMeal1to3"]),
            "abroadMeal3to6": double(s["abroadMeal3to6"]),
            "abroadMeal6plus": double(s["abroadMeal6plus"]),
            "hotelFlat": double(s["hotelFlat"], Constants.hotelFlat),
            "breakfastFlat": double(s["breakfastFlat"], Constants.breakfastFlat),
            "defaultFuelType": fuelType,
            "mealMode": mealMode,
        ]
        if let h = s["homeAddress"] as? String { out["homeAddress"] = h }
        if let v = price("fuelPriceE5") { out["defaultFuelPriceE5"] = v }
        if let v = price("fuelPriceE10") { out["defaultFuelPriceE10"] = v }
        if let v = price("fuelPriceDiesel") { out["defaultFuelPriceDiesel"] = v }
        if let v = price("fuelPriceElektro") { out["defaultFuelPriceElektro"] = v }
        if let v = price("fuelPriceHybrid") { out["defaultFuelPriceHybrid"] = v }
        if let v = cons("consumptionE5") { out["defaultConsumptionE5"] = v }
        if let v = cons("consumptionE10") { out["defaultConsumptionE10"] = v }
        if let v = cons("consumptionDiesel") { out["defaultConsumptionDiesel"] = v }
        if let v = cons("consumptionElektro") { out["defaultConsumptionElektro"] = v }
        if let v = cons("consumptionHybrid") { out["defaultConsumptionHybrid"] = v }
        for k in ["legalInlandDay", "legalInlandFullDay", "legalSwissDay", "legalSwissFullDay", "legalAbroadDay", "legalAbroadFullDay"]
        where s[k] is NSNumber {
            out[k] = double(s[k])
        }
        return out
    }
}

// MARK: - Gespeichertes Backup (lokal)
struct SavedBackupInfo: Identifiable {
    let id = UUID()
    let url: URL
    let filename: String
    let date: Date
    let fileSize: Int64

    var formattedSize: String {
        let kb = Double(fileSize) / 1024
        if kb >= 1024 { return String(format: "%.1f MB", kb / 1024) }
        return String(format: "%.0f KB", kb)
    }
}

// MARK: - BackupManager
@MainActor
class BackupManager: ObservableObject {
    @Published var isExporting = false
    @Published var isImporting = false
    @Published var lastError: String?
    @Published var lastSuccess: String?
    @Published var savedBackups: [SavedBackupInfo] = []
    @Published var isLoadingBackups = false

    // App-eigener Dokumente-Ordner (in Dateien-App sichtbar unter "Auf meinem iPhone")
    private var backupDirectory: URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let dir = docs.appendingPathComponent("Backups", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    // MARK: - Backup erstellen
    /// Liefert die fertige Backup-Datei: reines JSON, solange keine Tachofotos existieren
    /// (kein Format-Bruch für die große Mehrheit der Nutzer ohne diese Funktion), sonst ein
    /// ZIP mit `backup.json` + einer Datei je Tachofoto (Kundenwunsch: Fotos und JSON bleiben
    /// beim Verschieben der Sicherung zusammen, statt JSON unnötig durch eingebettete Fotos
    /// aufzublähen). `isZip` bestimmt die Dateiendung (siehe backupFilename).
    func createBackupData(from store: DataStore) -> (data: Data, isZip: Bool)? {
        guard let json = createBackupJSON(from: store) else { return nil }
        guard !store.odometerPhotos.isEmpty else { return (json, false) }

        var entries = [ZipArchive.Entry(name: "backup.json", data: json)]
        for photo in store.odometerPhotos {
            guard let imageData = store.odometerPhotoImage(for: photo) else { continue }
            entries.append(ZipArchive.Entry(name: "OdometerPhotos/\(photo.filename)", data: imageData))
        }
        return (ZipArchive.create(entries: entries), true)
    }

    private func createBackupJSON(from store: DataStore) -> Data? {
        let ud = UserDefaults.standard
        let backup = AppBackup(
            version: AppBackup.currentVersion,
            exportedAt: Date(),
            trips: store.trips,
            meals: store.meals,
            hotels: store.hotels,
            vehicleCosts: store.vehicleCosts,
            reiseSpesen: store.reiseSpesen,
            privateExpenses: store.privateExpenses,
            kmRate: store.kmRate,
            defaultFuelConsumption: store.defaultFuelConsumption,
            inlandMeal1to3: store.inlandMeal1to3,
            inlandMeal3to6: store.inlandMeal3to6,
            inlandMeal6plus: store.inlandMeal6plus,
            swissMeal1to3: store.swissMeal1to3,
            swissMeal3to6: store.swissMeal3to6,
            swissMeal6plus: store.swissMeal6plus,
            abroadMeal1to3: store.abroadMeal1to3,
            abroadMeal3to6: store.abroadMeal3to6,
            abroadMeal6plus: store.abroadMeal6plus,
            hotelFlat: store.hotelFlat,
            breakfastFlat: store.breakfastFlat,
            homeAddress: ud.string(forKey: "homeAddress"),
            defaultFuelType: ud.string(forKey: "defaultFuelType"),
            defaultFuelPriceE5: ud.string(forKey: "defaultFuelPrice.e5"),
            defaultFuelPriceE10: ud.string(forKey: "defaultFuelPrice.e10"),
            defaultFuelPriceDiesel: ud.string(forKey: "defaultFuelPrice.diesel"),
            defaultFuelPriceElektro: ud.string(forKey: "defaultFuelPrice.elektro"),
            defaultFuelPriceHybrid: ud.string(forKey: "defaultFuelPrice.hybrid"),
            defaultConsumptionE5: ud.string(forKey: "defaultConsumption.e5"),
            defaultConsumptionE10: ud.string(forKey: "defaultConsumption.e10"),
            defaultConsumptionDiesel: ud.string(forKey: "defaultConsumption.diesel"),
            defaultConsumptionElektro: ud.string(forKey: "defaultConsumption.elektro"),
            defaultConsumptionHybrid: ud.string(forKey: "defaultConsumption.hybrid"),
            mealMode: store.mealMode.rawValue,
            legalInlandDay: store.legalInlandDay,
            legalInlandFullDay: store.legalInlandFullDay,
            legalSwissDay: store.legalSwissDay,
            legalSwissFullDay: store.legalSwissFullDay,
            legalAbroadDay: store.legalAbroadDay,
            legalAbroadFullDay: store.legalAbroadFullDay,
            favorites: store.favorites,
            recurringTrips: store.recurringTrips,
            changeLog: store.changeLog,
            odometerPhotos: store.odometerPhotos
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = BackupDateCoding.encoding
        return try? encoder.encode(backup)
    }

    private func backupFilename(isZip: Bool = false) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd_HH-mm"
        return "Fahrtkosten_Backup_\(f.string(from: Date())).\(isZip ? "zip" : "json")"
    }

    // MARK: - Eigener Backup-Ordner (übersteht eine Löschung der App – anders als der
    // App-eigene Ordner, der mit der App zusammen verschwindet)
    private static let customFolderBookmarkKey = "autoBackupFolderBookmark"

    /// Löst den vom Nutzer gewählten Backup-Ordner auf und öffnet dafür die
    /// Security-Scope-Berechtigung – der Aufrufer muss bei einem nicht-nil Ergebnis danach
    /// `stopAccessingSecurityScopedResource()` auf der URL aufrufen (gleiches Prinzip wie bei
    /// restore(from:) weiter unten). nil, wenn kein eigener Ordner eingerichtet oder der Ordner
    /// gerade nicht erreichbar ist (z. B. gelöscht, Cloud-Anbieter abgemeldet).
    private func resolveCustomFolder() -> URL? {
        guard let bookmark = UserDefaults.standard.data(forKey: Self.customFolderBookmarkKey) else { return nil }
        var isStale = false
        guard let folder = try? URL(resolvingBookmarkData: bookmark, bookmarkDataIsStale: &isStale),
              folder.startAccessingSecurityScopedResource() else { return nil }
        if isStale, let refreshed = try? folder.bookmarkData() {
            UserDefaults.standard.set(refreshed, forKey: Self.customFolderBookmarkKey)
        }
        return folder
    }

    /// true, wenn irgendwann ein eigener Ordner eingerichtet wurde – unabhängig davon, ob er
    /// gerade erreichbar ist (für die "Entfernen"-Option in den Einstellungen).
    var isCustomBackupFolderConfigured: Bool {
        UserDefaults.standard.data(forKey: Self.customFolderBookmarkKey) != nil
    }

    /// Anzeigename des eigenen Ordners, nil wenn keiner eingerichtet oder er nicht erreichbar ist.
    var customBackupFolderName: String? {
        guard let folder = resolveCustomFolder() else { return nil }
        defer { folder.stopAccessingSecurityScopedResource() }
        return folder.lastPathComponent
    }

    /// Richtet den übergebenen, per Dokumenten-Picker gewählten Ordner als Backup-Ziel ein.
    func setCustomBackupFolder(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        guard let bookmark = try? url.bookmarkData() else {
            lastError = "Ordner konnte nicht gespeichert werden"
            return
        }
        UserDefaults.standard.set(bookmark, forKey: Self.customFolderBookmarkKey)
        lastSuccess = "Backup-Ordner „\(url.lastPathComponent)“ festgelegt"
        loadSavedBackups()
    }

    /// Setzt wieder auf den App-eigenen Ordner zurück.
    func clearCustomBackupFolder() {
        UserDefaults.standard.removeObject(forKey: Self.customFolderBookmarkKey)
        loadSavedBackups()
    }

    /// Schreibt `data` unter `filename` in den eigenen Ordner, falls eingerichtet und gerade
    /// erreichbar, sonst in den App-eigenen Ordner.
    @discardableResult
    private func writeBackupFile(_ data: Data, filename: String) -> URL? {
        if let folder = resolveCustomFolder() {
            defer { folder.stopAccessingSecurityScopedResource() }
            let url = folder.appendingPathComponent(filename)
            if (try? data.write(to: url, options: .atomic)) != nil { return url }
            // Schreiben im eigenen Ordner fehlgeschlagen (z. B. Cloud-Ordner gerade nicht
            // synchronisiert) – auf den App-eigenen Ordner zurückfallen, statt das Backup ganz
            // ausfallen zu lassen.
        }
        guard let dir = backupDirectory else { return nil }
        let url = dir.appendingPathComponent(filename)
        guard (try? data.write(to: url, options: .atomic)) != nil else { return nil }
        return url
    }

    /// Verzeichnis, aus dem "Gespeicherte Backups" liest und das beim Aufräumen alter Backups
    /// berücksichtigt wird. Der Aufrufer muss bei isCustom==true danach
    /// `stopAccessingSecurityScopedResource()` auf der URL aufrufen.
    private func listableBackupDirectory() -> (url: URL, isCustom: Bool)? {
        if let folder = resolveCustomFolder() { return (folder, true) }
        guard let dir = backupDirectory else { return nil }
        return (dir, false)
    }

    // MARK: - Lokal speichern (Dateien-App oder eigener Ordner)
    func saveLocally(from store: DataStore) {
        guard let (data, isZip) = createBackupData(from: store) else {
            lastError = "Backup konnte nicht erstellt werden"
            return
        }
        guard writeBackupFile(data, filename: backupFilename(isZip: isZip)) != nil else {
            lastError = "Speichern fehlgeschlagen"
            return
        }
        lastSuccess = customBackupFolderName.map { "Backup gespeichert in deinem Ordner „\($0)“" }
            ?? "Backup gespeichert - abrufbar in der Dateien-App unter: Auf meinem iPhone → Fahrtkosten → Backups"
        // Zählt auch für das automatische Backup als "erledigt" – sonst würde kurz nach einem
        // manuellen Backup noch zusätzlich automatisch eins angelegt.
        UserDefaults.standard.set(Date(), forKey: Self.lastAutoBackupKey)
        loadSavedBackups()
        if !retentionProtected(store: store), let (dir, isCustom) = listableBackupDirectory() {
            cleanupOldBackups(in: dir, keepCount: Self.configuredKeepCount)
            if isCustom { dir.stopAccessingSecurityScopedResource() }
        }
    }

    // MARK: - Automatisches, wiederkehrendes Backup (Dateien-App oder eigener Ordner)
    private static let lastAutoBackupKey = "lastAutoBackupDate"
    /// Tage zwischen automatischen Backups – vom Nutzer einstellbar (Einstellungen →
    /// Automatisches Backup), 0 = deaktiviert. Siehe autoBackupIntervalKey in EinstellungenView.
    static let autoBackupIntervalKey = "autoBackupIntervalDays"
    private static let defaultAutoBackupIntervalDays = 7
    /// Wie viele Backups maximal aufbewahrt werden – vom Nutzer einstellbar (Einstellungen →
    /// Anzahl aufbewahrter Backups). Ältere werden nach jedem neuen Backup automatisch gelöscht;
    /// zusätzlich über cleanupNow() sofort manuell anstoßbar. Greift NICHT, solange
    /// retentionProtected(store:) zutrifft (siehe dort) – eine feste Rolling-Window-Anzahl
    /// würde sonst nach wenigen Monaten genau die Backups löschen, die für die zehnjährige
    /// Aufbewahrungsfrist (Fahrtenbuchmodus) noch gebraucht werden.
    static let keepCountKey = "autoBackupKeepCount"
    private static let defaultKeepCount = 10
    private static var configuredKeepCount: Int {
        UserDefaults.standard.object(forKey: Self.keepCountKey) as? Int ?? Self.defaultKeepCount
    }

    /// true, wenn irgendwelche Backup-Dateien aufbewahrungspflichtig sein könnten (Fahrtenbuchmodus
    /// aktuell aktiv oder jemals genutzt – erkennbar am nicht leeren Änderungsprotokoll, das nie
    /// geleert wird). In diesem Fall darf weder die automatische noch die manuelle Anzahl-Begrenzung
    /// greifen – Backup-Dateien sind reiner, winziger Text (JSON), auch zehn Jahre wöchentlicher
    /// Backups fallen speichermäßig nicht ins Gewicht, eine automatische Löschung dagegen schon,
    /// falls sie ausgerechnet eine für eine Betriebsprüfung noch benötigte Sicherung träfe.
    private func retentionProtected(store: DataStore) -> Bool {
        store.fahrtenbuchModusEnabled || !store.changeLog.isEmpty
    }

    /// Legt beim App-Start automatisch ein Backup an, wenn das letzte (manuell oder automatisch)
    /// länger als das eingestellte Intervall her ist – ohne dass der Nutzer dafür selbst in die
    /// Einstellungen gehen muss. Landet im eigenen Ordner, falls eingerichtet (übersteht dann auch
    /// eine Löschung der App), sonst im App-eigenen Ordner der Dateien-App (nicht in iCloud) –
    /// jeweils mit denselben vollständigen Daten inklusive Änderungsprotokoll, Geräte-Signaturen
    /// und beiden TSA-Zeitstempeln (Kundenanfrage: Sicherung unabhängig von iCloud). Bewusst nur
    /// beim Öffnen der App im Vordergrund aufgerufen (siehe ContentView), nie bei einem
    /// Hintergrund-Start per Automation – dort ist das ohnehin knappe Zeitfenster schon für die
    /// GPS-Aufzeichnung reserviert.
    func runAutomaticBackupIfDue(store: DataStore) {
        let ud = UserDefaults.standard
        let intervalDays = ud.object(forKey: Self.autoBackupIntervalKey) as? Int ?? Self.defaultAutoBackupIntervalDays
        guard intervalDays > 0 else {
            AppLogger.shared.logData("Automatisches Backup übersprungen: in den Einstellungen deaktiviert")
            return
        }
        if let last = ud.object(forKey: Self.lastAutoBackupKey) as? Date {
            let remaining = Double(intervalDays) * 86400 - Date().timeIntervalSince(last)
            if remaining > 0 {
                AppLogger.shared.logData("Automatisches Backup übersprungen: noch \(Int(remaining / 3600))h bis zum nächsten fälligen Backup (letztes: \(last))")
                return
            }
        }
        guard let (data, isZip) = createBackupData(from: store) else {
            AppLogger.shared.logData("Automatisches Backup fehlgeschlagen: Backup-Daten konnten nicht erstellt werden")
            return
        }
        guard writeBackupFile(data, filename: backupFilename(isZip: isZip)) != nil else {
            AppLogger.shared.logData("Automatisches Backup fehlgeschlagen: Schreiben der Datei fehlgeschlagen" + (customBackupFolderName.map { " (eigener Ordner: \($0))" } ?? ""))
            return
        }
        ud.set(Date(), forKey: Self.lastAutoBackupKey)
        if !retentionProtected(store: store), let (dir, isCustom) = listableBackupDirectory() {
            cleanupOldBackups(in: dir, keepCount: Self.configuredKeepCount)
            if isCustom { dir.stopAccessingSecurityScopedResource() }
        }
        AppLogger.shared.logData("Automatisches Backup erstellt" + (customBackupFolderName.map { " (Ordner: \($0))" } ?? ""))
    }

    /// Löscht sofort alle bis auf die zuletzt konfigurierte Anzahl an Backups – für den Fall,
    /// dass der Nutzer die Anzahl nachträglich verringert oder einfach manuell aufräumen möchte,
    /// statt auf das nächste automatische oder manuelle Backup zu warten. Tut nichts, solange
    /// retentionProtected(store:) zutrifft (Kundenanfrage: zehnjährige Aufbewahrungsfrist,
    /// Fahrtenbuchmodus) – dafür gibt es keinen manuellen Override, das wäre bei einer
    /// gesetzlichen Aufbewahrungspflicht zu riskant für einen einzelnen Tap.
    @discardableResult
    func cleanupNow(store: DataStore) -> Int {
        guard !retentionProtected(store: store) else {
            lastSuccess = "Aufräumen deaktiviert: Fahrtenbuchmodus-Backups unterliegen der zehnjährigen Aufbewahrungsfrist und werden nicht automatisch gelöscht."
            return 0
        }
        guard let (dir, isCustom) = listableBackupDirectory() else { return 0 }
        defer { if isCustom { dir.stopAccessingSecurityScopedResource() } }
        let removed = cleanupOldBackups(in: dir, keepCount: Self.configuredKeepCount)
        loadSavedBackups()
        lastSuccess = removed > 0
            ? (removed == 1 ? "1 altes Backup gelöscht" : "\(removed) alte Backups gelöscht")
            : "Nichts zu löschen"
        return removed
    }

    // MARK: - Share Sheet (AirDrop, iCloud Drive, Google Drive, etc.)
    func backupFileURL(from store: DataStore) -> URL? {
        guard let (data, isZip) = createBackupData(from: store) else {
            lastError = "Backup konnte nicht erstellt werden"
            return nil
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(backupFilename(isZip: isZip))
        do {
            try data.write(to: url)
            return url
        } catch {
            lastError = "Datei konnte nicht erstellt werden"
            return nil
        }
    }

    // MARK: - Gespeicherte Backups laden
    func loadSavedBackups() {
        guard let (dir, isCustom) = listableBackupDirectory() else { savedBackups = []; return }
        defer { if isCustom { dir.stopAccessingSecurityScopedResource() } }
        isLoadingBackups = true
        do {
            let files = try FileManager.default.contentsOfDirectory(
                at: dir,
                includingPropertiesForKeys: [.creationDateKey, .fileSizeKey],
                options: .skipsHiddenFiles
            )
            savedBackups = files
                .filter { Self.isOwnBackupFile($0) }
                .compactMap { url -> SavedBackupInfo? in
                    let v = try? url.resourceValues(forKeys: [.creationDateKey, .fileSizeKey])
                    return SavedBackupInfo(
                        url: url,
                        filename: url.lastPathComponent,
                        date: v?.creationDate ?? Date(),
                        fileSize: Int64(v?.fileSize ?? 0)
                    )
                }
                .sorted { $0.date > $1.date }
        } catch {
            savedBackups = []
        }
        isLoadingBackups = false
    }

    /// Eigener Dateiname-Filter statt nur `.pathExtension == "json"` – wichtig, sobald der
    /// Zielordner ein vom Nutzer frei gewählter, ggf. mit anderen Dateien geteilter Ordner ist:
    /// dort sollen weder fremde JSON-Dateien beim Aufräumen gelöscht noch in der Backup-Liste
    /// angeboten werden.
    private static func isOwnBackupFile(_ url: URL) -> Bool {
        url.lastPathComponent.hasPrefix("Fahrtkosten_Backup_") && url.pathExtension == "json"
    }

    // MARK: - Backup löschen
    func deleteBackup(_ info: SavedBackupInfo) {
        let accessed = info.url.startAccessingSecurityScopedResource()
        defer { if accessed { info.url.stopAccessingSecurityScopedResource() } }
        try? FileManager.default.removeItem(at: info.url)
        loadSavedBackups()
    }

    // MARK: - Wiederherstellen
    func restore(from url: URL, into store: DataStore) -> Bool {
        do {
            _ = url.startAccessingSecurityScopedResource()
            defer { url.stopAccessingSecurityScopedResource() }
            var data = try Data(contentsOf: url)
            // ZIP-Backup (enthält Tachofotos, siehe createBackupData) statt reinem JSON –
            // am Datei-Header (ZIP-Magic "PK") erkannt, damit ältere reine JSON-Backups
            // unverändert weiter funktionieren.
            var photoFiles: [String: Data] = [:]
            if data.starts(with: [0x50, 0x4B, 0x03, 0x04]), let unzipped = ZipArchive.read(data) {
                guard let jsonData = unzipped["backup.json"] else {
                    lastError = "ZIP-Backup unvollständig: backup.json fehlt"
                    return false
                }
                data = jsonData
                photoFiles = unzipped
            }
            // Sicherung aus der Android-App (Gerätewechsel) → iOS-Format umwandeln
            var fromAndroid = false
            if let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
               AndroidBackupConverter.isAndroidBackup(root),
               let converted = try? JSONSerialization.data(withJSONObject: AndroidBackupConverter.convert(root)) {
                data = converted
                fromAndroid = true
            }
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = BackupDateCoding.decoding
            let backup = try decoder.decode(AppBackup.self, from: data)
            // Früher gelöschte Einträge bekommen neue IDs, damit der iCloud-Abgleich sie nicht
            // wieder als „gelöscht“ entfernt.
            store.trips = backup.trips.map { var e = $0; if store.isDeleted(e.id, key: "trips") { e.id = UUID() }; return e }
            store.meals = backup.meals.map { var e = $0; if store.isDeleted(e.id, key: "meals") { e.id = UUID() }; return e }
            store.hotels = backup.hotels.map { var e = $0; if store.isDeleted(e.id, key: "hotels") { e.id = UUID() }; return e }
            store.vehicleCosts = backup.vehicleCosts.map { var e = $0; if store.isDeleted(e.id, key: "vehicleCosts") { e.id = UUID() }; return e }
            store.reiseSpesen = backup.reiseSpesen.map { var e = $0; if store.isDeleted(e.id, key: "reiseSpesen") { e.id = UUID() }; return e }
            store.privateExpenses = backup.privateExpenses.map { var e = $0; if store.isDeleted(e.id, key: "privateExpenses") { e.id = UUID() }; return e }
            store.kmRate = backup.kmRate
            store.defaultFuelConsumption = backup.defaultFuelConsumption
            store.inlandMeal1to3 = backup.inlandMeal1to3
            store.inlandMeal3to6 = backup.inlandMeal3to6
            store.inlandMeal6plus = backup.inlandMeal6plus
            store.swissMeal1to3 = backup.swissMeal1to3
            store.swissMeal3to6 = backup.swissMeal3to6
            store.swissMeal6plus = backup.swissMeal6plus
            store.abroadMeal1to3 = backup.abroadMeal1to3
            store.abroadMeal3to6 = backup.abroadMeal3to6
            store.abroadMeal6plus = backup.abroadMeal6plus
            store.hotelFlat = backup.hotelFlat
            store.breakfastFlat = backup.breakfastFlat
            // Version 3: Einstellungen wiederherstellen
            let ud = UserDefaults.standard
            if let v = backup.homeAddress        { ud.set(v, forKey: "homeAddress") }
            if let v = backup.defaultFuelType    { ud.set(v, forKey: "defaultFuelType") }
            if let v = backup.defaultFuelPriceE5       { ud.set(v, forKey: "defaultFuelPrice.e5") }
            if let v = backup.defaultFuelPriceE10      { ud.set(v, forKey: "defaultFuelPrice.e10") }
            if let v = backup.defaultFuelPriceDiesel   { ud.set(v, forKey: "defaultFuelPrice.diesel") }
            if let v = backup.defaultFuelPriceElektro  { ud.set(v, forKey: "defaultFuelPrice.elektro") }
            if let v = backup.defaultFuelPriceHybrid   { ud.set(v, forKey: "defaultFuelPrice.hybrid") }
            if let v = backup.defaultConsumptionE5     { ud.set(v, forKey: "defaultConsumption.e5") }
            if let v = backup.defaultConsumptionE10    { ud.set(v, forKey: "defaultConsumption.e10") }
            if let v = backup.defaultConsumptionDiesel { ud.set(v, forKey: "defaultConsumption.diesel") }
            if let v = backup.defaultConsumptionElektro{ ud.set(v, forKey: "defaultConsumption.elektro") }
            if let v = backup.defaultConsumptionHybrid { ud.set(v, forKey: "defaultConsumption.hybrid") }
            // Version 4: Gesetzlicher Modus
            if let m = backup.mealMode.flatMap({ MealMode(rawValue: $0) }) { store.mealMode = m }
            if let v = backup.legalInlandDay     { store.legalInlandDay = v }
            if let v = backup.legalInlandFullDay { store.legalInlandFullDay = v }
            if let v = backup.legalSwissDay      { store.legalSwissDay = v }
            if let v = backup.legalSwissFullDay  { store.legalSwissFullDay = v }
            if let v = backup.legalAbroadDay     { store.legalAbroadDay = v }
            if let v = backup.legalAbroadFullDay { store.legalAbroadFullDay = v }
            // Version 5: Favoriten & Wiederkehrende Fahrten (ältere Backups enthalten sie nicht → bestehende bleiben)
            if let v = backup.favorites      { store.favorites = v }
            if let v = backup.recurringTrips { store.recurringTrips = v }
            // Version 6: Änderungsprotokoll. Bewusst direkt ersetzt statt mit dem lokalen Stand
            // zusammengeführt – wird dabei ein älteres Backup eingespielt, erkennt
            // checkForRollbackAfterRestore() das sofort, statt erst beim nächsten organischen
            // Änderungseintrag (siehe DataStore.logChange).
            if let v = backup.changeLog {
                store.changeLog = v
                store.checkForRollbackAfterRestore()
            }
            // Version 7/8: Tachofotos (ältere Backups enthalten sie nicht → bestehende bleiben).
            // Die eigentlichen Bilddateien kommen nur bei einem ZIP-Backup mit (photoFiles);
            // jedes Foto wird vor der Übernahme gegen seine gespeicherte Prüfsumme validiert,
            // ein beschädigtes oder manipuliertes Foto wird dabei stillschweigend übersprungen
            // (die Metadaten in der Hashkette bleiben davon unberührt bestehen).
            if let v = backup.odometerPhotos {
                store.odometerPhotos = v
                for photo in v {
                    guard let imageData = photoFiles["OdometerPhotos/\(photo.filename)"] else { continue }
                    guard OdometerPhotoStore.sha256Hex(imageData) == photo.sha256 else {
                        AppLogger.shared.logData("Tachofoto-Prüfsumme stimmt nicht überein, übersprungen: \(photo.filename)")
                        continue
                    }
                    OdometerPhotoStore.save(imageData, filename: photo.filename)
                }
            }
            let dateStr = backup.exportedAt.formatted(date: .abbreviated, time: .shortened)
            lastSuccess = "Backup vom \(dateStr) wiederhergestellt (\(backup.totalEntries) Einträge)"
                + (fromAndroid ? " – aus der Android-App übernommen" : "")
            return true
        } catch DecodingError.dataCorrupted(_) {
            lastError = "Ungültige Backup-Datei"
        } catch DecodingError.keyNotFound(let key, _) {
            lastError = "Backup unvollständig: '\(key.stringValue)' fehlt"
        } catch {
            lastError = "Fehler: \(error.localizedDescription)"
        }
        return false
    }

    // MARK: - Alte Backups aufräumen
    @discardableResult
    private func cleanupOldBackups(in dir: URL, keepCount: Int) -> Int {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.creationDateKey], options: .skipsHiddenFiles
        ) else { return 0 }
        let sorted = files
            .filter { Self.isOwnBackupFile($0) }
            .compactMap { url -> (URL, Date)? in
                let d = (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate
                return d.map { (url, $0) }
            }
            .sorted { $0.1 > $1.1 }
        let toRemove = sorted.dropFirst(keepCount)
        for (url, _) in toRemove {
            try? FileManager.default.removeItem(at: url)
        }
        return toRemove.count
    }

    // MARK: - Alle Einträge löschen
    /// Läuft bewusst über die einzelnen delete-Methoden statt die Arrays direkt zu leeren:
    /// Fahrten mit bestehender Änderungsprotokoll-Historie werden dadurch wie bei einer
    /// Einzellöschung storniert statt endgültig entfernt, und auch für Mahlzeiten/Hotels/etc.
    /// entsteht korrekt ein Löschungs-Eintrag im Protokoll, statt sie spurlos verschwinden zu
    /// lassen. Ein direktes Leeren der Arrays würde die gesamte Fahrtenbuch-Protokollierung
    /// umgehen, obwohl die Hash-Kette selbst unangetastet (und damit scheinbar "intakt") bliebe.
    func deleteAllEntries(in store: DataStore) {
        for trip in store.trips { store.deleteTrip(trip.id) }
        for meal in store.meals { store.deleteMeal(meal.id) }
        for hotel in store.hotels { store.deleteHotel(hotel.id) }
        for cost in store.vehicleCosts { store.deleteVehicleCost(cost.id) }
        for spese in store.reiseSpesen { store.deleteReiseSpese(spese.id) }
        for expense in store.privateExpenses { store.deletePrivateExpense(expense.id) }
    }
}

// MARK: - Datei-Import Picker
struct BackupImportPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.json], asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPick(url)
        }
    }
}

// MARK: - Ordner-Auswahl für den eigenen Backup-Zielordner
// Bewusst kein `asCopy: true` (anders als BackupImportPicker oben) – hier soll der Ordner selbst
// als dauerhafter Backup-Speicherort gemerkt werden (per Security-Scoped-Bookmark in
// BackupManager.setCustomBackupFolder), nicht sein Inhalt einmalig kopiert werden.
struct BackupFolderPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPick(url)
        }
    }
}

extension UTType {
    static let fahrtkostenBackup = UTType(importedAs: "de.fahrtkosten.backup")
}
