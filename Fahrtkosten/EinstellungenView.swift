import SwiftUI
import WebKit

// MARK: - Einstellungen
struct EinstellungenView: View {
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var lm: LocalizationManager
    @EnvironmentObject var proMgr: ProManager
    @Environment(\.dismiss) private var dismiss

    @State private var kmRateStr          = ""
    @State private var inlandMeal1to3Str  = ""
    @State private var inlandMeal3to6Str  = ""
    @State private var inlandMeal6plusStr = ""
    @State private var swissMeal1to3Str   = ""
    @State private var swissMeal3to6Str   = ""
    @State private var swissMeal6plusStr  = ""
    @State private var eurChfRateStr         = ""
    @State private var abroadMeal1to3Str  = ""
    @State private var abroadMeal3to6Str  = ""
    @State private var abroadMeal6plusStr = ""
    @State private var legalAbroadDayStr     = ""
    @State private var legalAbroadFullDayStr = ""
    @State private var hotelFlatStr       = ""
    @State private var breakfastFlatStr   = ""
    @State private var monteurszulageInlandStr  = ""
    @State private var monteurszulageSchweizStr = ""
    @State private var monteurszulageAuslandStr = ""
    @State private var werkOrtStr = ""
    @State private var wochenendzulageInlandStr  = ""
    @State private var wochenendzulageSchweizStr = ""
    @State private var wochenendzulageAuslandStr = ""

    @State private var showResetAlert       = false
    @State private var showDeleteAllAlert   = false
    @State private var showRestoreAlert     = false
    @State private var showDatenschutz          = false
    @State private var showAppInfo              = false
    @State private var showImpressum            = false
    @State private var showVersionHistory       = false
    @State private var showBedienungshilfen     = false
    @State private var showBackupPicker     = false
    @State private var showBackupFolderPicker = false
    @State private var showProUpgrade       = false
    @State private var showFahrtenbuchPlusUpgrade = false
    @State private var showFahrtenbuchDisableWarning = false
    @State private var showFeedback         = false
    @State private var showLogViewer        = false
    @State private var logClearConfirm      = false

    @State private var bannerMessage: String?
    @State private var bannerIsError = false

    @StateObject private var backupMgr = BackupManager()

    @AppStorage("preferredColorScheme") private var colorSchemePref: String = "system"
    @AppStorage("fahrtenbuchZeigeUhrzeiten") private var fahrtenbuchZeigeUhrzeiten: Bool = false
    @AppStorage("swipeLeading1")       private var swipeLeading1:  String = "delete"
    @AppStorage("swipeTrailing1")      private var swipeTrailing1: String = "edit"
    @AppStorage("swipeTrailing2")      private var swipeTrailing2: String = "duplicate"
    @AppStorage("swipeLeading1Color")  private var swipeLeading1Color:  String = "red"
    @AppStorage("swipeTrailing1Color") private var swipeTrailing1Color: String = "orange"
    @AppStorage("swipeTrailing2Color") private var swipeTrailing2Color: String = "blue"
    @AppStorage("homeAddress")             private var homeAddress: String = ""
    @AppStorage("carPlayAutoStartGPS")     private var carPlayAutoStartGPS: Bool = false
    @AppStorage("gpsLightModeEnabled")     private var gpsLightModeEnabled: Bool = false
    @AppStorage("ibeaconAutomatikEnabled") private var ibeaconAutomatikEnabled: Bool = false
    @AppStorage("ibeaconUUID")             private var ibeaconUUID: String = ""
    @AppStorage("ibeaconMajor")            private var ibeaconMajor: String = ""
    @AppStorage("ibeaconMinor")            private var ibeaconMinor: String = ""
    @AppStorage("ibeaconProximityCheckEnabled") private var ibeaconProximityCheckEnabled: Bool = false
    @AppStorage(BackupManager.autoBackupIntervalKey) private var autoBackupIntervalDays: Int = 7
    @AppStorage(BackupManager.keepCountKey) private var autoBackupKeepCount: Int = 10
    @AppStorage("defaultFuelType")         private var defaultFuelType: String = "e10"
    // Preis pro Kraftstoffart
    @AppStorage("defaultFuelPrice.e5")     private var priceE5: String = ""
    @AppStorage("defaultFuelPrice.e10")    private var priceE10: String = ""
    @AppStorage("defaultFuelPrice.diesel") private var priceDiesel: String = ""
    @AppStorage("defaultFuelPrice.elektro")private var priceElektro: String = ""
    @AppStorage("defaultFuelPrice.hybrid") private var priceHybrid: String = ""
    // Verbrauch pro Kraftstoffart
    @AppStorage("defaultConsumption.e5")     private var consumptionE5: String = ""
    @AppStorage("defaultConsumption.e10")    private var consumptionE10: String = ""
    @AppStorage("defaultConsumption.diesel") private var consumptionDiesel: String = ""
    @AppStorage("defaultConsumption.elektro")private var consumptionElektro: String = ""
    @AppStorage("defaultConsumption.hybrid") private var consumptionHybrid: String = ""

    // Computed helpers für aktuell gewählte Kraftstoffart
    private var currentPriceBinding: Binding<String> {
        switch defaultFuelType {
        case "e5":      return $priceE5
        case "diesel":  return $priceDiesel
        case "elektro": return $priceElektro
        case "hybrid":  return $priceHybrid
        default:        return $priceE10
        }
    }
    private var currentConsumptionBinding: Binding<String> {
        switch defaultFuelType {
        case "e5":      return $consumptionE5
        case "diesel":  return $consumptionDiesel
        case "elektro": return $consumptionElektro
        case "hybrid":  return $consumptionHybrid
        default:        return $consumptionE10
        }
    }

