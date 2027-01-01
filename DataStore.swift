import Foundation
import Combine
import WidgetKit
import CryptoKit

/// Antwortformat der Frankfurter-API (https://api.frankfurter.dev/v2/rate/EUR/CHF),
/// liefert EZB-Referenzkurse: {"date":"...","base":"EUR","quote":"CHF","rate":0.925}
private struct FrankfurterRateResponse: Decodable {
    let rate: Double
}

// MARK: - Abgleich-Logik (Löschungen & Änderungen zwischen Geräten)
/// Führt die lokale Liste mit der iCloud-Liste zusammen:
/// • IDs in `deleted` bleiben gelöscht (auf allen Geräten)
/// • Einträge, die nur auf einer Seite existieren, bleiben erhalten – nichts geht ohne Löschung verloren
/// • bei gleicher ID gilt der iCloud-Stand (das andere Gerät hat zuletzt geändert)
func mergeSyncedEntries<E: Identifiable>(local: [E], remote: [E], deleted: Set<UUID>) -> [E] where E.ID == UUID {
    var result: [E] = []
    var indexByID: [UUID: Int] = [:]
    for item in local where !deleted.contains(item.id) {
        if indexByID[item.id] == nil {
            indexByID[item.id] = result.count
            result.append(item)
        }
    }
    for item in remote where !deleted.contains(item.id) {
        if let i = indexByID[item.id] {
            result[i] = item
        } else {
            indexByID[item.id] = result.count
            result.append(item)
        }
    }
    return result
}

class DataStore: ObservableObject {

    /// Erkennt, ob der Code gerade unter XCTest läuft – unterdrückt echte Netzwerkaufrufe
    /// (RFC-3161-Zeitstempel) in Unit-Tests, damit sie deterministisch bleiben und den
    /// kostenlosen öffentlichen Dienst nicht unnötig belasten.
    static let isRunningUnitTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    // MARK: - Storage
    private let icloud = NSUbiquitousKeyValueStore.default
    // App Group UserDefaults – geteilt mit Widget Extension
    private let local: UserDefaults = {
        UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten") ?? .standard
    }()
    /// Nur true wenn der Nutzer Pro ist – dann wird iCloud KV Store aktiv genutzt
    private(set) var isSyncEnabled = false

    // MARK: - Data (gespeichert in iCloud + lokalem UserDefaults als Backup)
    @Published var trips:           [Trip]           = [] { didSet { save(trips, old: oldValue, key: "trips") } }
    @Published var meals:           [MealEntry]      = [] { didSet { save(meals, old: oldValue, key: "meals") } }
    @Published var hotels:          [HotelEntry]     = [] { didSet { save(hotels, old: oldValue, key: "hotels") } }
    @Published var vehicleCosts:    [VehicleCost]    = [] { didSet { save(vehicleCosts, old: oldValue, key: "vehicleCosts") } }
    @Published var reiseSpesen:     [ReiseSpese]     = [] { didSet { save(reiseSpesen, old: oldValue, key: "reiseSpesen") } }
    @Published var privateExpenses: [PrivateExpense] = [] { didSet { save(privateExpenses, old: oldValue, key: "privateExpenses") } }
    @Published var favorites:       [FavoriteTrip]   = [] { didSet { saveFavorites() } }
    @Published var recurringTrips:  [RecurringTrip]  = [] { didSet { saveRecurringTrips() } }
    /// Tachofotos (Fahrtenbuchmodus) – bewusst NICHT über den iCloud-KV-Store synchronisiert
    /// wie favorites/recurringTrips: NSUbiquitousKeyValueStore ist auf 1 MB begrenzt, die
    /// eingebetteten Fotos würden dieses Limit sofort sprengen. Mehrgeräte-Abgleich läuft für
    /// Tachofotos nur über Backups (siehe AppBackup), nicht live.
    @Published var odometerPhotos:  [OdometerPhoto]  = [] { didSet { saveOdometerPhotos() } }
    /// Unveränderliches Änderungsprotokoll (Fahrtenbuchmodus) – nur Anhängen, nie Bearbeiten/Löschen.
    /// Liegt in einer eigenen Datei (siehe ChangeLogStore), nicht in den UserDefaults. Bewusst
    /// NICHT über iCloud abgeglichen: Der KV-Store fasst insgesamt nur 1 MB, das Protokoll allein
    /// sprengt das und blockierte damit den Abgleich aller anderen Listen (Analyse 2026-12-31).
    @Published var changeLog: [ChangeLogEntry] = [] { didSet { saveChangeLog() } }
    private var changeLogLoaded = false
    private var suppressChangeLogSave = false
    /// Hinweis an den Nutzer, wenn Daten nicht sicher gespeichert werden (siehe ContentView).
    @Published var storageWarning: String?
    private var storageWarningShown = false
    private var savedSizes: [String: Int] = [:]
    /// IDs gelöschter Favoriten / Wiederkehrender Fahrten – damit ein Löschen auf einem
    /// Gerät beim iCloud-Abgleich auf den anderen nicht wieder zurückkommt.
    private var deletedFavoriteIDs      = Set<UUID>()
    private var deletedRecurringTripIDs = Set<UUID>()
    /// Pro Liste (trips, meals, …): IDs gelöschter Einträge. Wächst nur, wird nie zurückgenommen –
    /// wiederhergestellte Einträge bekommen deshalb neue IDs (siehe BackupManager.restore).
    private var deletedIDs: [String: Set<UUID>] = [:]
    private static let syncedListKeys = ["trips", "meals", "hotels", "vehicleCosts", "reiseSpesen", "privateExpenses"]
    private static func deletedKey(_ key: String) -> String { "deleted.\(key)" }

    // MARK: - Einstellungen (lokal in UserDefaults)
    @Published var kmRate: Double { didSet { local.set(kmRate, forKey: "kmRate") } }
    @Published var defaultFuelConsumption: Double { didSet { local.set(defaultFuelConsumption, forKey: "defaultFuelConsumption") } }

    @Published var inlandMeal1to3:  Double { didSet { local.set(inlandMeal1to3,  forKey: "inlandMeal1to3") } }
    @Published var inlandMeal3to6:  Double { didSet { local.set(inlandMeal3to6,  forKey: "inlandMeal3to6") } }
    @Published var inlandMeal6plus: Double { didSet { local.set(inlandMeal6plus, forKey: "inlandMeal6plus") } }
    @Published var swissMeal1to3:   Double { didSet { local.set(swissMeal1to3,   forKey: "swissMeal1to3") } }
    @Published var swissMeal3to6:   Double { didSet { local.set(swissMeal3to6,   forKey: "swissMeal3to6") } }
    @Published var swissMeal6plus:  Double { didSet { local.set(swissMeal6plus,  forKey: "swissMeal6plus") } }
    @Published var abroadMeal1to3:  Double { didSet { local.set(abroadMeal1to3,  forKey: "abroadMeal1to3") } }
    @Published var abroadMeal3to6:  Double { didSet { local.set(abroadMeal3to6,  forKey: "abroadMeal3to6") } }
    @Published var abroadMeal6plus: Double { didSet { local.set(abroadMeal6plus, forKey: "abroadMeal6plus") } }
    @Published var hotelFlat:       Double { didSet { local.set(hotelFlat,       forKey: "hotelFlat") } }
    @Published var breakfastFlat:   Double { didSet { local.set(breakfastFlat,   forKey: "breakfastFlat") } }
    @Published var monteurszulageInland:  Double { didSet { local.set(monteurszulageInland,  forKey: "monteurszulageInland") } }
    @Published var monteurszulageSchweiz: Double { didSet { local.set(monteurszulageSchweiz, forKey: "monteurszulageSchweiz") } }
    @Published var monteurszulageAusland: Double { didSet { local.set(monteurszulageAusland, forKey: "monteurszulageAusland") } }
    @Published var werkOrt: String { didSet { local.set(werkOrt, forKey: "werkOrt") } }
    /// Wechselkurs 1 EUR = eurChfRate CHF (offizielle Notierungsrichtung), da Verpflegung
    /// und Monteurszulage in der Schweiz in CHF ausgezahlt werden, alle Summen/Erstattungen
    /// aber in € geführt werden. Wird automatisch alle 14 Tage aktualisiert (Frankfurter-API,
    /// EZB-Referenzkurse) – siehe refreshEurChfRateIfNeeded().
    @Published var eurChfRate: Double { didSet { local.set(eurChfRate, forKey: "eurChfRate") } }
    @Published var chfRateUpdatedAt: Date? {
        didSet { local.set(chfRateUpdatedAt?.timeIntervalSince1970, forKey: "chfRateUpdatedAt") }
    }
    /// Wochenend-/Feiertagszulage pauschal pro Tag: Inland (€) + Schweiz (CHF) = "Europa"-Tarif,
    /// Ausland (€) = "Übrige Gebiete"-Tarif.
    @Published var wochenendzulageInland:  Double { didSet { local.set(wochenendzulageInland,  forKey: "wochenendzulageInland") } }
    @Published var wochenendzulageSchweiz: Double { didSet { local.set(wochenendzulageSchweiz, forKey: "wochenendzulageSchweiz") } }
    @Published var wochenendzulageAusland: Double { didSet { local.set(wochenendzulageAusland, forKey: "wochenendzulageAusland") } }

    // MARK: - Verpflegungsmodus (v1.18)
    @Published var mealMode: MealMode {
        didSet { local.set(mealMode.rawValue, forKey: "mealMode") }
    }
    @Published var allowanceForTripsOnly: Bool {
        didSet { local.set(allowanceForTripsOnly, forKey: "allowanceForTripsOnly") }
    }
    @Published var monteurszulageEnabled: Bool {
        didSet { local.set(monteurszulageEnabled, forKey: "monteurszulageEnabled") }
    }
    @Published var wochenendzulageEnabled: Bool {
        didSet { local.set(wochenendzulageEnabled, forKey: "wochenendzulageEnabled") }
    }
    /// Fahrtenbuchmodus: Kilometerstand-Felder, Abwesenheitszeit als durchgehende Spanne statt
    /// Summe der Einzelzeiten, und unveränderliches Änderungsprotokoll für alle Eintragsarten.
    @Published var fahrtenbuchModusEnabled: Bool {
        didSet { local.set(fahrtenbuchModusEnabled, forKey: "fahrtenbuchModusEnabled") }
    }
    // Gesetzliche Tagessätze Inland (€)
    @Published var legalInlandDay:     Double { didSet { local.set(legalInlandDay,     forKey: "legalInlandDay") } }
    @Published var legalInlandFullDay: Double { didSet { local.set(legalInlandFullDay, forKey: "legalInlandFullDay") } }
    // Gesetzliche Tagessätze Schweiz (CHF)
    @Published var legalSwissDay:     Double { didSet { local.set(legalSwissDay,     forKey: "legalSwissDay") } }
    @Published var legalSwissFullDay: Double { didSet { local.set(legalSwissFullDay, forKey: "legalSwissFullDay") } }
    // Gesetzliche Tagessätze Ausland (€) – aus BMF-Tabelle
    @Published var legalAbroadDay:     Double { didSet { local.set(legalAbroadDay,     forKey: "legalAbroadDay") } }
    @Published var legalAbroadFullDay: Double { didSet { local.set(legalAbroadFullDay, forKey: "legalAbroadFullDay") } }
    @Published var abroadCountryName:  String { didSet { local.set(abroadCountryName,  forKey: "abroadCountryName") } }

    // MARK: - Profil
    @Published var profilName:       String { didSet { local.set(profilName,       forKey: "profilName") } }
    @Published var profilAdresse:    String { didSet { local.set(profilAdresse,    forKey: "profilAdresse") } }
    @Published var profilKennzeichen: String { didSet { local.set(profilKennzeichen, forKey: "profilKennzeichen") } }

