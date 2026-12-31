import SwiftUI
import Combine

// MARK: - Settings Environment Key
class SettingsController: ObservableObject {
    @Published var showSettings = false
    @Published var showOdometerCapture = false
}

// MARK: - Tab Definition

private enum AppTab: Int, CaseIterable {
    case fahrten, arbeitszeit, uebernachtung, kfzKosten, uebersicht, statistik, suche

    func localizedLabel(_ lm: LocalizationManager) -> String {
        switch self {
        case .fahrten:       return lm.t("tab.fahrten")
        case .arbeitszeit:   return lm.t("tab.arbeitszeit")
        case .uebernachtung: return lm.t("tab.uebernachtung")
        case .kfzKosten:     return lm.t("tab.kfz")
        case .uebersicht:    return lm.t("tab.overview")
        case .statistik:     return lm.t("tab.statistik")
        case .suche:         return lm.t("tab.search")
        }
    }

    var icon: String {
        switch self {
        case .fahrten:       return "car.fill"
        case .arbeitszeit:   return "clock.fill"
        case .uebernachtung: return "bed.double.fill"
        case .kfzKosten:     return "wrench.and.screwdriver.fill"
        case .uebersicht:    return "list.bullet.rectangle.portrait.fill"
        case .statistik:     return "chart.bar.fill"
        case .suche:         return "magnifyingglass"
        }
    }
}

// MARK: - ContentView

struct ContentView: View {
    @StateObject private var store              = DataStore()
    @StateObject private var settingsController = SettingsController()
    @StateObject private var backupMgr          = BackupManager()
    @EnvironmentObject var lm: LocalizationManager
    @EnvironmentObject var proMgr: ProManager

    @AppStorage("contentView.selectedTab") private var selectedTab: AppTab = .fahrten
    @AppStorage("kmRateHinweis2026Gezeigt") private var kmRateHinweisGezeigt = false
    @State private var showKmRateHinweis = false

    var body: some View {
        VStack(spacing: 0) {
            // Active tab content
            ZStack {
                FahrtenView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .fahrten ? 1 : 0)
                    .allowsHitTesting(selectedTab == .fahrten)

                ArbeitszeitView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .arbeitszeit ? 1 : 0)
                    .allowsHitTesting(selectedTab == .arbeitszeit)

                UebernachtungView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .uebernachtung ? 1 : 0)
                    .allowsHitTesting(selectedTab == .uebernachtung)

