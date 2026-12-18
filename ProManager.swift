import SwiftUI
import Combine
import StoreKit

@MainActor
class ProManager: ObservableObject {
    @Published var isPro: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var hasFahrtenbuchSubscription: Bool = false
    @Published var proPurchaseDate: Date? = nil

    @Published var googleApiKey: String {
        didSet { UserDefaults.standard.set(googleApiKey, forKey: "googleApiKey") }
    }

    nonisolated static let productID = "Thomas.Fahrtkosten.pro"
    nonisolated static let monthlyProductID = "Thomas.Fahrtkosten.fahrtenbuchplus.monat"
    nonisolated static let yearlyProductID = "Thomas.Fahrtkosten.fahrtenbuchplus.jahr"

    // ── Fahrtenbuch-Plus-Stichtag ────────────────────────────────────────────
    // Pro und Fahrtenbuch Plus sind ab diesem Stichtag zwei getrennte Stufen: Pro deckt alles
    // außer dem Fahrtenbuchmodus ab, Fahrtenbuch Plus schaltet ausschließlich den
    // Fahrtenbuchmodus frei. Wer Pro vor diesem Zeitpunkt gekauft hat, behält den
    // Fahrtenbuchmodus als Teil des bereits bezahlten Pro-Kaufs (Grandfathering), ohne Plus
    // zusätzlich zu brauchen. Von Tom fix auf den 21.12.2026 gesetzt.
    private nonisolated static let fahrtenbuchPlusCutoffDate: Date = {
        var c = DateComponents()
        c.year = 2026; c.month = 12; c.day = 21; c.hour = 23; c.minute = 59
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar(identifier: .gregorian).date(from: c)!
    }()

    // ── Grandfathering-Stichtag ─────────────────────────────────────────────
    // Alles, was VOR diesem Zeitpunkt aus dem App Store geladen wurde, war die
    // 8,99 €-Bezahlversion. Auf das Datum/Uhrzeit setzen, an dem 1.17.26 (Build 49)
    // im Store live ging. Lieber etwas später ansetzen als zu früh – ein
    // Neukunde, der versehentlich als Bestandskäufer durchgeht, kostet 6,99 €;
    // ein Bestandskäufer, der zahlen soll, kostet eine 1-Stern-Bewertung.
    private static let freemiumCutoffDate: Date = {
        var c = DateComponents()
        c.year = 2026; c.month = 9; c.day = 3; c.hour = 23; c.minute = 59
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar(identifier: .gregorian).date(from: c)!
    }()
    // Erster Build mit In-App-Kauf. Auf iOS ist originalAppVersion die
    // CFBundleVersion (Build-Nummer), nicht die Marketing-Version.
    private static let firstFreemiumBuild = 49

    /// Reine Vergleichsfunktion, damit sich das Grandfathering ohne StoreKit testen lässt.
    nonisolated static func fahrtenbuchAccessGranted(hasSubscription: Bool, proPurchaseDate: Date?) -> Bool {
        hasSubscription || (proPurchaseDate.map { $0 < fahrtenbuchPlusCutoffDate } ?? false)
    }

    var fahrtenbuchAccessGranted: Bool {
        Self.fahrtenbuchAccessGranted(hasSubscription: hasFahrtenbuchSubscription, proPurchaseDate: proPurchaseDate)
    }

    // Nicht `private`, damit Kontexte außerhalb der View-Hierarchie (z. B. App-Intents, die
    // ohne eine laufende ProManager-Instanz auskommen müssen) denselben Legacy-Status ohne
    // doppelte String-Literale lesen können (siehe FahrtkostenIntents.swift).
    nonisolated static let legacyKey = "legacyPurchaser"
    nonisolated static let legacyPurchaseDateKey = "legacyPurchaseDate"