    // MARK: - Init
    init() {
        // Einstellungen laden
        kmRate                 = local.double(forKey: "kmRate").ifZero(Constants.kmRate)
        defaultFuelConsumption = local.double(forKey: "defaultFuelConsumption").ifZero(Constants.defaultFuelConsumption)
        inlandMeal1to3  = local.double(forKey: "inlandMeal1to3").ifZeroAllowed(Constants.inlandMeal1to3)
        inlandMeal3to6  = local.double(forKey: "inlandMeal3to6").ifZero(Constants.inlandMeal3to6)
        inlandMeal6plus = local.double(forKey: "inlandMeal6plus").ifZero(Constants.inlandMeal6plus)
        swissMeal1to3   = local.double(forKey: "swissMeal1to3").ifZeroAllowed(Constants.swissMeal1to3)
        swissMeal3to6   = local.double(forKey: "swissMeal3to6").ifZero(Constants.swissMeal3to6)
        swissMeal6plus  = local.double(forKey: "swissMeal6plus").ifZero(Constants.swissMeal6plus)
        abroadMeal1to3  = local.double(forKey: "abroadMeal1to3").ifZeroAllowed(Constants.abroadMeal1to3)
        abroadMeal3to6  = local.double(forKey: "abroadMeal3to6").ifZero(Constants.abroadMeal3to6)
        abroadMeal6plus = local.double(forKey: "abroadMeal6plus").ifZero(Constants.abroadMeal6plus)
        hotelFlat       = local.double(forKey: "hotelFlat").ifZero(Constants.hotelFlat)
        breakfastFlat   = local.double(forKey: "breakfastFlat").ifZero(Constants.breakfastFlat)
        monteurszulageInland  = local.double(forKey: "monteurszulageInland").ifZeroAllowed(Constants.monteurszulageInland)
        monteurszulageSchweiz = local.double(forKey: "monteurszulageSchweiz").ifZeroAllowed(Constants.monteurszulageSchweiz)
        monteurszulageAusland = local.double(forKey: "monteurszulageAusland").ifZeroAllowed(Constants.monteurszulageAusland)
        werkOrt = local.string(forKey: "werkOrt") ?? Constants.werkOrt
        eurChfRate = local.double(forKey: "eurChfRate").ifZero(Constants.eurChfRate)
        if let ts = local.object(forKey: "chfRateUpdatedAt") as? Double {
            chfRateUpdatedAt = Date(timeIntervalSince1970: ts)
        } else {
            chfRateUpdatedAt = nil
        }
        wochenendzulageInland  = local.double(forKey: "wochenendzulageInland").ifZeroAllowed(Constants.wochenendzulageInland)
        wochenendzulageSchweiz = local.double(forKey: "wochenendzulageSchweiz").ifZeroAllowed(Constants.wochenendzulageSchweiz)
        wochenendzulageAusland = local.double(forKey: "wochenendzulageAusland").ifZeroAllowed(Constants.wochenendzulageAusland)
        profilName        = local.string(forKey: "profilName")        ?? ""
        profilAdresse     = local.string(forKey: "profilAdresse")     ?? ""
        profilKennzeichen = local.string(forKey: "profilKennzeichen") ?? ""
        // v1.18 – Gesetzlicher Modus
        mealMode = MealMode(rawValue: local.string(forKey: "mealMode") ?? "") ?? .gesetzlich
        allowanceForTripsOnly = local.object(forKey: "allowanceForTripsOnly") as? Bool ?? true
        monteurszulageEnabled   = local.object(forKey: "monteurszulageEnabled")   as? Bool ?? true
        wochenendzulageEnabled  = local.object(forKey: "wochenendzulageEnabled")  as? Bool ?? true
        fahrtenbuchModusEnabled = local.object(forKey: "fahrtenbuchModusEnabled") as? Bool ?? false
        legalInlandDay     = local.double(forKey: "legalInlandDay").ifZero(14.0)
        legalInlandFullDay = local.double(forKey: "legalInlandFullDay").ifZero(28.0)
        legalSwissDay      = local.double(forKey: "legalSwissDay").ifZero(47.0)
        legalSwissFullDay  = local.double(forKey: "legalSwissFullDay").ifZero(70.0)
        legalAbroadDay     = local.double(forKey: "legalAbroadDay").ifZeroAllowed(BmfAuslandData.fallbackDay)
        legalAbroadFullDay = local.double(forKey: "legalAbroadFullDay").ifZeroAllowed(BmfAuslandData.fallbackFullDay)
        abroadCountryName  = local.string(forKey: "abroadCountryName") ?? BmfAuslandData.fallbackName
        migrateBmfAuslandSaetze()

        // SCHRITT 1: Migration einmalig ausführen (Standard → App Group)
        migrateFromStandardToAppGroup()

        // SCHRITT 2: Sofort lokale Daten laden (UserDefaults – immer verfügbar)
        loadFromLocal()
        favorites      = loadLocal(key: "favorites")      ?? []
        recurringTrips = loadLocal(key: "recurringTrips") ?? []
        odometerPhotos = loadLocal(key: "odometerPhotos") ?? []
        for key in Self.syncedListKeys {
            deletedIDs[key] = Set(loadLocal(key: Self.deletedKey(key)) ?? [UUID]())
        }
        deletedFavoriteIDs      = Set(loadLocal(key: Self.deletedFavoritesKey)      ?? [UUID]())
        deletedRecurringTripIDs = Set(loadLocal(key: Self.deletedRecurringTripsKey) ?? [UUID]())
        
        // TEMPORÄR DEBUG
        let ag = UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten")
        AppLogger.shared.logData("App Group nil: \(ag == nil)")
        AppLogger.shared.logData("App Group ID: \(ag?.description ?? "NIL")")
        // ENDE DEBUG

        // SCHRITT 3: iCloud starten
        icloud.synchronize()

        // SCHRITT 4: Observer für externe iCloud-Änderungen (anderes Gerät)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(icloudDidChange(_:)),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: icloud
        )