                KFZKostenView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .kfzKosten ? 1 : 0)
                    .allowsHitTesting(selectedTab == .kfzKosten)

                UebersichtView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .uebersicht ? 1 : 0)
                    .allowsHitTesting(selectedTab == .uebersicht)

                SearchView()
                    .environmentObject(store)
                    .environmentObject(settingsController)
                    .environmentObject(lm)
                    .opacity(selectedTab == .suche ? 1 : 0)
                    .allowsHitTesting(selectedTab == .suche)

                StatistikView()
                    .environmentObject(store)
                    .environmentObject(lm)
                    .opacity(selectedTab == .statistik ? 1 : 0)
                    .allowsHitTesting(selectedTab == .statistik)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
                .environmentObject(lm)
        }
        .ignoresSafeArea(edges: .bottom)
        .tint(.blue)
        .onReceive(NotificationCenter.default.publisher(for: .watchDidSaveTrip)) { _ in
            store.reloadFromWatch()
            WatchSessionManager.shared.sendContextToWatch()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Greift z. B. wenn die App durch eine Hintergrund-Automation (Kurzbefehl/CarPlay)
            // gestartet wurde und onAppear deshalb den Abgleich übersprungen hat – sobald der
            // Nutzer die App dann wirklich öffnet, holt diese Benachrichtigung ihn nach.
            // enableSync() ist durch die eigene isSyncEnabled-Prüfung ungefährlich mehrfach
            // aufrufbar.
            if proMgr.isPro {
                store.enableSync()
                backupMgr.runAutomaticBackupIfDue(store: store)
            }
        }
        .alert("Speicherhinweis", isPresented: Binding(
            get: { store.storageWarning != nil },
            set: { if !$0 { store.storageWarning = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(store.storageWarning ?? "")
        }
        .sheet(isPresented: $settingsController.showSettings) {
            EinstellungenView()
                .environmentObject(store)
                .environmentObject(lm)
        }
        .sheet(isPresented: $settingsController.showOdometerCapture) {
            OdometerPhotoCaptureView()
                .environmentObject(store)
        }
        .onReceive(NotificationCenter.default.publisher(for: .openOdometerCapture)) { _ in
            settingsController.showOdometerCapture = true
        }
        .onAppear {
            AppLogger.shared.logData("Pro-Status beim Start: \(proMgr.isPro ? "Pro" : "nicht Pro – iCloud-Abgleich aus")")
            // Der iCloud-Abgleich (mergeFromiCloud) blockiert kurz spürbar den Haupt-Thread
            // (siehe Kommentar bei lastPushedData in DataStore.swift) – bei einem Start im
            // Hintergrund (z. B. Kurzbefehl-/CarPlay-Automation) würde das genau in das knappe
            // Zeitfenster hineinlaufen, das die GPS-Aufzeichnung zum Start braucht. Automationen
            // schreiben ihre eigenen Daten ohnehin direkt und unabhängig von diesem Abgleich nach
            // iCloud (siehe IntentDataAccess.saveTrips in FahrtkostenIntents.swift), daher lohnt
            // sich der Abgleich hier erst, wenn jemand die App wirklich ansieht – siehe
            // didBecomeActiveNotification oben.
            if proMgr.isPro, UIApplication.shared.applicationState != .background {
                store.enableSync()
                backupMgr.runAutomaticBackupIfDue(store: store)
            }
            store.retryMissingTSATimestamps()
            guard !kmRateHinweisGezeigt else { return }
            kmRateHinweisGezeigt = true
            showKmRateHinweis = true
        }
        .onChange(of: proMgr.isPro) { _, isPro in
            AppLogger.shared.logData("Pro-Status geändert: \(isPro ? "Pro" : "nicht Pro")")
            // isPro steht beim Start zunächst auf false und wird erst nach der asynchronen
            // StoreKit-Prüfung in refreshStatus() aktualisiert (siehe ProManager.init) – ohne den
            // Aufruf hier würde das automatische Backup in onAppear/didBecomeActiveNotification in
            // genau diesem (häufigen) Fall übersprungen und nie nachgeholt.
            if isPro {
                store.enableSync()
                backupMgr.runAutomaticBackupIfDue(store: store)
            }
        }
        .onChange(of: proMgr.fahrtenbuchAccessGranted) { _, granted in
            guard !granted else { return }
            if store.fahrtenbuchModusEnabled {
                AppLogger.shared.logData("Fahrtenbuch-Plus-Zugriff verloren, Fahrtenbuchmodus deaktiviert")
                store.fahrtenbuchModusEnabled = false
            }
            let ud = UserDefaults.standard
            if ud.bool(forKey: "gpsLightModeEnabled") {
                AppLogger.shared.logData("Fahrtenbuch-Plus-Zugriff verloren, GPS-light deaktiviert")
                ud.set(false, forKey: "gpsLightModeEnabled")
            }
            if ud.bool(forKey: "ibeaconAutomatikEnabled") {
                AppLogger.shared.logData("Fahrtenbuch-Plus-Zugriff verloren, iBeacon-Automatik deaktiviert")
                ud.set(false, forKey: "ibeaconAutomatikEnabled")
                LocationTracker.shared.updateBeaconMonitoring()
            }
        }
        .alert("Kilometerpauschale angehoben", isPresented: $showKmRateHinweis) {
            Button("Zu den Einstellungen") { settingsController.showSettings = true }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Der gesetzliche Standardwert für die Kilometerpauschale wurde zum 1. Januar 2026 von 0,30 € auf 0,38 € pro km angehoben (§ 9 Abs. 1 Nr. 4a EStG). Dein hinterlegter Wert (\(store.kmRate.formatted(.number.precision(.fractionLength(2)))) €/km) wurde nicht automatisch geändert – du kannst ihn bei Bedarf in den Einstellungen anpassen.")
        }
    }
}

// MARK: - Custom Tab Bar

private struct CustomTabBar: View {
    @Binding var selectedTab: AppTab
    @EnvironmentObject var lm: LocalizationManager

    private var safeAreaBottom: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    TabBarButton(tab: tab, label: tab.localizedLabel(lm), isSelected: selectedTab == tab) {
                        selectedTab = tab
                    }
                }
            }
            .padding(.top, 6)
            .padding(.bottom, safeAreaBottom + 2)
            .background(.bar)
        }
    }
}

private struct TabBarButton: View {
    let tab: AppTab
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: tab.icon)
                    .font(.system(size: 17, weight: .medium))
                    .frame(height: 20)
                Text(label)
                    .font(.system(size: 9, weight: .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundColor(isSelected ? .blue : Color(.label).opacity(0.5))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