    // Aufklappbare Sections
    @State private var expandRates   = false
    @State private var expandMeals   = false
    @State private var expandMonteurszulage = false
    @State private var expandWochenendzulage = false
    @State private var expandFahrtenbuch = false
    @State private var expandHotel   = false
    @State private var expandFuel    = false
    @State private var expandSwipe   = false
    @State private var expandBackup  = false
    @State private var expandInfo    = false
    @State private var expandBeacon  = false
    @State private var expandProto   = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            Form {
                collapsibleRates
                homeAddressSection
                gpsSection
                collapsibleBeacon
                collapsibleFuel
                collapsibleMeals
                collapsibleMonteurszulage
                collapsibleWochenendzulage
                collapsibleFahrtenbuch
                collapsibleHotel
                profilSection
                resetSection
                backupSection
                deleteSection
                languageSection
                appearanceSection
                swipeSection
                infoSection
                protokollSection
                platformSection
            }
            .safeAreaInset(edge: .top) { bannerView }
            .animation(.spring(response: 0.3), value: bannerMessage)
            .navigationTitle(lm.t("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(resolvedColorScheme)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("action.done")) { saveAndDismiss() }
                        .fontWeight(.regular)
                }
            }
            .onAppear { loadValues() }
            .alert(lm.t("settings.reset.title"), isPresented: $showResetAlert) {
                Button(lm.t("settings.reset.btn"), role: .destructive) { resetToDefaults() }
                Button(lm.t("action.cancel"), role: .cancel) {}
            } message: {
                Text(lm.t("settings.reset.confirm"))
            }
            .alert(lm.t("settings.delete.all.title"), isPresented: $showDeleteAllAlert) {
                Button(lm.t("settings.delete.all.btn"), role: .destructive) {
                    AppLogger.shared.logTap("Einstellungen: Alle Einträge gelöscht")
                    backupMgr.deleteAllEntries(in: store)
                    bannerMessage = lm.t("settings.all.deleted")
                    bannerIsError = false
                }
                Button(lm.t("action.cancel"), role: .cancel) {}
            } message: {
                Text(lm.t("settings.delete.confirm"))
            }
            .alert(lm.t("settings.restore.title"), isPresented: $showRestoreAlert) {
                Button(lm.t("settings.restore.btn"), role: .destructive) { showBackupPicker = true }
                Button(lm.t("action.cancel"), role: .cancel) {}
            } message: {
                Text(lm.t("settings.restore.confirm"))
            }
            .alert("Fahrtenbuchmodus deaktivieren?", isPresented: $showFahrtenbuchDisableWarning) {
                Button("Deaktivieren", role: .destructive) { store.fahrtenbuchModusEnabled = false }
                Button(lm.t("action.cancel"), role: .cancel) {}
            } message: {
                Text("Neue Fahrten werden dann nicht mehr protokolliert. Bereits protokollierte Fahrten bleiben weiterhin geschützt: Änderungen oder Löschungen daran werden auch bei deaktiviertem Modus automatisch weiter im Änderungsprotokoll festgehalten.")
            }
            .sheet(isPresented: $showProUpgrade) {
                ProUpgradeView().environmentObject(proMgr)
            }
            .sheet(isPresented: $showFahrtenbuchPlusUpgrade) {
                FahrtenbuchPlusUpgradeView().environmentObject(proMgr)
            }
            .sheet(isPresented: $showBackupPicker) {
                BackupImportPicker { url in
                    let success = backupMgr.restore(from: url, into: store)
                    if success {
                        loadValues()
                        bannerMessage = backupMgr.lastSuccess ?? "Backup wiederhergestellt"
                        bannerIsError = false
                    } else {
                        bannerMessage = backupMgr.lastError ?? "Fehler beim Wiederherstellen"
                        bannerIsError = true
                    }
                }
            }
            .sheet(isPresented: $showBackupFolderPicker) {
                BackupFolderPicker { url in
                    backupMgr.setCustomBackupFolder(url)
                    bannerMessage = backupMgr.lastSuccess ?? backupMgr.lastError
                    bannerIsError = backupMgr.lastSuccess == nil
                }
            }
        }
    }

    // MARK: - Sub-Views (aufgeteilt wegen Swift Type-Checker-Limit)

    @ViewBuilder private var bannerView: some View {
        if let msg = bannerMessage {
            HStack(spacing: 10) {
                Image(systemName: bannerIsError ? "xmark.circle.fill" : "checkmark.circle.fill")
                    .foregroundStyle(bannerIsError ? Color.red : Color.iosGreen)
                Text(msg)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Spacer()
                Button { bannerMessage = nil } label: {
                    Image(systemName: "xmark").font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    // MARK: - GPS / CarPlay
    @ViewBuilder private var gpsSection: some View {
        Section {
            Toggle(isOn: $carPlayAutoStartGPS) {
                Label(lm.t("settings.gps.carplay"), systemImage: "car.fill")
            }
            Toggle(isOn: Binding(
                get: { gpsLightModeEnabled },
                set: { newValue in
                    guard !newValue || proMgr.fahrtenbuchAccessGranted else { showFahrtenbuchPlusUpgrade = true; return }
                    gpsLightModeEnabled = newValue
                }
            )) {
                Label("GPS-light für automatische Fahrten", systemImage: "bolt.fill")
            }
        } header: {
            Text("GPS / CarPlay")
        } footer: {
            Text(lm.t("settings.gps.carplay.footer") + "\n\nGPS-light: Bei automatisch gestarteten Fahrten (CarPlay-Verbindung oder Kurzbefehl-Automation) wird nur ein Standort bei Start und einer bei Ziel erfasst, die Strecke ergibt sich als Luftlinie dazwischen, statt durchgehend aufgezeichnet zu werden. Das ist zuverlässiger und akkuschonender, besonders bei reiner Bluetooth-Automation ohne CarPlay, dafür ohne aufgezeichnete Route. Manuelles Starten über die Fahrten-Liste bleibt davon unberührt.")
        }
    }

    /// Gültige UUID-Eingabe (iOS-UUID-Textfelder liefern z. B. Groß-/Kleinschreibung oder
    /// führende/folgende Leerzeichen, die hier toleriert werden).
    private var ibeaconUUIDValid: Bool {
        UUID(uuidString: ibeaconUUID.trimmingCharacters(in: .whitespacesAndNewlines)) != nil
    }

    @ViewBuilder private var collapsibleBeacon: some View {
        Section {
            DisclosureGroup(isExpanded: $expandBeacon) {
                Toggle(isOn: Binding(
                    get: { ibeaconAutomatikEnabled },
                    set: { newValue in
                        guard !newValue || proMgr.fahrtenbuchAccessGranted else { showFahrtenbuchPlusUpgrade = true; return }
                        ibeaconAutomatikEnabled = newValue
                        if newValue { LocationTracker.shared.requestAlwaysAuthorizationIfNeeded() }
                        LocationTracker.shared.updateBeaconMonitoring()
                    }
                )) {
                    Label("iBeacon-Automatik aktivieren", systemImage: "dot.radiowaves.left.and.right")
                }
                HStack {
                    Label("Beacon-UUID", systemImage: "number")
                    Spacer()
                    TextField("z.B. E2C56DB5-DFFB-48D2-B060-D0F5A71096E0", text: $ibeaconUUID)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .onChange(of: ibeaconUUID) { _, _ in LocationTracker.shared.updateBeaconMonitoring() }
                }
                if !ibeaconUUID.isEmpty && !ibeaconUUIDValid {
                    Text("Das ist keine gültige UUID.")
                        .font(.caption2).foregroundStyle(.red)
                }
                HStack {
                    Label("Major (optional)", systemImage: "number.square")
                    Spacer()
                    TextField("optional", text: $ibeaconMajor)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        .onChange(of: ibeaconMajor) { _, _ in LocationTracker.shared.updateBeaconMonitoring() }
                }
                HStack {
                    Label("Minor (optional)", systemImage: "number.square")
                    Spacer()
                    TextField("optional", text: $ibeaconMinor)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        .onChange(of: ibeaconMinor) { _, _ in LocationTracker.shared.updateBeaconMonitoring() }
                }
                if ibeaconAutomatikEnabled {
                    Toggle(isOn: $ibeaconProximityCheckEnabled) {
                        Label("Nähe-Prüfung vor Bewegungscheck", systemImage: "scope")
                    }
                }
            } label: {
                Label("iBeacon-Automatik", systemImage: "dot.radiowaves.left.and.right")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: {
            Text("Für Autos ohne CarPlay: ein Batterie-iBeacon im Auto startet/stoppt Fahrten automatisch, zusätzlich zu einer eventuell vorhandenen Bluetooth-Kurzbefehl-Automation. Die UUID (und optional Major/Minor) findest du in der App deines Beacon-Herstellers. Gestartet wird erst, wenn nach dem Einsteigen auch tatsächlich Bewegung gemessen wird – bloßes Vorbeigehen oder Kofferraum beladen löst keine Fahrt aus. Benötigt \"Immer\"-Standortzugriff, damit das Auto auch im Hintergrund erkannt wird.\n\nWichtig: Öffne die App nach der Installation, nach einem Neustart des iPhones und nach dem Einschalten der Automatik einmal und wische sie nicht weg. Danach läuft die Aufzeichnung von selbst, auch wenn iOS die App zwischendurch beendet. Solange die Automatik eingeschaltet ist, fragt die App dafür laufend den Standort ab, was Akku kostet. Diese Positionen werden nicht gespeichert. Nur wenn iOS die App am Auto trotzdem anhält, erinnert dich eine Mitteilung ans Öffnen.\n\nNähe-Prüfung: nur aktivieren, wenn der Beacon auch bei minimaler Sendeleistung noch über die Autogrenzen hinaus erkannt wird (z. B. Auto direkt vor dem Haus). Prüft dann vor der Bewegungsmessung kurz, ob das iPhone wirklich in unmittelbarer Nähe (\"immediate\") ist, nicht nur irgendwo in Reichweite.")
        }
    }

    // MARK: - Aufklappbare Sections

    @ViewBuilder private var homeAddressSection: some View {
        Section {
            HStack {
                Label(lm.t("settings.home.address"), systemImage: "house.fill")
                    .foregroundStyle(.orange)
                Spacer()
                TextField("z.B. München", text: $homeAddress)
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(.secondary)
            }
        } footer: {
            Text(lm.t("settings.home.footer"))
        }
    }

    @ViewBuilder private var collapsibleRates: some View {
        Section {
            DisclosureGroup(isExpanded: $expandRates) {
                HStack {
                    Label(lm.t("settings.km.label"), systemImage: "car.fill")
                    Spacer()
                    TextField("0,38", text: $kmRateStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€ / km").foregroundStyle(.secondary).font(.subheadline)
                }
            } label: {
                Label(lm.t("settings.km.label"), systemImage: "car.fill")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: { Text(lm.t("settings.km.legal.footer")) }
    }

    @ViewBuilder private var collapsibleMeals: some View {
        Section {
            DisclosureGroup(isExpanded: $expandMeals) {
                // ── Umschalter Gesetzlich / Eigene Stufen ──
                Picker("Rechenmodus", selection: Binding(
                    get: { store.mealMode },
                    set: { store.mealMode = $0 }
                )) {
                    ForEach(MealMode.allCases, id: \.self) { m in Text(m.localizedName).tag(m) }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 0) {
                    if store.mealMode == .gesetzlich {
                        // ── Gesetzliche Sätze ──
                        Text("Inland (§ 9 Abs. 4a EStG)").font(.caption).foregroundStyle(.secondary)
                            .padding(.top, 8).padding(.bottom, 4)
                        legalMealRow(label: "bis 8 h (kein Anspruch)", value: "0 €", color: .gray)
                        legalMealRow(label: "> 8 h / An- & Abreisetag", value: String(format: "%.0f €", store.legalInlandDay), color: .orange)
                        legalMealRow(label: "voller Tag (24 h)", value: String(format: "%.0f €", store.legalInlandFullDay), color: .green)
                        Divider().padding(.vertical, 6)
                        Text("Schweiz").font(.caption).foregroundStyle(.secondary).padding(.bottom, 4)
                        legalMealRow(label: "bis 8 h", value: "0 CHF", color: .gray)
                        legalMealRow(label: "> 8 h / An- & Abreisetag", value: String(format: "%.0f CHF", store.legalSwissDay), color: .orange)
                        legalMealRow(label: "voller Tag (24 h)", value: String(format: "%.0f CHF", store.legalSwissFullDay), color: .green)
                        HStack {
                            Label("Kurs (EUR = … CHF)", systemImage: "arrow.left.arrow.right")
                            Spacer()
                            TextField("0,93", text: $eurChfRateStr)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text("CHF").foregroundStyle(.secondary).font(.subheadline)
                        }
                        HStack {
                            Spacer()
                            Text(chfRateStatusText).font(.caption2).foregroundStyle(.secondary)
                            Button { Task { await store.refreshEurChfRateIfNeeded(force: true) } }
                                label: { Image(systemName: "arrow.clockwise") }
                                .buttonStyle(.plain).foregroundStyle(.blue)
                        }
                        Divider().padding(.vertical, 6)
                        Text("Ausland (BMF-Tabelle \(BmfAuslandData.year))").font(.caption).foregroundStyle(.secondary).padding(.bottom, 4)
                        Menu {
                            ForEach(BmfAuslandData.sorted) { entry in
                                Button(entry.name) {
                                    store.abroadCountryName  = entry.name
                                    store.legalAbroadDay     = entry.day
                                    store.legalAbroadFullDay = entry.fullDay
                                    func fmt(_ v: Double) -> String { String(format: "%.2f", v).replacingOccurrences(of: ".", with: ",") }
                                    legalAbroadDayStr     = fmt(entry.day)
                                    legalAbroadFullDayStr = fmt(entry.fullDay)
                                }
                            }
                        } label: {
                            HStack {
                                Label(store.abroadCountryName, systemImage: "globe.europe.africa.fill")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.up.chevron.down").foregroundStyle(.secondary).font(.caption)
                            }
                        }
                        .padding(.bottom, 4)
                        mealRow(label: "> 8 h / An- & Abreisetag", icon: "2.circle.fill", color: .orange, binding: $legalAbroadDayStr)
                        mealRow(label: "voller Tag (24 h)",          icon: "3.circle.fill", color: .green,  binding: $legalAbroadFullDayStr)
                        Divider().padding(.vertical, 6)
                        Toggle(isOn: Binding(
                            get: { store.allowanceForTripsOnly },
                            set: { store.allowanceForTripsOnly = $0 }
                        )) {
                            Label("Pauschale für Tage ohne Arbeitszeit", systemImage: "car.fill")
                        }
                        Text("Fahrt-Tage ohne Arbeitszeiteintrag: Pauschale basiert auf Abwesenheitszeit (früheste Abfahrt bis späteste Rückkehr). Ausschalten, wenn nur Tage mit Arbeitszeiteintrag gewertet werden sollen.")
                            .font(.caption2).foregroundStyle(.secondary)
                    } else {
                        // ── Eigene Stufen ──
                        Text(lm.t("settings.region.inland")).font(.caption).foregroundStyle(.secondary)
                            .padding(.top, 8).padding(.bottom, 4)
                        mealRow(label: "< 3 Stunden",   icon: "1.circle.fill", color: .gray,   binding: $inlandMeal1to3Str)
                        mealRow(label: "3 - 6 Stunden", icon: "2.circle.fill", color: .orange, binding: $inlandMeal3to6Str)
                        mealRow(label: "ab 6 Stunden",  icon: "3.circle.fill", color: .green,  binding: $inlandMeal6plusStr)
                        Divider().padding(.vertical, 6)
                        Text(lm.t("settings.region.schweiz")).font(.caption).foregroundStyle(.secondary).padding(.bottom, 4)
                        mealRow(label: "< 3 Stunden",   icon: "1.circle.fill", color: .gray,   binding: $swissMeal1to3Str,  currency: "CHF")
                        mealRow(label: "3 - 6 Stunden", icon: "2.circle.fill", color: .orange, binding: $swissMeal3to6Str,  currency: "CHF")
                        mealRow(label: "ab 6 Stunden",  icon: "3.circle.fill", color: .green,  binding: $swissMeal6plusStr, currency: "CHF")
                        HStack {
                            Label("Kurs (EUR = … CHF)", systemImage: "arrow.left.arrow.right")
                            Spacer()
                            TextField("0,93", text: $eurChfRateStr)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text("CHF").foregroundStyle(.secondary).font(.subheadline)
                        }
                        HStack {
                            Spacer()
                            Text(chfRateStatusText).font(.caption2).foregroundStyle(.secondary)
                            Button { Task { await store.refreshEurChfRateIfNeeded(force: true) } }
                                label: { Image(systemName: "arrow.clockwise") }
                                .buttonStyle(.plain).foregroundStyle(.blue)
                        }
                        Divider().padding(.vertical, 6)
                        Text(lm.t("settings.region.ausland")).font(.caption).foregroundStyle(.secondary).padding(.bottom, 4)
                        mealRow(label: "< 3 Stunden",   icon: "1.circle.fill", color: .gray,   binding: $abroadMeal1to3Str)
                        mealRow(label: "3 - 6 Stunden", icon: "2.circle.fill", color: .orange, binding: $abroadMeal3to6Str)
                        mealRow(label: "ab 6 Stunden",  icon: "3.circle.fill", color: .green,  binding: $abroadMeal6plusStr)
                    }
                }
            } label: {
                Label(lm.t("settings.meals.title"), systemImage: "fork.knife")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: { Text(lm.t("settings.meals.values.footer")) }
    }

    @ViewBuilder private var collapsibleMonteurszulage: some View {
        Section {
            DisclosureGroup(isExpanded: $expandMonteurszulage) {
                Toggle(isOn: Binding(
                    get: { store.monteurszulageEnabled },
                    set: { store.monteurszulageEnabled = $0 }
                )) {
                    Label("Monteurszulage berechnen", systemImage: "wrench.fill")
                }
                if store.monteurszulageEnabled {
                HStack {
                    Label("Werk-Standort", systemImage: "building.2.fill")
                    Spacer()
                    TextField("z.B. Steffisburg", text: $werkOrtStr)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label(lm.t("settings.mechanic.inland.label"), systemImage: "flag.fill")
                    Spacer()
                    TextField("12,00", text: $monteurszulageInlandStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Label(lm.t("settings.mechanic.swiss.label"), systemImage: "flag.checkered")
                    Spacer()
                    TextField("18,00", text: $monteurszulageSchweizStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("CHF").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Label("Kurs (EUR = … CHF)", systemImage: "arrow.left.arrow.right")
                    Spacer()
                    TextField("0,93", text: $eurChfRateStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("CHF").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Spacer()
                    Text("≈ \(chfToEuro(parseCurrency(monteurszulageSchweizStr)).euroFormatted)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label(lm.t("settings.mechanic.abroad.label"), systemImage: "globe.europe.africa.fill")
                    Spacer()
                    TextField("50,00", text: $monteurszulageAuslandStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
                } // end if monteurszulageEnabled
            } label: {
                Label(lm.t("settings.mechanic.allowance"), systemImage: "wrench.and.screwdriver.fill")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: {
            Text(String(format: lm.t("settings.mechanic.footer"), werkOrtStr.isEmpty ? "Steffisburg" : werkOrtStr))
        }
    }

    @ViewBuilder private var collapsibleWochenendzulage: some View {
        Section {
            DisclosureGroup(isExpanded: $expandWochenendzulage) {
                Toggle(isOn: Binding(
                    get: { store.wochenendzulageEnabled },
                    set: { store.wochenendzulageEnabled = $0 }
                )) {
                    Label("Wochenendzulage berechnen", systemImage: "calendar.badge.exclamationmark")
                }
                Text("Gesetzlich gibt es keine Wochenend-/Feiertagszulage – nur wenn vertraglich vereinbart.")
                    .font(.caption2).foregroundStyle(.secondary)
                if store.wochenendzulageEnabled {
                HStack {
                    Label(lm.t("settings.weekend.inland.label"), systemImage: "flag.fill")
                    Spacer()
                    TextField("60,00", text: $wochenendzulageInlandStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Label(lm.t("settings.weekend.swiss.label"), systemImage: "flag.checkered")
                    Spacer()
                    TextField("90,00", text: $wochenendzulageSchweizStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("CHF").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Spacer()
                    Text("≈ \(chfToEuro(parseCurrency(wochenendzulageSchweizStr)).euroFormatted)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Label(lm.t("settings.weekend.abroad.label"), systemImage: "globe.europe.africa.fill")
                    Spacer()
                    TextField("72,00", text: $wochenendzulageAuslandStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
                } // end if wochenendzulageEnabled
            } label: {
                Label(lm.t("settings.weekend.allowance"), systemImage: "calendar.badge.exclamationmark")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: {
            Text(lm.t("settings.weekend.footer"))
        }
    }

    @ViewBuilder private var collapsibleFahrtenbuch: some View {
        Section {
            DisclosureGroup(isExpanded: $expandFahrtenbuch) {
                Toggle(isOn: Binding(
                    get: { store.fahrtenbuchModusEnabled },
                    set: { newValue in
                        guard newValue else { showFahrtenbuchDisableWarning = true; return }
                        guard proMgr.fahrtenbuchAccessGranted else { showFahrtenbuchPlusUpgrade = true; return }
                        store.fahrtenbuchModusEnabled = true
                    }
                )) {
                    HStack(spacing: 6) {
                        Label("Fahrtenbuchmodus aktivieren", systemImage: "lock.doc.fill")
                        if !proMgr.fahrtenbuchAccessGranted {
                            Text("PLUS")
                                .font(.caption2.bold())
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                    }
                }
                Text("Für die Fahrtenbuchmethode (Privatnutzung Betriebsfahrzeug): zeigt Kilometerstand-Felder bei Fahrten und protokolliert jede nachträgliche Änderung oder Löschung unveränderlich.")
                    .font(.caption2).foregroundStyle(.secondary)
                if store.fahrtenbuchModusEnabled {
                    Toggle(isOn: $fahrtenbuchZeigeUhrzeiten) {
                        Label("Abfahrt-/Ankunftszeiten erfassen", systemImage: "clock")
                    }
                    Text("Standardmäßig zählen im Fahrtenbuchmodus nur die Kilometer, keine Uhrzeiten – weder in der Fahrten-Liste noch im Formular. Für das Fahrtenbuch selbst sind Uhrzeiten nicht vorgeschrieben. Wer aber zusätzlich Verpflegungspauschale über die Abwesenheitszeit geltend machen möchte, braucht dafür Abfahrt und Ankunft und sollte diesen Schalter einschalten.")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                NavigationLink {
                    ChangeLogView()
                        .environmentObject(store)
                } label: {
                    Label("Änderungsprotokoll ansehen", systemImage: "list.bullet.clipboard")
                }
                NavigationLink {
                    OdometerPhotosListView()
                        .environmentObject(store)
                        .environmentObject(proMgr)
                } label: {
                    Label("Tachofotos", systemImage: "gauge.with.needle")
                }
            } label: {
                Label("Fahrtenbuchmodus", systemImage: "lock.doc.fill")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: {
            Text("Macht die App nicht automatisch zu einem zertifizierten Fahrtenbuch, schließt aber die technischen Lücken Kilometerstand, Abwesenheitsspanne und Änderungsprotokoll.")
        }
    }

    @ViewBuilder private var collapsibleHotel: some View {
        Section {
            DisclosureGroup(isExpanded: $expandHotel) {
                HStack {
                    Label(lm.t("settings.hotel.flat"), systemImage: "bed.double.fill")
                    Spacer()
                    TextField("0,00", text: $hotelFlatStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
                HStack {
                    Label(lm.t("settings.hotel.breakfast"), systemImage: "cup.and.saucer.fill")
                    Spacer()
                    TextField("0,00", text: $breakfastFlatStr)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("€").foregroundStyle(.secondary).font(.subheadline)
                }
            } label: {
                Label(lm.t("settings.hotel.title"), systemImage: "bed.double.fill")
                    .foregroundStyle(.primary)
                    .fontWeight(.regular)
            }
        } footer: { Text(lm.t("settings.hotel.footer")) }
    }

    @ViewBuilder private var collapsibleFuel: some View {
        Section {
            DisclosureGroup(isExpanded: $expandFuel) {
                // Kraftstoffart
                VStack(alignment: .leading, spacing: 6) {
                    Text(lm.t("settings.fuel.type"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    // Zeile 1: Benzin-Typen
                    HStack(spacing: 8) {
                        ForEach([("Super E5", "e5"), ("Super E10", "e10"), ("Diesel", "diesel")], id: \.1) { name, key in
                            Button {
                                defaultFuelType = key
                            } label: {
                                Text(name)
                                    .font(.caption)
                                    .foregroundColor(defaultFuelType == key ? .white : .primary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(defaultFuelType == key ? Color(red: 1.0, green: 0.584, blue: 0.0) : Color(.systemFill))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    // Zeile 2: Elektro / Hybrid
                    HStack(spacing: 8) {
                        ForEach([("⚡ Elektro", "elektro"), ("⚡ Hybrid", "hybrid")], id: \.1) { name, key in
                            Button {
                                defaultFuelType = key
                            } label: {
                                Text(name)
                                    .font(.caption)
                                    .foregroundColor(defaultFuelType == key ? .white : .primary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(defaultFuelType == key ? Color.iosGreen : Color(.systemFill))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical, 4)

                // Durchschnittsverbrauch
                HStack {
                    Label(defaultFuelType == "elektro" ? lm.t("settings.fuel.consumption.kwh") : lm.t("settings.fuel.consumption"),
                          systemImage: "gauge.with.dots.needle.33percent")
                    Spacer()
                    TextField(defaultFuelType == "elektro" ? "z.B. 18,0" : "z.B. 7,5",
                              text: currentConsumptionBinding)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text(defaultFuelType == "elektro" ? "kWh/100 km" : "L/100 km")
                        .foregroundStyle(.secondary).font(.subheadline)
                }

                // Standard-Preis
                HStack {
                    Label(defaultFuelType == "elektro" ? lm.t("settings.fuel.price.electricity") : lm.t("settings.fuel.price"),
                          systemImage: "eurosign.circle")
                    Spacer()
                    TextField(defaultFuelType == "elektro" ? "z.B. 0,30" : "z.B. 1,75",
                              text: currentPriceBinding)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text(defaultFuelType == "elektro" ? "€/kWh" : "€/L")
                        .foregroundStyle(.secondary).font(.subheadline)
                }
            } label: {
                HStack {
                    Label(lm.t("settings.fuel.label"),
                          systemImage: defaultFuelType == "elektro" ? "bolt.fill" : defaultFuelType == "hybrid" ? "bolt.car.fill" : "fuelpump.fill")
                        .foregroundStyle(.primary)
                        .fontWeight(.regular)
                    Spacer()
                    Text(fuelDisplayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } footer: { Text(lm.t("settings.fuel.footer")) }
    }

    private var fuelDisplayName: String {
        switch defaultFuelType {
        case "e5":      return "Super E5"
        case "diesel":  return "Diesel"
        case "elektro": return "⚡ Elektro"
        case "hybrid":  return "⚡ Hybrid"
        default:        return "Super E10"
        }
    }

    @ViewBuilder private var ratesSection: some View { collapsibleRates }
    @ViewBuilder private var verpflegungSection: some View { collapsibleMeals }
    @ViewBuilder private var hotelSection: some View { collapsibleHotel }

    @ViewBuilder private var profilSection: some View {
        Section {
            HStack {
                Label(lm.t("profil.name"), systemImage: "person.fill")
                Spacer()
                TextField(lm.t("common.optional"), text: $store.profilName)
                    .multilineTextAlignment(.trailing)
            }
            HStack {
                Label(lm.t("profil.adresse"), systemImage: "house.fill")
                Spacer()
                TextField(lm.t("common.optional"), text: $store.profilAdresse)
                    .multilineTextAlignment(.trailing)
            }
            HStack {
                Label(lm.t("profil.kennzeichen"), systemImage: "car.fill")
                Spacer()
                TextField(lm.t("common.optional"), text: $store.profilKennzeichen)
                    .multilineTextAlignment(.trailing)
                    .autocapitalization(.allCharacters)
            }
        } header: {
            Text(lm.t("einstellungen.profil"))
        } footer: {
            Text(lm.t("profil.footer"))
        }
    }

    @ViewBuilder private var resetSection: some View {
        Section {
            Button(role: .destructive) {
                showResetAlert = true
            } label: {
                Label(lm.t("settings.reset"), systemImage: "arrow.counterclockwise")
            }
        } footer: {
            Text(lm.t("settings.reset.footer"))
        }
    }

    @ViewBuilder private var backupSection: some View {
        Section {
            // ── Aufklapp-Header ──
            Button {
                withOptionalAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandBackup.toggle()
                }
            } label: {
                HStack {
                    Label(lm.t("settings.backup"), systemImage: "externaldrive.fill")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: expandBackup ? "chevron.up" : "chevron.down")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            if expandBackup {
                // Lokal speichern
                Button {
                    guard proMgr.isPro else { showProUpgrade = true; return }
                    saveAndApply()
                    AppLogger.shared.logTap("Backup: Lokal speichern")
                    backupMgr.saveLocally(from: store)
                    if let msg = backupMgr.lastSuccess {
                        bannerMessage = msg; bannerIsError = false
                    } else if let err = backupMgr.lastError {
                        bannerMessage = err; bannerIsError = true
                    }
                } label: {
                    Label(lm.t("settings.backup.save.local"), systemImage: "internaldrive")
                }

                // Teilen / Cloud
                Button {
                    guard proMgr.isPro else { showProUpgrade = true; return }
                    saveAndApply()
                    AppLogger.shared.logTap("Backup: Teilen / Cloud-Export")
                    if let url = backupMgr.backupFileURL(from: store) {
                        SharePresenter.present(items: [url])
                    } else {
                        bannerMessage = backupMgr.lastError ?? "Backup fehlgeschlagen"
                        bannerIsError = true
                    }
                } label: {
                    Label(lm.t("settings.backup.share"), systemImage: "square.and.arrow.up")
                }

                // Wiederherstellen
                Button {
                    showRestoreAlert = true
                } label: {
                    Label(lm.t("settings.backup.restore"), systemImage: "arrow.down.doc.fill")
                }

                // Gespeicherte Backups
                NavigationLink {
                    SavedBackupListView(backupMgr: backupMgr)
                        .environmentObject(store)
                } label: {
                    HStack {
                        Label(lm.t("settings.backup.saved"), systemImage: "clock.arrow.circlepath")
                        Spacer()
                        if backupMgr.isLoadingBackups {
                            ProgressView().scaleEffect(0.8)
                        } else {
                            Text("\(backupMgr.savedBackups.count)")
                                .foregroundColor(.secondary)
                                .font(.subheadline)
                        }
                    }
                }
                .task { backupMgr.loadSavedBackups() }

                // Eigener Backup-Ordner – übersteht eine Löschung der App, anders als der
                // App-eigene Ordner in der Dateien-App.
                Button {
                    guard proMgr.isPro else { showProUpgrade = true; return }
                    showBackupFolderPicker = true
                } label: {
                    HStack {
                        Label("Eigener Backup-Ordner", systemImage: "folder.badge.gearshape")
                        Spacer()
                        Text(backupMgr.customBackupFolderName ?? "App-eigener Ordner")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                }
                if backupMgr.isCustomBackupFolderConfigured {
                    Button(role: .destructive) {
                        backupMgr.clearCustomBackupFolder()
                    } label: {
                        Label("Eigenen Ordner entfernen", systemImage: "xmark.circle")
                    }
                }

                Picker("Automatisches Backup", selection: $autoBackupIntervalDays) {
                    Text("Täglich").tag(1)
                    Text("Wöchentlich").tag(7)
                    Text("Monatlich").tag(30)
                    Text("Aus").tag(0)
                }

                // Die Anzahl-Begrenzung und das manuelle Aufräumen sind gesperrt, sobald
                // Fahrtenbuchmodus-Backups existieren oder existieren könnten (zehnjährige
                // Aufbewahrungsfrist, Kundenanfrage) – siehe BackupManager.retentionProtected.
                // Eine feste Rolling-Window-Anzahl würde sonst nach wenigen Monaten genau die
                // Backups löschen, die für eine Betriebsprüfung noch gebraucht werden.
                if store.fahrtenbuchModusEnabled || !store.changeLog.isEmpty {
                    Text("Automatisches Aufräumen ist deaktiviert: Backups mit Fahrtenbuchmodus-Daten unterliegen der zehnjährigen Aufbewahrungsfrist und werden nicht automatisch gelöscht.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Picker("Anzahl aufbewahrter Backups", selection: $autoBackupKeepCount) {
                        Text("3").tag(3)
                        Text("5").tag(5)
                        Text("10").tag(10)
                        Text("20").tag(20)
                    }

                    // Manuelles Aufräumen jetzt – statt auf das nächste Backup zu warten, z. B. direkt
                    // nachdem die Anzahl oben verringert wurde.
                    Button {
                        backupMgr.cleanupNow(store: store)
                        bannerMessage = backupMgr.lastSuccess
                        bannerIsError = false
                    } label: {
                        Label("Alte Backups jetzt aufräumen", systemImage: "trash.slash")
                    }
                }

                Text("'Lokal speichern' legt das Backup in der Dateien-App ab. 'Teilen' ermöglicht Export in iCloud Drive, Google Drive oder per AirDrop. Zusätzlich legt die App beim Öffnen automatisch ein Backup an, falls das letzte zu lange her ist, auch ganz ohne iCloud. Landet im eigenen Ordner, falls eingerichtet (übersteht dann auch eine Löschung der App), sonst im App-eigenen Ordner.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 2)
            }
        }
    }

    @ViewBuilder private var deleteSection: some View {
        Section {
            Button(role: .destructive) {
                showDeleteAllAlert = true
            } label: {
                Label(lm.t("settings.delete.all"), systemImage: "trash.fill")
            }
        } header: {
            Label(lm.t("settings.manage.data"), systemImage: "folder.fill")
        } footer: {
            Text(lm.t("settings.delete.footer"))
        }
    }

    @ViewBuilder private var languageSection: some View {
        Section {
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                HStack {
                    Label(lm.t("settings.language"), systemImage: "globe")
                        .foregroundColor(.primary)
                    Spacer()
                    HStack(spacing: 6) {
                        Text(lm.language.flag)
                        Text(lm.language.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Image(systemName: "arrow.up.right.square")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 2)
                }
            }
        } footer: {
            Text(lm.t("settings.language.footer"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

        @ViewBuilder private var infoSection: some View {
        Section {
            Button {
                withOptionalAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandInfo.toggle()
                }
            } label: {
                HStack {
                    Label(lm.t("settings.app.info"), systemImage: "info.circle.fill")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: expandInfo ? "chevron.up" : "chevron.down")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            if expandInfo {
                Button {
                    showVersionHistory = true
                } label: {
                    HStack {
                        Label(lm.t("settings.version"), systemImage: "clock.arrow.circlepath")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Color(.tertiaryLabel))
                    }
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showVersionHistory) { VersionHistoryView().environmentObject(lm) }

                Button {
                    showDatenschutz = true
                } label: {
                    Label(lm.t("settings.privacy.label"), systemImage: "lock.shield.fill")
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showDatenschutz) { DatenschutzView() }

                Button {
                    showAppInfo = true
                } label: {
                    Label(lm.t("settings.help.label"), systemImage: "questionmark.circle.fill")
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showAppInfo) { HilfeView() }

                Button {
                    showBedienungshilfen = true
                } label: {
                    Label(lm.t("settings.accessibility"), systemImage: "accessibility.fill")
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showBedienungshilfen) { BedienungshilfenView() }

                Button {
                    showImpressum = true
                } label: {
                    Label(lm.t("settings.imprint"), systemImage: "doc.text.fill")
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showImpressum) { ImpressumView() }

                HStack {
                    Label(lm.t("settings.developer"), systemImage: "person.fill")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Thomas Wagner")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }

                Button {
                    if let url = URL(string: "mailto:info@wagner-fahrtkosten.de") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label(lm.t("settings.contact"), systemImage: "envelope.fill")
                }
                .foregroundStyle(.primary)
            }
        }
    }

    @ViewBuilder private var protokollSection: some View {
        Section {
            Button {
                withOptionalAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandProto.toggle()
                }
            } label: {
                HStack {
                    Label(lm.t("settings.log.section"), systemImage: "list.bullet.clipboard")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: expandProto ? "chevron.up" : "chevron.down")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            if expandProto {
                Button {
                    showLogViewer = true
                } label: {
                    HStack {
                        Label(lm.t("settings.log.show"), systemImage: "doc.text.magnifyingglass")
                        Spacer()
                        Text(AppLogger.shared.sizeText)
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Color(.tertiaryLabel))
                    }
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showLogViewer) { LogViewerSheet() }

                Button {
                    showFeedback = true
                } label: {
                    Label(lm.t("settings.feedback"), systemImage: "paperplane.fill")
                }
                .foregroundStyle(.primary)
                .sheet(isPresented: $showFeedback) { FeedbackView() }

                if AppLogger.shared.hasEntries {
                    Button(role: .destructive) {
                        logClearConfirm = true
                    } label: {
                        Label(lm.t("settings.log.delete"), systemImage: "trash")
                    }
                    .alert(lm.t("settings.log.delete.title"), isPresented: $logClearConfirm) {
                        Button(lm.t("settings.swipe.delete"), role: .destructive) {
                            AppLogger.shared.clearLog()
                            bannerMessage = lm.t("settings.log.deleted")
                            bannerIsError = false
                        }
                        Button(lm.t("action.cancel"), role: .cancel) {}
                    } message: {
                        Text(lm.t("settings.log.delete.msg"))
                    }
                }

                Text(lm.t("settings.log.mem.note"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 2)
            }
        }
    }

    @ViewBuilder private var platformSection: some View {
        Section {
            HStack(spacing: 10) {
                Image(systemName: "laptopcomputer.and.iphone")
                    .foregroundStyle(.secondary)
                Text(lm.t("platform.optimized"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } footer: {
            Text("© 2026 Thomas Wagner")
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 4)
        }
    }

    // MARK: - Erscheinungsbild
    @ViewBuilder private var appearanceSection: some View {
        Section {
            HStack(spacing: 0) {
                ForEach([(lm.t("appearance.system"), "circle.lefthalf.filled", "system"),
                         (lm.t("appearance.light"),  "sun.max.fill",           "light"),
                         (lm.t("appearance.dark"),   "moon.fill",              "dark")],
                        id: \.2) { label, icon, key in
                    Button {
                        withOptionalAnimation(.easeInOut(duration: 0.2)) { colorSchemePref = key }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: icon)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(colorSchemePref == key ? .white : .secondary)
                            Text(label)
                                .font(.system(size: 11))
                                .foregroundColor(colorSchemePref == key ? .white : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(colorSchemePref == key ? Color.blue : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(Color(.systemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
        } header: {
            Label(lm.t("settings.appearance"), systemImage: "paintbrush.fill")
        }
    }

    @ViewBuilder private var swipeSection: some View {
        Section {
            // ── Aufklapp-Header ──
            Button {
                withOptionalAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandSwipe.toggle()
                }
            } label: {
                HStack {
                    Label(lm.t("settings.swipe.title"), systemImage: "hand.draw.fill")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: expandSwipe ? "chevron.up" : "chevron.down")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            if expandSwipe {
                swipeRow(direction: lm.t("settings.swipe.left"),    iconColor: swipeColorValue(swipeLeading1Color),
                         action: $swipeLeading1, color: $swipeLeading1Color,
                         defaultAction: "delete", defaultColor: "red")
                swipeRow(direction: lm.t("settings.swipe.right1"), iconColor: swipeColorValue(swipeTrailing1Color),
                         action: $swipeTrailing1, color: $swipeTrailing1Color,
                         defaultAction: "edit", defaultColor: "orange")
                swipeRow(direction: lm.t("settings.swipe.right2"), iconColor: swipeColorValue(swipeTrailing2Color),
                         action: $swipeTrailing2, color: $swipeTrailing2Color,
                         defaultAction: "duplicate", defaultColor: "blue")

                Text(lm.t("settings.swipe.actions"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 2)
            }
        }
    }

    @ViewBuilder
    private func swipeRow(direction: String, iconColor: Color,
                          action: Binding<String>, color: Binding<String>,
                          defaultAction: String, defaultColor: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(iconColor.opacity(0.15)).frame(width: 32, height: 32)
                    Image(systemName: direction == "links" ? "arrow.left" : "arrow.right")
                        .font(.system(size: 13, weight: .semibold)).foregroundColor(iconColor)
                }
                Text(direction).font(.system(size: 15))
                Spacer()
                Picker("", selection: action) {
                    Text(lm.t("settings.swipe.delete")).tag("delete")
                    Text(lm.t("settings.swipe.edit")).tag("edit")
                    Text(lm.t("settings.swipe.copy")).tag("duplicate")
                    Text(lm.t("settings.swipe.none")).tag("none")
                }.pickerStyle(.menu)
            }
            // Farbauswahl
            HStack(spacing: 8) {
                Text("Farbe:").font(.caption).foregroundColor(.secondary)
                ForEach([("red","Rot"),("orange","Orange"),("blue","Blau"),("green","Grün"),("purple","Lila")], id: \.0) { key, _ in
                    Button { color.wrappedValue = key } label: {
                        Circle()
                            .fill(swipeColorValue(key))
                            .frame(width: 24, height: 24)
                            .overlay(
                                Circle().stroke(Color.primary, lineWidth: color.wrappedValue == key ? 2.5 : 0)
                                    .padding(2)
                            )
                    }.buttonStyle(.plain)
                }
            }
            .padding(.leading, 42)
        }
        .padding(.vertical, 4)
    }

    private func swipeColorValue(_ key: String) -> Color {
        switch key {
        case "red":    return .red
        case "orange": return .orange
        case "blue":   return .blue
        case "green":  return .green
        case "purple": return .purple
        default:       return .red
        }
    }

    private var resolvedColorScheme: ColorScheme? {
        switch colorSchemePref {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }

    // MARK: - Helper Row
    @ViewBuilder private func legalMealRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).foregroundStyle(color).fontWeight(.medium)
        }
    }

    private func mealRow(label: String, icon: String, color: Color, binding: Binding<String>, currency: String = "€") -> some View {
        HStack {
            Label(label, systemImage: icon).foregroundStyle(color)
            Spacer()
            TextField("0,00", text: binding)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text(currency)
                .foregroundStyle(.secondary)
                .font(.subheadline)
        }
    }

    // MARK: - Load / Save / Reset
    private func loadValues() {
        func fmt(_ v: Double) -> String {
            String(format: "%.2f", v).replacingOccurrences(of: ".", with: ",")
        }
        kmRateStr          = fmt(store.kmRate)
        inlandMeal1to3Str  = fmt(store.inlandMeal1to3)
        inlandMeal3to6Str  = fmt(store.inlandMeal3to6)
        inlandMeal6plusStr = fmt(store.inlandMeal6plus)
        swissMeal1to3Str   = fmt(store.swissMeal1to3)
        swissMeal3to6Str   = fmt(store.swissMeal3to6)
        swissMeal6plusStr  = fmt(store.swissMeal6plus)
        eurChfRateStr         = fmt(store.eurChfRate)
        abroadMeal1to3Str  = fmt(store.abroadMeal1to3)
        abroadMeal3to6Str  = fmt(store.abroadMeal3to6)
        abroadMeal6plusStr = fmt(store.abroadMeal6plus)
        legalAbroadDayStr     = fmt(store.legalAbroadDay)
        legalAbroadFullDayStr = fmt(store.legalAbroadFullDay)
        hotelFlatStr       = fmt(store.hotelFlat)
        breakfastFlatStr   = fmt(store.breakfastFlat)
        monteurszulageInlandStr  = fmt(store.monteurszulageInland)
        monteurszulageSchweizStr = fmt(store.monteurszulageSchweiz)
        monteurszulageAuslandStr = fmt(store.monteurszulageAusland)
        werkOrtStr = store.werkOrt
        wochenendzulageInlandStr  = fmt(store.wochenendzulageInland)
        wochenendzulageSchweizStr = fmt(store.wochenendzulageSchweiz)
        wochenendzulageAuslandStr = fmt(store.wochenendzulageAusland)
    }

    private func saveAndApply() {
        store.kmRate          = parseCurrency(kmRateStr)
        store.inlandMeal1to3  = parseCurrency(inlandMeal1to3Str)
        store.inlandMeal3to6  = parseCurrency(inlandMeal3to6Str)
        store.inlandMeal6plus = parseCurrency(inlandMeal6plusStr)
        store.swissMeal1to3   = parseCurrency(swissMeal1to3Str)
        store.swissMeal3to6   = parseCurrency(swissMeal3to6Str)
        store.swissMeal6plus  = parseCurrency(swissMeal6plusStr)
        store.eurChfRate      = parseCurrency(eurChfRateStr)
        store.abroadMeal1to3  = parseCurrency(abroadMeal1to3Str)
        store.abroadMeal3to6  = parseCurrency(abroadMeal3to6Str)
        store.abroadMeal6plus = parseCurrency(abroadMeal6plusStr)
        store.legalAbroadDay     = parseCurrency(legalAbroadDayStr)
        store.legalAbroadFullDay = parseCurrency(legalAbroadFullDayStr)
        store.hotelFlat       = parseCurrency(hotelFlatStr)
        store.breakfastFlat   = parseCurrency(breakfastFlatStr)
        store.monteurszulageInland  = parseCurrency(monteurszulageInlandStr)
        store.monteurszulageSchweiz = parseCurrency(monteurszulageSchweizStr)
        store.monteurszulageAusland = parseCurrency(monteurszulageAuslandStr)
        store.werkOrt = werkOrtStr.trimmingCharacters(in: .whitespaces).isEmpty ? Constants.werkOrt : werkOrtStr
        store.wochenendzulageInland  = parseCurrency(wochenendzulageInlandStr)
        store.wochenendzulageSchweiz = parseCurrency(wochenendzulageSchweizStr)
        store.wochenendzulageAusland = parseCurrency(wochenendzulageAuslandStr)
    }

    private func saveAndDismiss() {
        saveAndApply()
        AppLogger.shared.log("Einstellungen gespeichert: kmRate=\(String(format: "%.2f", store.kmRate))€/km, Antrieb=\(defaultFuelType)", level: .store)
        dismiss()
    }

    private func resetToDefaults() {
        store.kmRate          = Constants.kmRate
        store.inlandMeal1to3  = Constants.inlandMeal1to3
        store.inlandMeal3to6  = Constants.inlandMeal3to6
        store.inlandMeal6plus = Constants.inlandMeal6plus
        store.swissMeal1to3   = Constants.swissMeal1to3
        store.swissMeal3to6   = Constants.swissMeal3to6
        store.swissMeal6plus  = Constants.swissMeal6plus
        store.eurChfRate      = Constants.eurChfRate
        store.abroadMeal1to3  = Constants.abroadMeal1to3
        store.abroadMeal3to6  = Constants.abroadMeal3to6
        store.abroadMeal6plus = Constants.abroadMeal6plus
        store.hotelFlat       = Constants.hotelFlat
        store.breakfastFlat   = Constants.breakfastFlat
        store.monteurszulageInland  = Constants.monteurszulageInland
        store.monteurszulageSchweiz = Constants.monteurszulageSchweiz
        store.monteurszulageAusland = Constants.monteurszulageAusland
        store.werkOrt = Constants.werkOrt
        store.wochenendzulageInland  = Constants.wochenendzulageInland
        store.wochenendzulageSchweiz = Constants.wochenendzulageSchweiz
        store.wochenendzulageAusland = Constants.wochenendzulageAusland
        AppLogger.shared.logTap("Einstellungen: Auf Standardwerte zurückgesetzt")
        loadValues()
    }

    private func parseCurrency(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    /// CHF → € mit Schutz gegen Division durch 0 (leeres/ungültiges Kurs-Feld)
    private func chfToEuro(_ chf: Double) -> Double {
        let rate = parseCurrency(eurChfRateStr)
        guard rate > 0 else { return 0 }
        return chf / rate
    }

    private var chfRateStatusText: String {
        guard let updated = store.chfRateUpdatedAt else {
            return "Noch nicht automatisch aktualisiert"
        }
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        return "Kurs vom \(fmt.string(from: updated))"
    }
}