        // SCHRITT 5: iCloud-Daten verzögert zusammenführen (nach synchronize)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.mergeFromiCloud()
        }

        // SCHRITT 6: EUR/CHF-Kurs bei Bedarf aktualisieren (alle 14 Tage)
        Task { @MainActor [weak self] in
            await self?.refreshEurChfRateIfNeeded()
        }

        // Nur für Demo-/Promo-Aufnahmen (UI-Test-Launch-Argument), keine Auswirkung auf echte Nutzung.
        if ProcessInfo.processInfo.arguments.contains("-demoSeed") && trips.isEmpty {
            seedDemoData()
        }
        // Nur für Fahrtenbuchmodus-Screenshots/Musterexport (UI-Test-Launch-Argument).
        if ProcessInfo.processInfo.arguments.contains("-fahrtenbuchDemo") && trips.isEmpty {
            seedFahrtenbuchDemoData()
        }
    }

    /// Füllt die App mit mehrmonatigen, plausiblen Fahrtenbuch-Demodaten (Kilometerstände,
    /// Geschäftlich/Privat-Mix) für Screenshots und einen Musterexport. Nur über das
    /// Launch-Argument `-fahrtenbuchDemo` aktiv (siehe FahrtkostenUITests), läuft nie in der
    /// regulär installierten App. Nutzt addTrip()/addMeal(), damit das Änderungsprotokoll
    /// (Fahrtenbuchmodus) direkt "Angelegt"-Einträge für jede Fahrt enthält.
    private func seedFahrtenbuchDemoData() {
        UserDefaults.standard.set(true, forKey: "kmRateHinweis2026Gezeigt")
        fahrtenbuchModusEnabled = true
        let cal = Calendar(identifier: .gregorian)
        func d(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? Date()
        }
        var odo = 45000.0
        func trip(_ from: String, _ to: String, _ km: Double, art: TripArt,
                   date day: Date, start: Date, end: Date, purpose: String) {
            let t = Trip(from: from, to: to, date: day, km: km, art: art,
                         startTime: start, endTime: end, purpose: purpose,
                         odometerStart: odo, odometerEnd: odo + km)
            odo += km
            addTrip(t)
        }
        // September
        trip("Rathausplatz 1, 70173 Stuttgart", "Industriestraße 22, 73033 Göppingen", 48.0, art: .geschaeftlich,
             date: d(2026, 9, 15, 8), start: d(2026, 9, 15, 8), end: d(2026, 9, 15, 8, 55), purpose: "Kundentermin")
        trip("Industriestraße 22, 73033 Göppingen", "Rathausplatz 1, 70173 Stuttgart", 48.0, art: .geschaeftlich,
             date: d(2026, 9, 15, 16), start: d(2026, 9, 15, 16), end: d(2026, 9, 15, 16, 50), purpose: "Kundentermin")
        trip("Rathausplatz 1, 70173 Stuttgart", "Globus Markthalle, 70173 Stuttgart", 12.0, art: .privat,
             date: d(2026, 9, 28, 10), start: d(2026, 9, 28, 10), end: d(2026, 9, 28, 10, 20), purpose: "")
        // Oktober
        trip("Rathausplatz 1, 70173 Stuttgart", "Hauptstraße 5, 86150 Augsburg", 112.0, art: .geschaeftlich,
             date: d(2026, 10, 5, 7), start: d(2026, 10, 5, 7), end: d(2026, 10, 5, 8, 35), purpose: "Montageeinsatz")
        trip("Hauptstraße 5, 86150 Augsburg", "Rathausplatz 1, 70173 Stuttgart", 112.0, art: .geschaeftlich,
             date: d(2026, 10, 5, 17), start: d(2026, 10, 5, 17), end: d(2026, 10, 5, 18, 30), purpose: "Montageeinsatz")
        trip("Rathausplatz 1, 70173 Stuttgart", "Werksgelände, 71332 Waiblingen", 22.0, art: .geschaeftlich,
             date: d(2026, 10, 20, 9), start: d(2026, 10, 20, 9), end: d(2026, 10, 20, 9, 25), purpose: "Abnahme")
        // November
        trip("Rathausplatz 1, 70173 Stuttgart", "Messe, 70629 Stuttgart", 18.0, art: .geschaeftlich,
             date: d(2026, 11, 3, 8), start: d(2026, 11, 3, 8), end: d(2026, 11, 3, 8, 30), purpose: "Fachmesse")
        trip("Messe, 70629 Stuttgart", "Rathausplatz 1, 70173 Stuttgart", 18.0, art: .geschaeftlich,
             date: d(2026, 11, 3, 17), start: d(2026, 11, 3, 17), end: d(2026, 11, 3, 17, 30), purpose: "Fachmesse")
        trip("Rathausplatz 1, 70173 Stuttgart", "Flughafen Stuttgart, 70629 Stuttgart", 15.0, art: .privat,
             date: d(2026, 11, 12, 6), start: d(2026, 11, 12, 6), end: d(2026, 11, 12, 6, 20), purpose: "")

        addMeal(MealEntry(date: d(2026, 9, 15, 8), startTime: d(2026, 9, 15, 8), endTime: d(2026, 9, 15, 16, 50),
                           note: "Kundentermin Göppingen", region: .inland))
        addMeal(MealEntry(date: d(2026, 10, 5, 7), startTime: d(2026, 10, 5, 7), endTime: d(2026, 10, 5, 18, 30),
                           note: "Montageeinsatz Augsburg", region: .inland))
    }

    /// Füllt die App mit plausiblen Demo-Daten für Screenshots/Videos. Wird ausschließlich über
    /// das Launch-Argument `-demoSeed` aktiviert (siehe FahrtkostenUITests) und läuft nie in der
    /// regulär installierten App.
    private func seedDemoData() {
        UserDefaults.standard.set(true, forKey: "kmRateHinweis2026Gezeigt")
        let cal = Calendar.current
        func day(_ offset: Int, hour: Int, minute: Int) -> Date {
            let base = cal.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
        }
        trips = [
            Trip(from: "Musterstraße 12, 80331 München", to: "Werksstraße 4, 86150 Augsburg",
                 date: day(4, hour: 8, minute: 15), km: 68.4, note: "Kundentermin",
                 startTime: day(4, hour: 8, minute: 15), endTime: day(4, hour: 9, minute: 5),
                 purpose: "Besprechung"),
            Trip(from: "Werksstraße 4, 86150 Augsburg", to: "Musterstraße 12, 80331 München",
                 date: day(4, hour: 16, minute: 30), km: 68.4, note: "Rückfahrt",
                 startTime: day(4, hour: 16, minute: 30), endTime: day(4, hour: 17, minute: 20),
                 purpose: "Besprechung"),
            Trip(from: "Musterstraße 12, 80331 München", to: "Industriepark 9, 89073 Ulm",
                 date: day(2, hour: 7, minute: 45), km: 142.0, note: "Montageeinsatz",
                 startTime: day(2, hour: 7, minute: 45), endTime: day(2, hour: 9, minute: 10),
                 purpose: "Montage"),
            Trip(from: "Industriepark 9, 89073 Ulm", to: "Musterstraße 12, 80331 München",
                 date: day(2, hour: 18, minute: 0), km: 142.0, note: "Rückfahrt",
                 startTime: day(2, hour: 18, minute: 0), endTime: day(2, hour: 19, minute: 25),
                 purpose: "Montage"),
        ]
        meals = [
            MealEntry(date: day(4, hour: 8, minute: 15), startTime: day(4, hour: 8, minute: 15),
                      endTime: day(4, hour: 17, minute: 20), note: "Kundentermin Augsburg",
                      region: .inland),
            MealEntry(date: day(2, hour: 7, minute: 45), startTime: day(2, hour: 7, minute: 45),
                      endTime: day(2, hour: 19, minute: 25), note: "Montageeinsatz Ulm",
                      region: .inland),
        ]
    }

    // MARK: - EUR/CHF-Wechselkurs (automatisch alle 14 Tage, Frankfurter-API/EZB)
    private static let chfRateMaxAge: TimeInterval = 14 * 24 * 60 * 60

    /// Lädt bei Bedarf den aktuellen EUR→CHF-Referenzkurs nach – nur wenn seit dem letzten
    /// erfolgreichen Abruf mindestens 14 Tage vergangen sind (oder noch nie abgerufen wurde).
    /// Schlägt der Abruf fehl (z. B. kein Internet), bleibt der bisherige Kurs unverändert und
    /// wird beim nächsten App-Start erneut versucht.
    func refreshEurChfRateIfNeeded(force: Bool = false) async {
        if !force, let last = chfRateUpdatedAt, Date().timeIntervalSince(last) < Self.chfRateMaxAge {
            return
        }
        guard let url = URL(string: "https://api.frankfurter.dev/v2/rate/EUR/CHF") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(FrankfurterRateResponse.self, from: data)
            guard decoded.rate > 0 else { return }
            eurChfRate = decoded.rate
            chfRateUpdatedAt = Date()
            AppLogger.shared.log("EUR/CHF-Kurs aktualisiert: 1 EUR = \(decoded.rate) CHF", level: .store)
        } catch {
            AppLogger.shared.logError("EUR/CHF-Kurs konnte nicht aktualisiert werden: \(error.localizedDescription)")
        }
    }

    // MARK: - Korrektur der BMF-Auslandssätze 2026 (einmalig)
    /// Die Tabelle enthielt für Luxemburg (und damit den Fallback), Genf und Weißrussland falsche Werte.
    /// Wer eines dieser Länder gewählt und den Satz nicht selbst geändert hat, bekommt den richtigen Wert.
    private func migrateBmfAuslandSaetze() {
        let key = "bmf2026_auslandssaetze_korrigiert_v1"
        guard !local.bool(forKey: key) else { return }
        defer { local.set(true, forKey: key) }
        let korrekturen: [(name: String, alt: (Double, Double), neu: (Double, Double))] = [
            ("Luxemburg (Fallback)", (31, 47), (42, 63)),
            ("Luxemburg",            (31, 47), (42, 63)),
            ("Schweiz – Genf",       (44, 70), (47, 70)),
            ("Weißrussland",         (13, 20), (14, 21)),
        ]
        for k in korrekturen where abroadCountryName == k.name
            && legalAbroadDay == k.alt.0 && legalAbroadFullDay == k.alt.1 {
            legalAbroadDay = k.neu.0
            legalAbroadFullDay = k.neu.1
        }
    }

    // MARK: - Migration: UserDefaults.standard → App Group (einmalig)
    private func migrateFromStandardToAppGroup() {
        let migrationKey = "appgroup_migration_done_v1"
        let standard = UserDefaults.standard

        // Bereits migriert?
        guard !local.bool(forKey: migrationKey) else { return }

        // Nur migrieren wenn App Group leer aber Standard noch Daten hat
        let keys = ["trips", "meals", "hotels", "vehicleCosts", "reiseSpesen", "privateExpenses"]
        var migrated = 0
        for key in keys {
            if local.data(forKey: key) == nil,
               let data = standard.data(forKey: key) {
                local.set(data, forKey: key)
                // Auch gleich in iCloud
                icloud.set(data, forKey: key)
                migrated += 1
            }
        }

        // Einstellungen migrieren
        let settingsKeys = ["kmRate", "defaultFuelConsumption", "inlandMeal1to3",
                           "inlandMeal3to6", "inlandMeal6plus", "swissMeal1to3",
                           "swissMeal3to6", "swissMeal6plus", "abroadMeal1to3",
                           "abroadMeal3to6", "abroadMeal6plus", "hotelFlat", "breakfastFlat"]
        for key in settingsKeys {
            if local.object(forKey: key) == nil,
               let val = standard.object(forKey: key) {
                local.set(val, forKey: key)
            }
        }

        if migrated > 0 {
            icloud.synchronize()
            WidgetCenter.shared.reloadAllTimelines()
            AppLogger.shared.logData("Migration Standard→AppGroup: \(migrated) Datensätze übertragen")
        }

        local.set(true, forKey: migrationKey)
    }

    // MARK: - Watch-Fahrt übernehmen (vom WatchSessionManager aufgerufen)
    /// Lädt auch das Änderungsprotokoll neu: Kurzbefehl/CarPlay/Watch/GPS-light/iBeacon
    /// hängen bei aktivem Fahrtenbuchmodus über FahrtenbuchChainAppender bereits eigenständig
    /// Protokolleinträge direkt an den App-Group-Speicher an (diese Prozesse haben oft keine
    /// laufende DataStore-Instanz). Ohne diesen Reload bliebe der in-memory-Stand von
    /// `changeLog` bis zum nächsten Kaltstart der App hinter dem tatsächlich gespeicherten
    /// Stand zurück.
    func reloadFromWatch() {
        if let fresh: [Trip] = loadLocal(key: "trips") {
            trips = fresh
        }
        reloadChangeLog()
        AppLogger.shared.logData("Watch-Fahrt importiert: \(trips.count) Fahrten gesamt")
    }

    /// Übernimmt neue Einträge aus der Datei. Einträge, die nur im Speicher stehen (z. B. nach
    /// einem fehlgeschlagenen Schreibvorgang), bleiben erhalten und werden erneut gespeichert.
    private func reloadChangeLog() {
        guard let stored = ChangeLogStore.load() else { return }
        changeLogLoaded = true
        let storedIDs = Set(stored.map(\.id))
        let unsaved = changeLog.filter { !storedIDs.contains($0.id) }
        if unsaved.isEmpty {
            guard stored.count != changeLog.count else { return }
            suppressChangeLogSave = true
            changeLog = stored
            suppressChangeLogSave = false
        } else {
            changeLog = stored + unsaved
        }
    }

    private func saveChangeLog() {
        guard !suppressChangeLogSave else { return }
        guard changeLogLoaded, ChangeLogStore.save(changeLog) else {
            warnAboutStorage("Das Änderungsprotokoll konnte nicht gespeichert werden. Bitte beende die App nicht und erstelle unter Einstellungen → Backup sofort eine Sicherung.")
            return
        }
    }

    private func warnAboutStorage(_ text: String) {
        AppLogger.shared.logError("Speicherwarnung: \(text)")
        guard !storageWarningShown else { return }   // einmal pro App-Start genügt
        storageWarningShown = true
        DispatchQueue.main.async { self.storageWarning = text }
    }

    /// iOS verwirft UserDefaults oberhalb von 4 MB beim nächsten Start stillschweigend. Rechtzeitig
    /// vorher warnen, statt neue Einträge zu verlieren.
    static let localCapacityWarning = 3_500_000
    private func checkLocalCapacity(key: String, size: Int) {
        savedSizes[key] = size
        let idBytes = deletedIDs.values.reduce(0) { $0 + $1.count * 39 }
        let total = savedSizes.values.reduce(0, +) + idBytes
        guard total > Self.localCapacityWarning else { return }
        warnAboutStorage("Der Speicher für deine Einträge ist fast voll (\(total / 1024) von 4096 KB). Bitte erstelle unter Einstellungen → Backup eine Sicherung und melde dich über das Feedback in der App.")
    }

    // MARK: - Lokale UserDefaults laden (sofort, kein Warten)
    private func loadFromLocal() {
        trips           = loadLocal(key: "trips")           ?? []
        hotels          = loadLocal(key: "hotels")          ?? []
        vehicleCosts    = loadLocal(key: "vehicleCosts")    ?? []
        reiseSpesen     = loadLocal(key: "reiseSpesen")     ?? []
        privateExpenses = loadLocal(key: "privateExpenses") ?? []
        reloadChangeLog()

        let rawMeals: [MealEntry] = loadLocal(key: "meals") ?? []
        if rawMeals.contains(where: { $0.breakfastAmount < 0 }) {
            meals = rawMeals.map { var e = $0; if e.breakfastAmount < 0 { e.breakfastAmount = 0 }; return e }
        } else {
            meals = rawMeals
        }
        AppLogger.shared.logData("Lokale Daten geladen: \(trips.count) Fahrten")
    }

    // MARK: - iCloud-Daten zusammenführen (nach 2 Sek. beim Start, nur wenn Pro)
    private func mergeFromiCloud() {
        guard isSyncEnabled else { return }
        icloud.synchronize()
        retireCloudChangeLog()
        for key in Self.syncedListKeys { mergeList(key) }
        mergeFavoritesFromiCloud()
        mergeRecurringTripsFromiCloud()

        AppLogger.shared.logData("iCloud-Merge abgeschlossen: \(trips.count) Fahrten, gelöscht vermerkt: \(deletedIDs["trips"]?.count ?? 0)")
    }

    /// Frühere Versionen legten das Änderungsprotokoll in iCloud ab. Den dort liegenden Stand ein
    /// letztes Mal übernehmen und dann entfernen, damit das 1-MB-Kontingent wieder für die
    /// eigentlichen Einträge reicht.
    private func retireCloudChangeLog() {
        let key = "changeLog"
        let hasData = icloud.object(forKey: key) != nil
        guard hasData || icloud.object(forKey: Self.deletedKey(key)) != nil, changeLogLoaded else { return }
        if let remote: [ChangeLogEntry] = loadiCloud(key: key) {
            let known = Set(changeLog.map(\.id))
            let deleted = Set(loadLocal(key: Self.deletedKey(key)) ?? [UUID]())
            let missing = remote.filter { !known.contains($0.id) && !deleted.contains($0.id) }
            if !missing.isEmpty { changeLog.append(contentsOf: missing) }
        }
        icloud.removeObject(forKey: key)
        icloud.removeObject(forKey: Self.deletedKey(key))
        AppLogger.shared.logData("iCloud: Änderungsprotokoll aus dem Abgleich entfernt (bleibt auf dem Gerät und im Backup)")
    }

    /// Gleicht eine der sechs Hauptlisten mit iCloud ab (neue Einträge, Änderungen und Löschungen).
    private func mergeList(_ key: String) {
        switch key {
        case "trips":           if let m = syncedList(trips,           key: key) { trips           = m }
        case "meals":           if let m = syncedList(meals,           key: key) { meals           = m }
        case "hotels":          if let m = syncedList(hotels,          key: key) { hotels          = m }
        case "vehicleCosts":    if let m = syncedList(vehicleCosts,    key: key) { vehicleCosts    = m }
        case "reiseSpesen":     if let m = syncedList(reiseSpesen,     key: key) { reiseSpesen     = m }
        case "privateExpenses": if let m = syncedList(privateExpenses, key: key) { privateExpenses = m }
        default: break
        }
    }

    /// Gibt die neue lokale Liste zurück, falls sie sich durch den Abgleich ändert (das Setzen
    /// speichert und pusht dann). Ändert sich lokal nichts, wird bei Bedarf nur iCloud aktualisiert.
    private func syncedList<E: Identifiable & Codable>(_ list: [E], key: String) -> [E]? where E.ID == UUID {
        absorbRemoteDeletions(key: key)
        let remote: [E]? = loadiCloud(key: key)
        let merged = mergeSyncedEntries(local: list, remote: remote ?? [], deleted: deletedIDs[key] ?? [])
        AppLogger.shared.logData("iCloud-Abgleich \(key): lokal \(list.count), iCloud \(remote.map { String($0.count) } ?? "leer"), Ergebnis \(merged.count)")
        if !sameEntries(merged, list) { return merged }
        if let remote {
            if !sameEntries(merged, remote), let data = try? Self.stableEncoder.encode(merged) { pushListData(data, key: key) }
        } else if !merged.isEmpty, let data = try? Self.stableEncoder.encode(merged) {
            pushListData(data, key: key)   // iCloud noch leer: lokalen Stand hochladen
        }
        return nil
    }

    /// Gleicher Inhalt unabhängig von der Reihenfolge.
    private func sameEntries<E: Identifiable & Codable>(_ a: [E], _ b: [E]) -> Bool where E.ID == UUID {
        guard a.count == b.count else { return false }
        let enc = JSONEncoder()
        enc.outputFormatting = .sortedKeys
        var blobs: [UUID: Data] = [:]
        for x in b { blobs[x.id] = try? enc.encode(x) }
        for x in a {
            guard let d = blobs[x.id], let mine = try? enc.encode(x), d == mine else { return false }
        }
        return true
    }

    /// Übernimmt die in iCloud vermerkten Löschungen anderer Geräte.
    private func absorbRemoteDeletions(key: String) {
        guard let data = icloud.data(forKey: Self.deletedKey(key)),
              let ids = try? JSONDecoder().decode([UUID].self, from: data) else { return }
        let before = deletedIDs[key]?.count ?? 0
        deletedIDs[key, default: []].formUnion(ids)
        if (deletedIDs[key]?.count ?? 0) != before {
            persistIDs(deletedIDs[key] ?? [], key: Self.deletedKey(key))
        }
    }

    /// Merkt Einträge vor, die aus der Liste verschwunden sind (= vom Nutzer gelöscht).
    private func noteRemovals<E: Identifiable>(old: [E], new: [E], key: String) where E.ID == UUID {
        let newIDs = Set(new.map(\.id))
        let removed = old.map(\.id).filter { !newIDs.contains($0) }
        guard !removed.isEmpty else { return }
        deletedIDs[key, default: []].formUnion(removed)
        persistIDs(deletedIDs[key] ?? [], key: Self.deletedKey(key))
    }

    func isDeleted(_ id: UUID, key: String) -> Bool { deletedIDs[key]?.contains(id) ?? false }

    /// Letzter tatsächlich gesendeter Stand je Key – verhindert eine Sync-Schleife: Ohne dieses
    /// Gedächtnis würde pushListData() bei jeder iCloud-Änderungsbenachrichtigung erneut denselben
    /// Stand senden, solange der frisch zurückgelesene "remote"-Wert die eigene letzte Übertragung
    /// noch nicht widerspiegelt (z. B. weil eine Widget-Extension denselben App-Group-Store mit
    /// eigenem Zeitversatz liest/schreibt). Jede Übertragung kann dann selbst wieder eine
    /// "externe" Änderungsbenachrichtigung auslösen, die den Kreislauf von vorne beginnen lässt.
    /// Genau das zeigte ein Protokoll mit 2.405 Einträgen / 321 changeLog-Übertragungen in nur
    /// 21 Sekunden (Bugreports Tom + Kunde, 2026-12-17/18) und blockierte dabei spürbar den
    /// Haupt-Thread (Ruckeln bei der Eingabe).
    private var lastPushedData: [String: Data] = [:]

    /// Feste Schlüssel-Reihenfolge: Ohne sie liefert JSONEncoder für dieselbe Liste jedes Mal andere
    /// Bytes, der Vergleich mit `lastPushedData` schlug deshalb nie an (Bugreport 2027-01-01).
    static var stableEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return encoder
    }

    private func pushListData(_ data: Data, key: String) {
        guard lastPushedData[key] != data else { return }
        lastPushedData[key] = data
        absorbRemoteDeletions(key: key)   // fremde Löschungen nicht überschreiben
        AppLogger.shared.logData("iCloud gesendet: \(key) (\(data.count / 1024) KB, \(deletedIDs[key]?.count ?? 0) gelöscht vermerkt)")
        icloud.set(data, forKey: key)
        if let ids = try? JSONEncoder().encode(Array(deletedIDs[key] ?? [])) {
            icloud.set(ids, forKey: Self.deletedKey(key))
        }
        // Kein zusätzliches synchronize() hier: laut Apple-Dokumentation nicht nötig nach set()
        // und bei mehreren Listen in Folge (icloudDidChange merged ggf. 7+ Keys in einem Rutsch)
        // vervielfacht jeder zusätzliche synchronize()-Aufruf die Zeit, die der Haupt-Thread in
        // einem synchronen System-Aufruf zur iCloud-Sync hängt – genau das führte zum
        // 0xdead10cc-Absturz bei Frau Rupprecht, weil die App in diesem Moment in den
        // Hintergrund wechselte.
    }

    // MARK: - iCloud Observer (andere Geräte haben etwas geändert)
    @objc private func icloudDidChange(_ notification: Notification) {
        let keys = notification.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String] ?? []
        if notification.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int == NSUbiquitousKeyValueStoreQuotaViolationChange {
            AppLogger.shared.logError("iCloud: Speicherkontingent (1 MB) überschritten, Abgleich unvollständig: \(keys.joined(separator: ", "))")
            // Keine Änderung eines anderen Geräts: Hier erneut abzugleichen und zu senden ergäbe
            // eine Endlosschleife. Der nächste Abgleich oder Speichervorgang versucht es wieder.
            DispatchQueue.main.async { keys.forEach { self.lastPushedData[$0] = nil } }
            return
        }
        AppLogger.shared.logData("iCloud-Änderung empfangen: \(keys.joined(separator: ", ")) – Sync aktiv: \(isSyncEnabled ? "ja" : "nein (kein Pro?)")")
        guard isSyncEnabled else { return }
        DispatchQueue.main.async {
            for key in Self.syncedListKeys where keys.contains(key) || keys.contains(Self.deletedKey(key)) {
                self.mergeList(key)
            }
            if keys.contains(Self.favoritesSyncKey)      { self.mergeFavoritesFromiCloud() }
            if keys.contains(Self.recurringTripsSyncKey) { self.mergeRecurringTripsFromiCloud() }
        }
    }

    // MARK: - Speichern (lokal immer, iCloud nur wenn Pro)
    private func save<E: Identifiable & Codable>(_ items: [E], old: [E], key: String) where E.ID == UUID {
        noteRemovals(old: old, new: items, key: key)
        let data: Data
        if key == "trips" {
            // Fahrten werden auch von Hintergrundprozessen (Kurzbefehle, CarPlay, Watch)
            // unabhängig von dieser DataStore-Instanz direkt in die App-Group-Datei
            // geschrieben. Vor dem eigenen Schreiben wird deshalb unter Sperre nochmal der
            // aktuelle Diskstand gelesen und per ID gemischt (eigener Stand gewinnt bei
            // Konflikten, nur-auf-Disk-vorhandene Fahrten bleiben erhalten) – sonst würde ein
            // zwischenzeitlich von einem anderen Prozess angehängter Eintrag beim nächsten
            // Speichern aus der App einfach überschrieben.
            guard let written = AppGroupTripsLock.withLock({ () -> Data? in
                let onDisk: [E] = loadLocal(key: key) ?? []
                let merged = mergeSyncedEntries(local: onDisk, remote: items, deleted: deletedIDs[key] ?? [])
                guard let encoded = try? Self.stableEncoder.encode(merged) else { return nil }
                local.set(encoded, forKey: key)
                return encoded
            }) else { return }
            data = written
        } else {
            guard let encoded = try? Self.stableEncoder.encode(items) else { return }
            local.set(encoded, forKey: key)
            data = encoded
        }
        checkLocalCapacity(key: key, size: data.count)
        if key == "trips" { WidgetCenter.shared.reloadAllTimelines() }
        guard isSyncEnabled else { return }
        pushListData(data, key: key)
    }

    private func loadiCloud<T: Codable>(key: String) -> T? {
        guard let data = icloud.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func loadLocal<T: Codable>(key: String) -> T? {
        guard let data = local.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Meal Rates
    func mealRates(for region: TravelRegion) -> MealRates {
        switch region {
        case .inland:  return MealRates(rate1to3: inlandMeal1to3,  rate3to6: inlandMeal3to6,  rate6plus: inlandMeal6plus)
        case .schweiz: return MealRates(rate1to3: swissMeal1to3 / eurChfRate, rate3to6: swissMeal3to6 / eurChfRate, rate6plus: swissMeal6plus / eurChfRate)
        case .ausland: return MealRates(rate1to3: abroadMeal1to3,  rate3to6: abroadMeal3to6,  rate6plus: abroadMeal6plus)
        }
    }

    // MARK: - Gesetzlicher Modus (v1.18)

    /// Gesetzliche Tagessätze in €: (dayRate, fullDayRate).
    /// Schweiz-Sätze sind in CHF hinterlegt → Umrechnung via eurChfRate.
    func legalRates(for region: TravelRegion, workedAtPlant: Bool = false) -> (day: Double, full: Double) {
        switch region {
        case .inland:  return (legalInlandDay, legalInlandFullDay)
        case .schweiz: return (legalSwissDay / eurChfRate, legalSwissFullDay / eurChfRate)
        case .ausland: return workedAtPlant
            ? (legalSwissDay / eurChfRate, legalSwissFullDay / eurChfRate)
            : (legalAbroadDay, legalAbroadFullDay)
        }
    }

    /// Ermittelt die Tagesart automatisch aus den vorhandenen Hoteleinträgen.
    func resolvedDayType(for meal: MealEntry) -> DayType {
        guard meal.dayType == .automatisch else { return meal.dayType }
        let cal = Calendar.current
        let hasCheckIn  = hotels.contains { cal.isDate($0.date,         inSameDayAs: meal.date) }
        let hasCheckOut = hotels.contains {
            if let co = $0.checkOutDate { return cal.isDate(co, inSameDayAs: meal.date) }
            // fallback: checkIn + numberOfNights
            if let co = cal.date(byAdding: .day, value: $0.numberOfNights, to: $0.date) {
                return cal.isDate(co, inSameDayAs: meal.date)
            }
            return false
        }
        switch (hasCheckIn, hasCheckOut) {
        case (true, true):  return .vollerTag
        case (true, false): return .anreisetag
        case (false, true): return .abreisetag
        default:
            // Zwischentag: Datum liegt strikt zwischen Check-in und Check-out einer Übernachtung
            let isMiddleDay = hotels.contains { hotel in
                let co: Date?
                if let explicit = hotel.checkOutDate { co = explicit }
                else { co = cal.date(byAdding: .day, value: hotel.numberOfNights, to: hotel.date) }
                guard let checkout = co else { return false }
                return !cal.isDate(meal.date, inSameDayAs: hotel.date)
                    && !cal.isDate(meal.date, inSameDayAs: checkout)
                    && meal.date > hotel.date
                    && meal.date < checkout
            }
            return isMiddleDay ? .vollerTag : .eintaegig
        }
    }

    /// Einheitliche Erstattungsberechnung – wählt automatisch den richtigen Modus.
    func effectiveAllowance(for meal: MealEntry) -> Double {
        switch mealMode {
        case .eigeneStufen:
            return meal.allowance(rates: mealRates(for: meal.region))
        case .gesetzlich:
            let dt = resolvedDayType(for: meal)
            let (dayR, fullR) = legalRates(for: meal.region, workedAtPlant: meal.workedAtPlant)
            let totalH = totalWorkHours(for: meal) // inkl. Fahrtzeiten des gleichen Tages
            var result = meal.legalAllowance(resolvedDayType: dt, dayRate: dayR, fullDayRate: fullR, totalHours: totalH)
            // Hotel-Frühstück auto: Tag nach Übernachtung (nicht am Anreisetag)
            if !meal.providedBreakfast && dt != .anreisetag {
                let cal = Calendar.current
                let hasHotelBreakfast = hotels.contains {
                    guard $0.breakfastIncluded else { return false }
                    let co = $0.checkOutDate ?? cal.date(byAdding: .day, value: $0.numberOfNights, to: $0.date)
                    return co.map { cal.isDate($0, inSameDayAs: meal.date) } ?? false
                }
                if hasHotelBreakfast { result = max(0, result - fullR * 0.20) }
            }
            return result + meal.ownBreakfastAmount
        }
    }

    func effectiveAllowanceLabel(for meal: MealEntry) -> String {
        switch mealMode {
        case .eigeneStufen:
            return meal.allowanceLabel(rates: mealRates(for: meal.region))
        case .gesetzlich:
            return meal.legalAllowanceLabel(resolvedDayType: resolvedDayType(for: meal), totalHours: totalWorkHours(for: meal))
        }
    }

    // MARK: - Monteurszulage
    /// Pauschale Zulage: 12 € Inland, 18 CHF Schweiz (umgerechnet via eurChfRate), 50 € Ausland.
    /// Das Werk (Steffisburg) liegt selbst in der Schweiz: Bei Region Schweiz gilt daher immer
    /// die Schweiz-Zulage. Bei Region Ausland mit „Am Werk gearbeitet" (man war faktisch am
    /// Schweizer Werksstandort) gilt ebenfalls die Schweiz-Zulage statt der Auslands-Zulage.
    /// Die Inlands-Zulage gilt ausschließlich, wenn Region Inland direkt gewählt ist.
    /// WICHTIG: Die Monteurszulage wird üblicherweise über den Lohn ausbezahlt (steuer- und
    /// sozialversicherungspflichtiger Arbeitslohn) – NICHT über die steuerfreie Reisekosten-
    /// erstattung nach § 9 EStG. Sie darf deshalb nicht in die Verpflegungspauschale/
    /// Gesamterstattung eingerechnet werden, sondern wird separat ausgewiesen.
    func monteurszulage(for meal: MealEntry) -> Double {
        guard monteurszulageEnabled else { return 0 }
        guard !meal.weekendAwayOnly else { return 0 } // "Wochenende": nicht gearbeitet, keine Zulage
        let h = totalWorkHours(for: meal)
        guard h >= 3 else { return 0 }           // < 3 h: keine Zulage
        let rate: Double
        switch meal.region {
        case .inland:  rate = monteurszulageInland
        case .schweiz: rate = monteurszulageSchweiz / eurChfRate
        case .ausland: rate = meal.workedAtPlant ? (monteurszulageSchweiz / eurChfRate) : monteurszulageAusland
        }
        return h < 6 ? rate * 0.5 : rate         // 3–6 h: 50 %, ab 6 h: voll
    }

    /// Summe der Monteurszulage (Lohnbestandteil) über die übergebenen Einträge – getrennt
    /// von der Spesen-Erstattung, z. B. zum Abgleich mit der Lohnabrechnung.
    func totalMonteurszulage(_ entries: [MealEntry]) -> Double {
        entries.reduce(0) { $0 + monteurszulage(for: $1) }
    }

    // MARK: - Wochenend-/Feiertagszulage
    /// Pauschale Tageszulage: 60 € Inland, 90 CHF Schweiz (umgerechnet via eurChfRate) = "Europa"-
    /// Tarif, 72 € Ausland = "Übrige Gebiete"-Tarif. Gleiche Werk-Logik wie Monteurszulage: bei
    /// Region Ausland mit „Am Werk gearbeitet" gilt die Schweiz-Zulage statt der Auslands-Zulage.
    /// Gilt an Samstagen/Sonntagen oder manuell markierten Feiertagen – NICHT bei Weiterbildung/
    /// Schulung. Kein Stunden-Mindestmaß (Pauschale pro Tag, nicht gestaffelt).
    /// WICHTIG: Wird wie die Monteurszulage über den Lohn ausbezahlt – NICHT Teil der
    /// steuerfreien Verpflegungspauschale/Gesamterstattung, sondern separat ausgewiesen.
    func wochenendzulage(for meal: MealEntry) -> Double {
        guard wochenendzulageEnabled else { return 0 }
        guard !meal.isTraining, !meal.weekendAwayOnly else { return 0 }
        let weekday = Calendar.current.component(.weekday, from: meal.date) // 1 = Sonntag, 7 = Samstag
        let isWeekend = weekday == 1 || weekday == 7
        guard isWeekend || meal.isHoliday else { return 0 }
        switch meal.region {
        case .inland:  return wochenendzulageInland
        case .schweiz: return wochenendzulageSchweiz / eurChfRate
        case .ausland: return meal.workedAtPlant ? (wochenendzulageSchweiz / eurChfRate) : wochenendzulageAusland
        }
    }

    /// Summe der Wochenend-/Feiertagszulage (Lohnbestandteil) über die übergebenen Einträge.
    func totalWochenendzulage(_ entries: [MealEntry]) -> Double {
        entries.reduce(0) { $0 + wochenendzulage(for: $1) }
    }

    // MARK: - Totals
    var totalKmAmount:    Double { trips.filter { !$0.isStorno }.reduce(0) { $0 + $1.businessKm * kmRate } }
    var totalKm:          Double { trips.filter { !$0.isStorno }.reduce(0) { $0 + $1.businessKm } }
    /// Verpflegungspauschale für einen Eintrag unter Berücksichtigung des Hotel-Frühstücks (20 % Abzug)
    var totalMeal: Double { meals.reduce(0) { $0 + effectiveAllowance(for: $1) } }
    var totalHotel:       Double { hotels.reduce(0)          { $0 + $1.amount(flat: hotelFlat) } }
    var totalVehicle:     Double { vehicleCosts.reduce(0)    { $0 + $1.amount } }
    var totalReiseSpesen: Double { reiseSpesen.reduce(0)     { $0 + $1.amount } }
    var totalPrivate:     Double { privateExpenses.reduce(0) { $0 + $1.amount } }

    /// Gesamterstattung = Fahrten + Verpflegung + Hotel
    /// Reisespesen, Fahrzeugkosten und Private Ausgaben sind NICHT enthalten
    var grandTotal: Double { totalKmAmount + totalMeal + totalHotel }

    // MARK: - Änderungsprotokoll (Fahrtenbuchmodus)
    /// true, wenn für diese Entität bereits mindestens ein Protokolleintrag existiert. Einmal
    /// protokollierte Einträge bleiben dauerhaft an die Kette gebunden, auch wenn der
    /// Fahrtenbuchmodus später ausgeschaltet wird (z. B. durch ein abgelaufenes Abo) – sonst
    /// ließe sich eine bereits lückenlos dokumentierte Fahrt durch Aus-/Wiedereinschalten des
    /// Modus unprotokolliert verändern oder sogar endgültig statt nur stornierend löschen.
    private func hasChangeLogHistory(_ entityType: LoggedEntityType, id: UUID) -> Bool {
        changeLog.contains { $0.entityType == entityType && $0.entityID == id }
    }

    /// Hängt bei aktivem Fahrtenbuchmodus (oder für eine bereits protokollierte Entität,
    /// siehe `hasChangeLogHistory`) einen unveränderlichen, mit dem vorherigen Eintrag
    /// verketteten Änderungseintrag an (siehe ChangeLogEntry). `before`/`after` sind nil, wenn
    /// der Eintrag neu angelegt bzw. gelöscht wurde. Kein Logging für neue, bisher nie
    /// protokollierte Einträge, solange der Modus aus ist.
    /// Berechnet den Hash eines regulären (nicht .rollbackDetected) Änderungseintrags – exakt
    /// dieselbe Bildungsregel wie beim ursprünglichen Anlegen. Wird sowohl beim Anhängen neuer
    /// Einträge (hier) als auch bei der nachträglichen Kettenprüfung (verifyChangeLogIntegrity)
    /// verwendet, damit beide garantiert nie auseinanderlaufen.
    nonisolated static func changeHash(
        previousHash: String, entityType: LoggedEntityType, entityID: UUID,
        changeType: ChangeType, timestamp: Date, snapshotBefore: Data?, snapshotAfter: Data?
    ) -> String {
        var hasher = SHA256()
        hasher.update(data: Data(previousHash.utf8))
        hasher.update(data: Data(entityType.rawValue.utf8))
        hasher.update(data: Data(entityID.uuidString.utf8))
        hasher.update(data: Data(changeType.rawValue.utf8))
        hasher.update(data: Data(String(timestamp.timeIntervalSince1970).utf8))
        if let snapshotBefore { hasher.update(data: snapshotBefore) }
        if let snapshotAfter  { hasher.update(data: snapshotAfter) }
        return hasher.finalize().compactMap { String(format: "%02x", $0) }.joined()
    }

    /// Berechnet den Hash eines .rollbackDetected-Eintrags – eigene, einfachere Bildungsregel
    /// ohne Entität/Snapshot, da er keine fachliche Änderung beschreibt.
    nonisolated static func rollbackHash(previousHash: String) -> String {
        var hasher = SHA256()
        hasher.update(data: Data(previousHash.utf8))
        hasher.update(data: Data("rollbackDetected".utf8))
        return hasher.finalize().compactMap { String(format: "%02x", $0) }.joined()
    }

    /// Prüft sofort auf einen Rollback (z. B. nach einem Backup-Restore), statt auf den
    /// nächsten organischen Änderungseintrag zu warten (siehe `logChange`). Ohne diesen
    /// expliziten Aufruf bliebe ein eingespieltes älteres Backup unbemerkt, solange niemand
    /// danach noch etwas an einer Fahrt ändert – der Zustand sähe dann wie eine einfach
    /// kürzere, aber lückenlos "intakte" Kette aus. Kein Effekt ohne vorherigen, weiter
    /// fortgeschrittenen Keychain-Stand (z. B. Erstinstallation).
    func checkForRollbackAfterRestore() {
        guard RollbackGuard.checkForRollback(currentChainCount: changeLog.count) else { return }
        let prevHash = changeLog.last?.hash ?? "genesis"
        let rollbackHash = Self.rollbackHash(previousHash: prevHash)
        let seq = changeLog.count + 1
        changeLog.append(ChangeLogEntry(
            id: UUID(), entityType: .trip, entityID: UUID(), changeType: .rollbackDetected,
            timestamp: Date(), snapshotBefore: nil, snapshotAfter: nil,
            previousHash: prevHash, hash: rollbackHash, seq: seq,
            deviceSignature: FahrtenbuchSigner.sign(rollbackHash),
            devicePublicKey: FahrtenbuchSigner.publicKeyHex()
        ))
        RollbackGuard.record(seq: seq, hash: rollbackHash)
    }

    private func logChange<E: Codable>(_ entityType: LoggedEntityType, id: UUID, before: E?, after: E?, changeReason: String? = nil) {
        guard fahrtenbuchModusEnabled || hasChangeLogHistory(entityType, id: id) else { return }

        // Rollback-Schutz: wurde ein älteres Backup eingespielt, "weiß" die Keychain
        // (geräte­gebunden, backup-ausgeschlossen) noch vom späteren Stand. Vermerk VOR dem
        // eigentlichen Eintrag, direkt konstruiert (nicht über logChange, sonst Rekursion).
        if RollbackGuard.checkForRollback(currentChainCount: changeLog.count) {
            let prevHash = changeLog.last?.hash ?? "genesis"
            let rollbackHash = Self.rollbackHash(previousHash: prevHash)
            let seq = changeLog.count + 1
            changeLog.append(ChangeLogEntry(
                id: UUID(), entityType: entityType, entityID: id, changeType: .rollbackDetected,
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
        let previousHash = changeLog.last?.hash ?? "genesis"

        let hashString = Self.changeHash(
            previousHash: previousHash, entityType: entityType, entityID: id,
            changeType: changeType, timestamp: timestamp,
            snapshotBefore: beforeData, snapshotAfter: afterData
        )
        let seq = changeLog.count + 1
        let entryID = UUID()

        changeLog.append(ChangeLogEntry(
            id: entryID, entityType: entityType, entityID: id, changeType: changeType,
            timestamp: timestamp, snapshotBefore: beforeData, snapshotAfter: afterData,
            previousHash: previousHash, hash: hashString, seq: seq,
            deviceSignature: FahrtenbuchSigner.sign(hashString),
            devicePublicKey: FahrtenbuchSigner.publicKeyHex(), changeReason: changeReason
        ))
        RollbackGuard.record(seq: seq, hash: hashString)

        // RFC-3161-Zeitstempel best-effort nachholen (Netz evtl. nicht vorhanden) – verankert
        // den Hash bei zwei unabhängigen, externen, öffentlichen Zeitstempelstellen, unabhängig
        // von der (manipulierbaren) Systemzeit des Geräts. Beide Anfragen laufen unabhängig
        // nebeneinander, damit der Ausfall eines Anbieters den anderen nicht verzögert. Nicht in
        // Unit-Tests – die sollen deterministisch bleiben und die kostenlosen öffentlichen
        // Dienste nicht belasten.
        guard !Self.isRunningUnitTests, let hashData = Data(hexString: hashString) else { return }
        Task { @MainActor [weak self] in
            guard let token = await TSAClient.requestTimestamp(forHash: hashData, from: .freeTSA) else { return }
            guard let self, let idx = self.changeLog.firstIndex(where: { $0.id == entryID }) else { return }
            self.changeLog[idx].tsaTokenBase64 = token.base64EncodedString()
        }
        Task { @MainActor [weak self] in
            guard let token = await TSAClient.requestTimestamp(forHash: hashData, from: .dfn) else { return }
            guard let self, let idx = self.changeLog.firstIndex(where: { $0.id == entryID }) else { return }
            self.changeLog[idx].tsaTokenBase64DFN = token.base64EncodedString()
        }
    }

    /// Versucht beim App-Start, fehlende RFC-3161-Zeitstempel nachträglich zu holen (z. B.
    /// weil beim Anlegen kein Netz vorhanden war). Kleine Pause zwischen den Anfragen, um die
    /// kostenlosen öffentlichen Dienste nicht zu belasten.
    func retryMissingTSATimestamps() {
        guard fahrtenbuchModusEnabled, !Self.isRunningUnitTests else { return }
        let missingIDs = changeLog.filter { $0.tsaTokenBase64 == nil || $0.tsaTokenBase64DFN == nil }.map { $0.id }
        guard !missingIDs.isEmpty else { return }
        Task { @MainActor [weak self] in
            for entryID in missingIDs {
                guard let self, let idx = self.changeLog.firstIndex(where: { $0.id == entryID }) else { continue }
                guard let hashData = Data(hexString: self.changeLog[idx].hash) else { continue }
                if self.changeLog[idx].tsaTokenBase64 == nil,
                   let token = await TSAClient.requestTimestamp(forHash: hashData, from: .freeTSA) {
                    self.changeLog[idx].tsaTokenBase64 = token.base64EncodedString()
                }
                try? await Task.sleep(nanoseconds: 500_000_000)
                if self.changeLog[idx].tsaTokenBase64DFN == nil,
                   let token = await TSAClient.requestTimestamp(forHash: hashData, from: .dfn) {
                    self.changeLog[idx].tsaTokenBase64DFN = token.base64EncodedString()
                }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }
    }

    /// Grund, warum verifyChangeLogIntegrity die Kette an einer Stelle als gebrochen einstuft.
    enum IntegrityBreakReason {
        case previousHashMismatch  // zeigt nicht mehr auf den Hash des tatsächlich vorherigen Eintrags
        case hashMismatch         // gespeicherter Inhalt des Eintrags wurde nachträglich verändert
        case signatureInvalid     // Signatur passt nicht zu Hash + mitgespeichertem Schlüssel
    }

    /// Ergebnis der Kettenprüfung (siehe verifyChangeLogIntegrity).
    struct ChainIntegrityResult {
        let totalEntries: Int
        let tripEntries: Int
        let isValid: Bool
        /// Laufende Nummer (seq) des ersten Eintrags, der nicht mehr zur gespeicherten Kette
        /// passt – alles ab hier gilt automatisch als nicht mehr vertrauenswürdig verkettet.
        let brokenAtSeq: Int?
        let breakReason: IntegrityBreakReason?
    }

    /// Rechnet die komplette Hash-Kette des Änderungsprotokolls von vorne nach und prüft dabei auch
    /// jede vorhandene Signatur gegen den mitgespeicherten öffentlichen Schlüssel. Fahrten,
    /// Mahlzeiten, Hotels etc. teilen sich EINE fortlaufende Kette (jeder Eintrag referenziert per
    /// previousHash den Hash des vorherigen, unabhängig vom Eintragstyp) – ein einzelner
    /// Fahrten-Eintrag lässt sich deshalb nur zusammen mit der gesamten Kette verifizieren, nicht
    /// isoliert für sich. Ohne diese Funktion wird eine nachträgliche Veränderung eines Eintrags
    /// (z. B. direkt in der gespeicherten Datei) von nichts in der App bemerkt – die Hash-Kette
    /// existiert zwar, wird aber nie nachgerechnet. Einträge von vor Einführung des Schlüssel-Felds
    /// (devicePublicKey leer) werden nur über den Hash geprüft, nicht über die Signatur.
    func verifyChangeLogIntegrity() -> ChainIntegrityResult {
        let tripEntries = changeLog.filter { $0.entityType == .trip }.count
        func result(isValid: Bool, brokenAtSeq: Int? = nil, breakReason: IntegrityBreakReason? = nil) -> ChainIntegrityResult {
            ChainIntegrityResult(totalEntries: changeLog.count, tripEntries: tripEntries, isValid: isValid, brokenAtSeq: brokenAtSeq, breakReason: breakReason)
        }

        var previousHash = "genesis"
        for entry in changeLog {
            guard entry.previousHash == previousHash else {
                return result(isValid: false, brokenAtSeq: entry.seq, breakReason: .previousHashMismatch)
            }
            let expected = entry.changeType == .rollbackDetected
                ? Self.rollbackHash(previousHash: previousHash)
                : Self.changeHash(
                    previousHash: previousHash, entityType: entry.entityType, entityID: entry.entityID,
                    changeType: entry.changeType, timestamp: entry.timestamp,
                    snapshotBefore: entry.snapshotBefore, snapshotAfter: entry.snapshotAfter
                  )
            guard entry.hash == expected else {
                return result(isValid: false, brokenAtSeq: entry.seq, breakReason: .hashMismatch)
            }
            if !entry.devicePublicKey.isEmpty, !entry.deviceSignature.isEmpty {
                guard FahrtenbuchSigner.verify(signatureHex: entry.deviceSignature, hashHex: entry.hash, publicKeyHex: entry.devicePublicKey) else {
                    return result(isValid: false, brokenAtSeq: entry.seq, breakReason: .signatureInvalid)
                }
            }
            previousHash = entry.hash
        }
        return result(isValid: true)
    }

    /// Tachostand-Kontinuität: letzter bekannter End-Kilometerstand vor einem Zeitpunkt –
    /// Vorschlag für den Start-Kilometerstand einer neuen Fahrt (Baustein 4).
    func lastOdometerEnd(before date: Date) -> Double? {
        trips.filter { $0.date <= date && $0.odometerEnd != nil }
            .max { $0.date < $1.date }?.odometerEnd
    }

    /// Ursprüngliches Fahrtdatum aus dem unveränderlichen ".created"-Snapshot statt des frei
    /// editierbaren `trip.date` – sonst ließe sich eine verspätet erfasste Fahrt allein durch
    /// nachträgliches Ändern des Datumsfelds wieder als "zeitnah" erscheinen lassen, obwohl die
    /// tatsächliche Ersterfassung nach wie vor spät war. Fällt auf `trip.date` zurück, wenn kein
    /// Snapshot existiert (Fahrt entstand vor Einführung dieses Felds oder vor Aktivierung des
    /// Fahrtenbuchmodus).
    private func originalCreationDate(for trip: Trip) -> Date {
        guard let created = changeLog.first(where: {
            $0.entityType == .trip && $0.entityID == trip.id && $0.changeType == .created
        }), let data = created.snapshotAfter,
              let original = try? JSONDecoder().decode(Trip.self, from: data) else { return trip.date }
        return original.date
    }

    /// GoBD-Zeitnähe-Prüfung: eine Fahrt muss spätestens 7 Kalendertage nach Fahrtende erfasst
    /// sein. Nutzt den "angelegt"-Zeitstempel aus dem Änderungsprotokoll (unabhängig vom frei
    /// editierbaren `trip.date`) – ohne Log-Eintrag (Fahrt entstand vor Aktivierung des Modus,
    /// oder Modus aktuell aus) ist keine Aussage möglich, dann `false`. Zusätzlich auch spät
    /// nachgetragen, wenn bei einer automatisch erfassten (GPS-)Fahrt zwar der Datensatz selbst
    /// sofort angelegt wurde, der Fahrtzweck aber erst nach Ablauf der Frist nachgetragen wurde
    /// (siehe `wasPurposeAddedLate`) – rechtlich darf bei automatischer Erfassung von Datum,
    /// Kilometerstand und Ziel nur der Zweck bis zu 7 Tage nachträglich eingetragen werden.
    func wasCreatedLate(_ trip: Trip, thresholdDays: Int = 7) -> Bool {
        if let created = changeLog.first(where: {
            $0.entityType == .trip && $0.entityID == trip.id && $0.changeType == .created
        }) {
            let days = Calendar.current.dateComponents([.day], from: originalCreationDate(for: trip), to: created.timestamp).day ?? 0
            if days > thresholdDays { return true }
        }
        return wasPurposeAddedLate(trip, thresholdDays: thresholdDays)
    }

    /// Prüft speziell für automatisch erfasste (GPS-)Fahrten, ob der Fahrtzweck erst nach
    /// Ablauf der Zeitnähe-Frist nachgetragen wurde – gesucht wird der erste Änderungseintrag,
    /// bei dem der Zweck von leer auf nicht leer wechselt, unabhängig davon, wann der
    /// Datensatz selbst angelegt wurde (bei GPS-Fahrten immer sofort, siehe `AutoTripMerge`).
    private func wasPurposeAddedLate(_ trip: Trip, thresholdDays: Int) -> Bool {
        guard trip.note.contains("GPS"), !trip.purpose.isEmpty else { return false }
        let updates = changeLog
            .filter { $0.entityType == .trip && $0.entityID == trip.id && $0.changeType == .updated }
            .sorted { $0.timestamp < $1.timestamp }
        for entry in updates {
            guard let beforeData = entry.snapshotBefore, let afterData = entry.snapshotAfter,
                  let before = try? JSONDecoder().decode(Trip.self, from: beforeData),
                  let after  = try? JSONDecoder().decode(Trip.self, from: afterData) else { continue }
            if before.purpose.isEmpty && !after.purpose.isEmpty {
                let days = Calendar.current.dateComponents([.day], from: originalCreationDate(for: trip), to: entry.timestamp).day ?? 0
                return days > thresholdDays
            }
        }
        return false
    }

    /// Zeitstempel der ursprünglichen Eintragung einer Fahrt, für den eigenständigen
    /// Fahrtenbuch-Export – nil bei Fahrten, die vor Einführung des Änderungsprotokolls
    /// angelegt wurden (dafür existiert kein ".created"-Eintrag).
    func creationTimestamp(for trip: Trip) -> Date? {
        changeLog.first(where: {
            $0.entityType == .trip && $0.entityID == trip.id && $0.changeType == .created
        })?.timestamp
    }

    // MARK: - CRUD
    func addTrip(_ t: Trip) {
        trips.append(t); trips.sort { $0.date < $1.date }
        logChange(.trip, id: t.id, before: Optional<Trip>.none, after: t)
        AppLogger.shared.logData("Fahrt hinzugefügt: \(t.from) → \(t.to), \(String(format: "%.1f", t.km)) km")
    }
    func updateTrip(_ t: Trip, reason: String? = nil) {
        guard let i = trips.firstIndex(where: { $0.id == t.id }) else { return }
        let old = trips[i]
        trips[i] = t; trips.sort { $0.date < $1.date }
        logChange(.trip, id: t.id, before: old, after: t, changeReason: reason)
        AppLogger.shared.logData("Fahrt aktualisiert: \(t.from) → \(t.to)")
    }
    /// Fahrtenbuchmodus: Fahrten werden nie physisch gelöscht (die Hash-Kette darf nie
    /// reißen) – stattdessen als storniert markiert, bleiben sichtbar (durchgestrichen),
    /// fließen aber nicht mehr in Erstattung/Statistik ein. Das gilt auch dann noch, wenn der
    /// Modus nachträglich ausgeschaltet wurde, sofern diese Fahrt bereits protokolliert war
    /// (siehe `hasChangeLogHistory`) – sonst ließe sich eine bereits dokumentierte Fahrt durch
    /// Ausschalten des Modus doch noch endgültig und unprotokolliert löschen. Nur für Fahrten,
    /// die nie Teil der Kette waren, bleibt es außerhalb des Modus ein echtes Löschen.
    func deleteTrip(_ id: UUID) {
        guard let i = trips.firstIndex(where: { $0.id == id }) else { return }
        let old = trips[i]
        if fahrtenbuchModusEnabled || hasChangeLogHistory(.trip, id: id) {
            trips[i].isStorno = true
            logChange(.trip, id: id, before: old, after: Optional<Trip>.none)
            AppLogger.shared.logData("Fahrt storniert")
        } else {
            trips.removeAll { $0.id == id }
            logChange(.trip, id: id, before: old, after: Optional<Trip>.none)
            AppLogger.shared.logData("Fahrt gelöscht")
        }
    }
    func duplicateTrip(_ trip: Trip) {
        var copy = trip
        copy.id = UUID()
        trips.append(copy)
        trips.sort { $0.date < $1.date }
        logChange(.trip, id: copy.id, before: Optional<Trip>.none, after: copy)
        AppLogger.shared.logData("Fahrt dupliziert: \(trip.from) → \(trip.to)")
    }

    func addMeal(_ m: MealEntry) {
        meals.append(m); meals.sort { $0.date < $1.date }
        logChange(.meal, id: m.id, before: Optional<MealEntry>.none, after: m)
        AppLogger.shared.logData("Speseneintrag hinzugefügt: \(m.region.rawValue), \(String(format: "%.1f", m.hours))h")
    }
    func updateMeal(_ m: MealEntry) {
        guard let i = meals.firstIndex(where: { $0.id == m.id }) else { return }
        let old = meals[i]
        meals[i] = m; meals.sort { $0.date < $1.date }
        logChange(.meal, id: m.id, before: old, after: m)
        AppLogger.shared.logData("Speseneintrag aktualisiert")
    }
    func deleteMeal(_ id: UUID) {
        guard let old = meals.first(where: { $0.id == id }) else { return }
        meals.removeAll { $0.id == id }
        logChange(.meal, id: id, before: old, after: Optional<MealEntry>.none)
        AppLogger.shared.logData("Speseneintrag gelöscht")
    }
    func duplicateMeal(_ meal: MealEntry) {
        var copy = meal
        copy.id = UUID()
        meals.append(copy)
        meals.sort { $0.date < $1.date }
        logChange(.meal, id: copy.id, before: Optional<MealEntry>.none, after: copy)
        AppLogger.shared.logData("Arbeitszeit dupliziert: \(meal.date.shortDate)")
    }

    func addHotel(_ h: HotelEntry) {
        hotels.append(h); hotels.sort { $0.date < $1.date }
        logChange(.hotel, id: h.id, before: Optional<HotelEntry>.none, after: h)
        AppLogger.shared.logData("Übernachtung hinzugefügt: \(h.city), \(h.numberOfNights) Nacht/Nächte")
    }
    func updateHotel(_ h: HotelEntry) {
        guard let i = hotels.firstIndex(where: { $0.id == h.id }) else { return }
        let old = hotels[i]
        hotels[i] = h; hotels.sort { $0.date < $1.date }
        logChange(.hotel, id: h.id, before: old, after: h)
        AppLogger.shared.logData("Übernachtung aktualisiert")
    }
    func deleteHotel(_ id: UUID) {
        guard let old = hotels.first(where: { $0.id == id }) else { return }
        hotels.removeAll { $0.id == id }
        logChange(.hotel, id: id, before: old, after: Optional<HotelEntry>.none)
        AppLogger.shared.logData("Übernachtung gelöscht")
    }
    func duplicateHotel(_ hotel: HotelEntry) {
        var copy = hotel
        copy.id = UUID()
        hotels.append(copy)
        hotels.sort { $0.date < $1.date }
        logChange(.hotel, id: copy.id, before: Optional<HotelEntry>.none, after: copy)
        AppLogger.shared.logData("Übernachtung dupliziert: \(hotel.city)")
    }

    func addVehicleCost(_ v: VehicleCost) {
        vehicleCosts.append(v); vehicleCosts.sort { $0.date < $1.date }
        logChange(.vehicleCost, id: v.id, before: Optional<VehicleCost>.none, after: v)
        AppLogger.shared.logData("KFZ-Kosten hinzugefügt: \(v.category.rawValue), \(String(format: "%.2f", v.amount)) €")
    }
    func updateVehicleCost(_ v: VehicleCost) {
        guard let i = vehicleCosts.firstIndex(where: { $0.id == v.id }) else { return }
        let old = vehicleCosts[i]
        vehicleCosts[i] = v; vehicleCosts.sort { $0.date < $1.date }
        logChange(.vehicleCost, id: v.id, before: old, after: v)
        AppLogger.shared.logData("KFZ-Kosten aktualisiert")
    }
    func deleteVehicleCost(_ id: UUID) {
        guard let old = vehicleCosts.first(where: { $0.id == id }) else { return }
        vehicleCosts.removeAll { $0.id == id }
        logChange(.vehicleCost, id: id, before: old, after: Optional<VehicleCost>.none)
        AppLogger.shared.logData("KFZ-Kosten gelöscht")
    }

    func addReiseSpese(_ r: ReiseSpese) {
        reiseSpesen.append(r); reiseSpesen.sort { $0.date < $1.date }
        logChange(.reiseSpese, id: r.id, before: Optional<ReiseSpese>.none, after: r)
        AppLogger.shared.logData("Reisespese hinzugefügt: \(r.kategorie.rawValue), \(String(format: "%.2f", r.amount)) €")
    }
    func updateReiseSpese(_ r: ReiseSpese) {
        guard let i = reiseSpesen.firstIndex(where: { $0.id == r.id }) else { return }
        let old = reiseSpesen[i]
        reiseSpesen[i] = r; reiseSpesen.sort { $0.date < $1.date }
        logChange(.reiseSpese, id: r.id, before: old, after: r)
        AppLogger.shared.logData("Reisespese aktualisiert")
    }
    func deleteReiseSpese(_ id: UUID) {
        guard let old = reiseSpesen.first(where: { $0.id == id }) else { return }
        reiseSpesen.removeAll { $0.id == id }
        logChange(.reiseSpese, id: id, before: old, after: Optional<ReiseSpese>.none)
        AppLogger.shared.logData("Reisespese gelöscht")
    }

    func addPrivateExpense(_ p: PrivateExpense) {
        privateExpenses.append(p); privateExpenses.sort { $0.date < $1.date }
        logChange(.privateExpense, id: p.id, before: Optional<PrivateExpense>.none, after: p)
        AppLogger.shared.logData("Private Ausgabe hinzugefügt: \(String(format: "%.2f", p.amount)) €")
    }
    func updatePrivateExpense(_ p: PrivateExpense) {
        guard let i = privateExpenses.firstIndex(where: { $0.id == p.id }) else { return }
        let old = privateExpenses[i]
        privateExpenses[i] = p; privateExpenses.sort { $0.date < $1.date }
        logChange(.privateExpense, id: p.id, before: old, after: p)
        AppLogger.shared.logData("Private Ausgabe aktualisiert")
    }
    func deletePrivateExpense(_ id: UUID) {
        guard let old = privateExpenses.first(where: { $0.id == id }) else { return }
        privateExpenses.removeAll { $0.id == id }
        logChange(.privateExpense, id: id, before: old, after: Optional<PrivateExpense>.none)
        AppLogger.shared.logData("Private Ausgabe gelöscht")
    }

    func addFavorite(from trip: Trip) {
        guard !favorites.contains(where: { $0.from == trip.from && $0.to == trip.to }) else { return }
        favorites.append(FavoriteTrip(from: trip.from, to: trip.to, km: trip.km))
        AppLogger.shared.logData("Favorit gespeichert: \(trip.from) → \(trip.to)")
    }
    /// Legt einen Favoriten direkt aus dem Formular an. Existiert bereits einer mit
    /// gleichem Von/Nach, wird nur dessen Kilometerwert aktualisiert.
    func addFavorite(from: String, to: String, km: Double) {
        let f = from.trimmingCharacters(in: .whitespaces)
        let t = to.trimmingCharacters(in: .whitespaces)
        guard !f.isEmpty, !t.isEmpty else { return }
        if let i = favorites.firstIndex(where: { $0.from == f && $0.to == t }) {
            favorites[i].km = km
        } else {
            favorites.append(FavoriteTrip(from: f, to: t, km: km))
        }
        AppLogger.shared.logData("Favorit gespeichert: \(f) → \(t)")
    }
    func updateFavorite(_ fav: FavoriteTrip) {
        guard let i = favorites.firstIndex(where: { $0.id == fav.id }) else { return }
        favorites[i] = fav
        AppLogger.shared.logData("Favorit bearbeitet: \(fav.from) → \(fav.to)")
    }
    func deleteFavorite(_ id: UUID) {
        // Zuerst vormerken, damit der iCloud-Stand beim Speichern die Löschung schon enthält
        deletedFavoriteIDs.insert(id)
        persistIDs(deletedFavoriteIDs, key: Self.deletedFavoritesKey)
        favorites.removeAll { $0.id == id }
        AppLogger.shared.logData("Favorit gelöscht")
    }
    private func saveFavorites() {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        local.set(data, forKey: "favorites")   // App Group: auch die Watch liest hier
        pushToiCloud(favorites, deleted: deletedFavoriteIDs, key: Self.favoritesSyncKey)
    }

    // MARK: - Wiederkehrende Fahrten
    func addRecurringTrip(_ trip: RecurringTrip) {
        recurringTrips.append(trip)
        AppLogger.shared.logData("Wiederkehrende Fahrt hinzugefügt: \(trip.from) → \(trip.to)")
    }
    func updateRecurringTrip(_ trip: RecurringTrip) {
        if let i = recurringTrips.firstIndex(where: { $0.id == trip.id }) {
            recurringTrips[i] = trip
        }
    }
    func deleteRecurringTrip(_ id: UUID) {
        deletedRecurringTripIDs.insert(id)
        persistIDs(deletedRecurringTripIDs, key: Self.deletedRecurringTripsKey)
        recurringTrips.removeAll { $0.id == id }
    }
    private func saveRecurringTrips() {
        guard let data = try? JSONEncoder().encode(recurringTrips) else { return }
        local.set(data, forKey: "recurringTrips")
        pushToiCloud(recurringTrips, deleted: deletedRecurringTripIDs, key: Self.recurringTripsSyncKey)
    }
    func toggleRecurringTrip(_ id: UUID) {
        if let i = recurringTrips.firstIndex(where: { $0.id == id }) {
            recurringTrips[i].isActive.toggle()
        }
    }
    /// Gibt alle aktiven Fahrten zurück, die auf den heutigen Wochentag passen
    func todaysRecurringTrips() -> [RecurringTrip] {
        recurringTrips.filter { $0.matchesToday() }
    }

    // MARK: - Tachofotos
    /// Speichert die komprimierten JPEG-Bytes als eigene Datei (OdometerPhotoStore) und
    /// verankert deren SHA-256 zusammen mit Datum/Kilometerstand in der Hashkette des
    /// Fahrtenbuchmodus (logChange), sofern dieser aktiv ist – dieselbe Kette, Signatur und
    /// die zwei externen Zeitstempel wie bei Fahrten (Kundenwunsch: Prüfsumme in die
    /// geschützte Dokumentation einbinden).
    @discardableResult
    func addOdometerPhoto(date: Date, km: Double, note: String, imageData: Data) -> Bool {
        let photo = OdometerPhoto(date: date, km: km, sha256: OdometerPhotoStore.sha256Hex(imageData), note: note)
        guard OdometerPhotoStore.save(imageData, filename: photo.filename) else { return false }
        odometerPhotos.append(photo)
        logChange(.odometerPhoto, id: photo.id, before: Optional<OdometerPhoto>.none, after: photo)
        AppLogger.shared.logData("Tachofoto hinzugefügt: \(Int(km)) km")
        return true
    }
    func deleteOdometerPhoto(_ id: UUID) {
        guard let photo = odometerPhotos.first(where: { $0.id == id }) else { return }
        logChange(.odometerPhoto, id: id, before: Optional<OdometerPhoto>.some(photo), after: Optional<OdometerPhoto>.none)
        odometerPhotos.removeAll { $0.id == id }
        OdometerPhotoStore.delete(filename: photo.filename)
        AppLogger.shared.logData("Tachofoto gelöscht")
    }
    func odometerPhotoImage(for photo: OdometerPhoto) -> Data? {
        OdometerPhotoStore.load(filename: photo.filename)
    }
    private func saveOdometerPhotos() {
        guard let data = try? JSONEncoder().encode(odometerPhotos) else { return }
        local.set(data, forKey: "odometerPhotos")
    }
    var lastOdometerPhotoDate: Date? {
        odometerPhotos.max { $0.date < $1.date }?.date
    }

    func resetMealRatesToDefaults() {
        inlandMeal1to3  = Constants.inlandMeal1to3;  inlandMeal3to6  = Constants.inlandMeal3to6;  inlandMeal6plus = Constants.inlandMeal6plus
        swissMeal1to3   = Constants.swissMeal1to3;   swissMeal3to6   = Constants.swissMeal3to6;   swissMeal6plus  = Constants.swissMeal6plus
        abroadMeal1to3  = Constants.abroadMeal1to3;  abroadMeal3to6  = Constants.abroadMeal3to6;  abroadMeal6plus = Constants.abroadMeal6plus
        breakfastFlat   = Constants.breakfastFlat
        AppLogger.shared.logData("Pauschalsätze auf Standardwerte zurückgesetzt")
    }

    // MARK: - iCloud-Abgleich: Favoriten & Wiederkehrende Fahrten
    /// Liste samt IDs gelöschter Einträge in einem Wert – so kommt ein Löschen immer
    /// zusammen mit dem neuen Listenstand auf dem anderen Gerät an.
    private struct SyncedList<T: Codable>: Codable {
        var items: [T]
        var deleted: [UUID]
    }
    private static let favoritesSyncKey          = "favoritesSync"
    private static let recurringTripsSyncKey     = "recurringTripsSync"
    private static let deletedFavoritesKey       = "deletedFavoriteIDs"
    private static let deletedRecurringTripsKey  = "deletedRecurringTripIDs"

    private func persistIDs(_ ids: Set<UUID>, key: String) {
        guard let data = try? JSONEncoder().encode(Array(ids)) else { return }
        local.set(data, forKey: key)
    }

    private func pushToiCloud<T: Codable>(_ items: [T], deleted: Set<UUID>, key: String) {
        guard isSyncEnabled,
              let data = try? JSONEncoder().encode(SyncedList(items: items, deleted: Array(deleted))) else { return }
        icloud.set(data, forKey: key)
        // Kein zusätzliches synchronize() hier, siehe pushListData oben.
    }

    /// Führt die lokale Liste mit dem iCloud-Stand zusammen: neue Einträge beider Seiten
    /// bleiben erhalten, geänderte Einträge übernehmen den iCloud-Stand, gelöschte bleiben gelöscht.
    /// `routeKey`: gleiche Strecke auf mehreren Geräten angelegt → ein Eintrag (kleinste ID gewinnt).
    /// Gibt nil zurück, wenn in iCloud noch kein Stand liegt.
    private func mergedSyncedList<T: Identifiable & Codable & Equatable>(
        local: [T], deleted: inout Set<UUID>, key: String, routeKey: ((T) -> String)? = nil
    ) -> [T]? where T.ID == UUID {
        guard let data = icloud.data(forKey: key),
              let remote = try? JSONDecoder().decode(SyncedList<T>.self, from: data) else { return nil }
        deleted.formUnion(remote.deleted)
        var merged = local.filter { !deleted.contains($0.id) }
        for item in remote.items where !deleted.contains(item.id) {
            if let i = merged.firstIndex(where: { $0.id == item.id }) {
                merged[i] = item
            } else {
                merged.append(item)
            }
        }
        if let routeKey {
            var winners: [String: T] = [:]
            for item in merged {
                let k = routeKey(item)
                if let w = winners[k] {
                    if item.id.uuidString < w.id.uuidString {
                        deleted.insert(w.id)
                        winners[k] = item
                    } else {
                        deleted.insert(item.id)
                    }
                } else {
                    winners[k] = item
                }
            }
            merged = merged.filter { winners[routeKey($0)]?.id == $0.id }
        }
        return merged
    }

    /// Gleicher Inhalt unabhängig von der Reihenfolge – verhindert endloses Hin-und-her-Speichern.
    private func sameItems<T: Identifiable & Equatable>(_ a: [T], _ b: [T]) -> Bool where T.ID == UUID {
        guard a.count == b.count else { return false }
        let byID = Dictionary(b.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return a.allSatisfy { byID[$0.id] == $0 }
    }

    private func mergeFavoritesFromiCloud() {
        guard isSyncEnabled else { return }
        guard let merged = mergedSyncedList(
            local: favorites, deleted: &deletedFavoriteIDs, key: Self.favoritesSyncKey,
            routeKey: { "\($0.from.trimmingCharacters(in: .whitespaces).lowercased())→\($0.to.trimmingCharacters(in: .whitespaces).lowercased())" }
        ) else {
            pushToiCloud(favorites, deleted: deletedFavoriteIDs, key: Self.favoritesSyncKey)   // iCloud noch leer
            return
        }
        persistIDs(deletedFavoriteIDs, key: Self.deletedFavoritesKey)
        if !sameItems(merged, favorites) { favorites = merged }   // didSet speichert & pusht
    }

    private func mergeRecurringTripsFromiCloud() {
        guard isSyncEnabled else { return }
        guard let merged = mergedSyncedList(
            local: recurringTrips, deleted: &deletedRecurringTripIDs, key: Self.recurringTripsSyncKey
        ) else {
            pushToiCloud(recurringTrips, deleted: deletedRecurringTripIDs, key: Self.recurringTripsSyncKey)
            return
        }
        persistIDs(deletedRecurringTripIDs, key: Self.deletedRecurringTripsKey)
        if !sameItems(merged, recurringTrips) { recurringTrips = merged }
    }

    // MARK: - iCloud-Sync aktivieren (Pro-Feature)
    /// Wird aufgerufen sobald isPro = true wird. Aktiviert iCloud-Sync und führt
    /// einen initialen Merge durch, damit alle Geräte den gleichen Datenstand haben.
    func enableSync() {
        guard !isSyncEnabled else { return }
        isSyncEnabled = true
        AppLogger.shared.logData("iCloud-Sync aktiviert (Pro) – Abgleich v2: Löschungen & Änderungen")
        // Kein blindes Hochladen: der Abgleich unten führt erst iCloud und lokal zusammen
        // und lädt danach nur das hoch, was iCloud noch fehlt.
        icloud.synchronize()
        // Nach kurzer Verzögerung iCloud-Daten zusammenführen
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.mergeFromiCloud()
        }
    }
}

private extension Double {
    func ifZero(_ fallback: Double) -> Double { self == 0 ? fallback : self }
    func ifZeroAllowed(_ fallback: Double) -> Double { self == 0 ? fallback : self }
}

// MARK: - Verpflegungsberechnung mit Fahrzeit
extension DataStore {

    /// Verpflegungspauschale für Tage mit nur Fahrten (kein MealEntry).
    func mealAllowanceForTripsOnly(_ dayTrips: [Trip]) -> Double {
        guard allowanceForTripsOnly else { return 0 }
        guard let refDate = dayTrips.first?.date else { return 0 }
        let cal = Calendar.current
        let allDayTrips = trips.filter { cal.isDate($0.date, inSameDayAs: refDate) && $0.isBusinessRelated }
        let totalH = totalWorkHoursForTripsOnly(allDayTrips)
        guard totalH > 0 else { return 0 }

        if mealMode == .gesetzlich {
            let (dayR, _) = legalRates(for: .inland)
            return totalH > 8 ? dayR : 0
        }

        let rates = mealRates(for: .inland)
        let homeAddress = local.string(forKey: "homeAddress")
            ?? UserDefaults.standard.string(forKey: "homeAddress") ?? ""
        let returnsHome = !homeAddress.isEmpty &&
            allDayTrips.contains { $0.to.localizedCaseInsensitiveContains(homeAddress) }
        let endsLate = allDayTrips.compactMap { $0.endTime }.contains { d in
            let h = cal.component(.hour, from: d); let m = cal.component(.minute, from: d)
            return h > 19 || (h == 19 && m >= 30)
        }
        switch totalH {
        case ..<3:  return rates.rate1to3
        case ..<6:  return rates.rate3to6
        default:    return (returnsHome && !endsLate) ? rates.rate3to6 : rates.rate6plus
        }
    }

    func totalWorkHoursForTripsOnly(_ dayTrips: [Trip]) -> Double {
        // Summe der einzelnen Fahrtzeiten (nicht Spanne von erster bis letzter Fahrt)
        let timed = dayTrips.filter { $0.startTime != nil && $0.endTime != nil }
        if !timed.isEmpty {
            return timed.reduce(0.0) { acc, trip in
                acc + max(0, trip.endTime!.timeIntervalSince(trip.startTime!) / 3600.0)
            }
        }
        // Fallback: nur fahrzeitText summieren
        return dayTrips.reduce(0.0) { acc, trip in
            guard let text = trip.fahrzeitText ?? trip.durationText, !text.isEmpty else { return acc }
            return acc + parseFahrzeitText(text)
        }
    }

    func adjustedMealAllowance(for meal: MealEntry) -> Double {
        if mealMode == .gesetzlich { return effectiveAllowance(for: meal) }
        let totalH = totalWorkHours(for: meal)
        let rates = mealRates(for: meal.region)

        // Wenn Zielort einer Fahrt des gleichen Tages = Heimatort:
        // Kein Abendessen abzugsfähig → nur 50 % Pauschale (rate3to6), auch bei ≥ 6 h.
        let homeAddress = local.string(forKey: "homeAddress")
            ?? UserDefaults.standard.string(forKey: "homeAddress")
            ?? ""
        let cal = Calendar.current
        let dayTrips = trips.filter { cal.isDate($0.date, inSameDayAs: meal.date) && $0.isBusinessRelated }

        let returnsHome: Bool = !homeAddress.isEmpty &&
            dayTrips.contains { $0.to.localizedCaseInsensitiveContains(homeAddress) }

        // Volle Pauschale gilt wieder, wenn Reiseende ≥ 19:30 Uhr
        let endsLate: Bool = {
            var endCandidates: [Date] = dayTrips.compactMap { $0.endTime }
            endCandidates.append(meal.endTime)
            return endCandidates.contains { date in
                let h = cal.component(.hour,   from: date)
                let m = cal.component(.minute, from: date)
                return h > 19 || (h == 19 && m >= 30)
            }
        }()

        let raw: Double
        if meal.weekendAwayOnly {
            // "Wochenende" (unterwegs/nicht zuhause, nicht gearbeitet): immer volle Tagespauschale
            raw = rates.rate6plus
        } else {
            switch totalH {
            case ..<3:  raw = rates.rate1to3
            case ..<6:  raw = rates.rate3to6
            default:    raw = (returnsHome && !endsLate) ? rates.rate3to6 : rates.rate6plus
            }
        }
        return max(0, raw - meal.breakfastAmount) + meal.ownBreakfastAmount
    }

    func totalWorkHours(for meal: MealEntry) -> Double {
        // Wenn Fahrten explizit ausgeschlossen: nur eigene Arbeitszeit
        if meal.excludeTrips { return meal.hours }

        let cal = Calendar.current
        let dayTrips = trips.filter { cal.isDate($0.date, inSameDayAs: meal.date) && $0.isBusinessRelated }
        // Alle MealEntries des gleichen Tages einbeziehen – nicht nur den aktuellen. Der
        // übergebene Eintrag selbst wird dabei durch seinen aktuellen Stand ersetzt (statt
        // über seine id aus den gespeicherten Einträgen übernommen zu werden): Beim Anlegen
        // einer neuen Verpflegung ist er noch gar nicht in `meals` enthalten (seine eigene
        // Arbeitszeit würde sonst komplett fehlen, siehe Rupprecht-Meldung "Pauschale 0,00 €
        // trotz 15 Stunden"), beim Bearbeiten einer bestehenden sonst nur mit dem alten,
        // noch nicht gespeicherten Stand doppelt gezählt.
        var dayMeals = meals.filter { cal.isDate($0.date, inSameDayAs: meal.date) && !$0.excludeTrips && $0.id != meal.id }
        dayMeals.append(meal)

        // Früher gab es im Fahrtenbuchmodus eine abweichende Spannen-Berechnung (früheste
        // Abfahrt des Tages bis spätestes Arbeitsende), die bei mehreren, zeitlich nicht
        // zusammenhängenden Fahrten am selben Tag (z. B. eine Vormittagsfahrt unabhängig von
        // einer Abendschicht) völlig überhöhte Gesamtstunden ergab. Jetzt einheitlich in beiden
        // Modi: einfache Summe statt Spanne, keine automatische Lückenüberbrückung mehr.

        // Summe aller Arbeitszeiten des Tages
        let workH = dayMeals.reduce(0.0) { $0 + $1.hours }

        // Summe der einzelnen Fahrtzeiten (nicht Spanne von erster bis letzter Fahrt)
        let tripsWithTimes = dayTrips.filter { $0.startTime != nil && $0.endTime != nil }
        let tripH = tripsWithTimes.reduce(0.0) { acc, trip in
            acc + max(0, trip.endTime!.timeIntervalSince(trip.startTime!) / 3600.0)
        }

        // Fahrten ohne Zeitstempel: explizit eingetragene Fahrzeit addieren
        let tripsWithoutTimes = dayTrips.filter { $0.startTime == nil || $0.endTime == nil }
        let extraH = tripsWithoutTimes.reduce(0.0) { acc, trip in
            guard let text = trip.fahrzeitText, !text.isEmpty else { return acc }
            return acc + parseFahrzeitText(text)
        }
        return workH + tripH + extraH
    }

    private func parseFahrzeitText(_ text: String) -> Double {
        var h = 0.0
        if let r = text.range(of: "([0-9]+)h", options: .regularExpression) {
            h += Double(String(text[r]).filter { $0.isNumber }) ?? 0
        }
        if let r = text.range(of: "([0-9]+)\\s*min", options: .regularExpression) {
            h += (Double(String(text[r]).filter { $0.isNumber }) ?? 0) / 60.0
        }
        return h
    }
}