    // ── Standalone-Zugriffsprüfungen ohne laufende Instanz ───────────────────
    // App-Intents (Kurzbefehl-Automation) und CarPlaySceneDelegate laufen außerhalb der
    // View-Hierarchie und haben keinen @EnvironmentObject-Zugriff auf eine ProManager-Instanz.
    // `Transaction.currentEntitlements` lässt sich aber auch ohne laufende Instanz direkt
    // abfragen (liest lokal, kein Netzwerk nötig) – gleiche Logik wie `refreshStatus()`, nur
    // als reine, zustandslose Abfrage für solche Kontexte.
    nonisolated static func proAccessGrantedStandalone() async -> Bool {
        if await isTestFlightOrSandbox() { return true }
        if UserDefaults.standard.bool(forKey: legacyKey) { return true }
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let tx) = result, tx.productID == productID else { continue }
            return true
        }
        return false
    }

    nonisolated static func fahrtenbuchPlusAccessGrantedStandalone() async -> Bool {
        if await isTestFlightOrSandbox() { return true }
        if UserDefaults.standard.bool(forKey: legacyKey) {
            let date = UserDefaults.standard.object(forKey: legacyPurchaseDateKey) as? Date
            if fahrtenbuchAccessGranted(hasSubscription: false, proPurchaseDate: date) { return true }
        }
        var hasSubscription = false
        var proPurchaseDate: Date? = nil
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let tx) = result else { continue }
            switch tx.productID {
            case productID: proPurchaseDate = tx.originalPurchaseDate
            case monthlyProductID, yearlyProductID: hasSubscription = true
            default: break
            }
        }
        return fahrtenbuchAccessGranted(hasSubscription: hasSubscription, proPurchaseDate: proPurchaseDate)
    }

    private var updates: Task<Void, Never>? = nil

    init() {
        self.googleApiKey = UserDefaults.standard.string(forKey: "googleApiKey") ?? ""
        // Bestandskäufer (Festpreis-Käufer vor Freemium-Umstellung) immer freischalten
        if UserDefaults.standard.bool(forKey: Self.legacyKey) {
            self.isPro = true
        }
        #if DEBUG
        if Self.debugForcePro { self.isPro = true }
        #endif
        updates = listenForTransactions()
        Task { await refreshStatus() }
    }

    deinit { updates?.cancel() }

    // ── Kaufstatus laden ─────────────────────────────────────────────────────
    #if DEBUG
    /// Nur Entwicklungs-Builds: Start-Argument `-debugForcePro YES` (Xcode: Scheme → Run → Arguments)
    /// schaltet Pro an, ohne Kauf – z. B. um den iCloud-Abgleich auf Testgeräten zu prüfen.
    private static var debugForcePro: Bool { UserDefaults.standard.bool(forKey: "debugForcePro") }
    #endif

    /// TestFlight- (und lokale Xcode-/Sandbox-)Installationen bekommen immer vollen Zugriff,
    /// unabhängig von echten Käufen: Beta-Tester sollen nicht erst eine – wenn auch kostenlose –
    /// StoreKit-Sandbox-Transaktion durchführen müssen, nur um eine Funktion zu testen ("alles in
    /// TestFlight muss funktionieren", Tom 2026-12-18). `AppTransaction.environment` ist dafür
    /// Apples vorgesehener, nicht veralteter Weg (TestFlight liefert `.sandbox`, ein lokaler
    /// Xcode-Build `.xcode`; beides unabhängig von DEBUG/RELEASE, da TestFlight-Builds im
    /// Release-Modus laufen).
    nonisolated static func isTestFlightOrSandbox() async -> Bool {
        guard case .verified(let appTx) = try? await AppTransaction.shared else { return false }
        return appTx.environment != .production
    }

    func refreshStatus() async {
        #if DEBUG
        if Self.debugForcePro { isPro = true; return }
        #endif
        if await Self.isTestFlightOrSandbox() {
            isPro = true
            hasFahrtenbuchSubscription = true
            return
        }
        // 1. Bestandskäufer über App-Store-Kaufbeleg erkennen
        if let legacyDate = await checkLegacyPurchase() {
            isPro = true
            proPurchaseDate = legacyDate
            return
        }
        // 2. In-App-Käufe prüfen (Pro + Fahrtenbuch Plus, unabhängig voneinander)
        var foundPro = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let tx) = result else { continue }
            switch tx.productID {
            case Self.productID:
                foundPro = true
                proPurchaseDate = tx.originalPurchaseDate
            case Self.monthlyProductID, Self.yearlyProductID:
                hasFahrtenbuchSubscription = true
            default: break
            }
        }
        if foundPro {
            isPro = true
        } else if !UserDefaults.standard.bool(forKey: Self.legacyKey) {
            // 3. Weder noch – aber ein einmal gesetztes Legacy-Flag bleibt bestehen
            isPro = false
        }
    }

    // ── Bestandskäufer-Prüfung (AppTransaction) ──────────────────────────────
    /// Liefert das Kaufdatum, wenn der Nutzer die App als Bezahl-App gekauft hat, sonst nil.
    /// Ergebnis wird in UserDefaults gecacht, damit spätere Starts auch offline
    /// funktionieren.
    @discardableResult
    private func checkLegacyPurchase(refresh: Bool = false) async -> Date? {
        if UserDefaults.standard.bool(forKey: Self.legacyKey) {
            return UserDefaults.standard.object(forKey: Self.legacyPurchaseDateKey) as? Date ?? .distantPast
        }

        do {
            let result = refresh
                ? try await AppTransaction.refresh()
                : try await AppTransaction.shared
            guard case .verified(let appTx) = result else { return nil }

            let boughtBeforeCutoff = appTx.originalPurchaseDate < Self.freemiumCutoffDate
            let boughtOnOldBuild = (Int(appTx.originalAppVersion) ?? Int.max) < Self.firstFreemiumBuild

            if boughtBeforeCutoff || boughtOnOldBuild {
                UserDefaults.standard.set(true, forKey: Self.legacyKey)
                UserDefaults.standard.set(appTx.originalPurchaseDate, forKey: Self.legacyPurchaseDateKey)
                return appTx.originalPurchaseDate
            }
        } catch {
            // Kein Beleg verfügbar (z.B. offline beim allerersten Start) –
            // Nutzer wird NICHT gesperrt-markiert, Prüfung läuft beim nächsten
            // Start / bei "Wiederherstellen" erneut.
        }
        return nil
    }

    // ── Kaufen ───────────────────────────────────────────────────────────────
    func purchase() async {
        await purchase(productID: Self.productID)
    }

    func purchase(productID: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let products = try await Product.products(for: [productID])
            guard let product = products.first else {
                errorMessage = "Produkt nicht verfügbar."; return
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let tx) = verification {
                    await tx.finish()
                    apply(tx)
                }
            case .userCancelled: break
            case .pending: errorMessage = "Zahlung ausstehend."
            @unknown default: break
            }
        } catch {
            errorMessage = "Kauf fehlgeschlagen: \(error.localizedDescription)"
        }
    }

    private func apply(_ tx: StoreKit.Transaction) {
        switch tx.productID {
        case Self.productID:
            isPro = true
            proPurchaseDate = tx.originalPurchaseDate
        case Self.monthlyProductID, Self.yearlyProductID:
            hasFahrtenbuchSubscription = true
        default: break
        }
    }

    // ── Wiederherstellen ─────────────────────────────────────────────────────
    func restore() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        // Zuerst Bestandskäufer-Prüfung mit frischem Beleg vom App Store
        if let legacyDate = await checkLegacyPurchase(refresh: true) {
            isPro = true
            proPurchaseDate = legacyDate
            return
        }
        do {
            try await AppStore.sync()
            await refreshStatus()
            if !isPro && !hasFahrtenbuchSubscription { errorMessage = "Kein Kauf gefunden." }
        } catch {
            errorMessage = "Fehler: \(error.localizedDescription)"
        }
    }

    // ── Transaktions-Updates im Hintergrund ──────────────────────────────────
    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached {
            for await result in StoreKit.Transaction.updates {
                if case .verified(let tx) = result {
                    await MainActor.run { self.apply(tx) }
                    await tx.finish()
                }
            }
        }
    }
}
