import SwiftUI

struct VerpflegungView: View {
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var lm: LocalizationManager
    @State private var showAdd        = false
    @State private var editMeal: MealEntry?
    @State private var showSettings   = false
    @State private var showExport     = false
    @State private var showPDFPreview = false
    @State private var pdfPreviewData: Data? = nil
    @State private var pdfPreviewName = ""

    // ── Zeitraum-Filter ──
    enum MealFilter: String, CaseIterable {
        case tag   = "Tag"
        case woche = "Woche"
        case monat = "Monat"
        case alle  = "Alle"
    }
    @AppStorage("verpflegung.selectedFilter") private var selectedFilter: MealFilter = .alle
    @State private var selectedDate: Date = Date()

    private var filteredMeals: [MealEntry] {
        let cal = Calendar.current
        switch selectedFilter {
        case .alle:
            return store.meals.sorted(by: { $0.date > $1.date })
        case .tag:
            return store.meals
                .filter { cal.isDate($0.date, inSameDayAs: selectedDate) }
                .sorted(by: { $0.date > $1.date })
        case .woche:
            guard let weekStart = cal.dateInterval(of: .weekOfYear, for: selectedDate)?.start else {
                return store.meals.sorted(by: { $0.date > $1.date })
            }
            let weekEnd = cal.date(byAdding: .day, value: 7, to: weekStart)!
            return store.meals
                .filter { $0.date >= weekStart && $0.date < weekEnd }
                .sorted(by: { $0.date > $1.date })
        case .monat:
            return store.meals
                .filter { cal.isDate($0.date, equalTo: selectedDate, toGranularity: .month) }
                .sorted(by: { $0.date > $1.date })
        }
    }

    private var filteredTotal: Double {
        filteredMeals.reduce(0) { $0 + store.effectiveAllowance(for: $1) }
    }

    private var filterLabel: String {
        let cal = Calendar.current
        let fmt = DateFormatter()
        switch selectedFilter {
        case .alle:   return lm.t("tab.meals")
        case .tag:
            if cal.isDateInToday(selectedDate) { return "Heute" }
            fmt.dateStyle = .medium; fmt.timeStyle = .none
            return fmt.string(from: selectedDate)
        case .woche:
            guard let interval = cal.dateInterval(of: .weekOfYear, for: selectedDate) else { return "Diese Woche" }
            let end = cal.date(byAdding: .day, value: 6, to: interval.start)!
            fmt.dateFormat = "d. MMM"
            return "\(fmt.string(from: interval.start)) – \(fmt.string(from: end))"
        case .monat:
            fmt.dateFormat = "MMMM yyyy"
            return fmt.string(from: selectedDate)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if store.meals.isEmpty {
                    Section {
                        Button { showAdd = true } label: {
                            VStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color.green.opacity(0.12))
                                        .frame(width: 72, height: 72)
                                    Image(systemName: "fork.knife")
                                        .font(.system(size: 30, weight: .regular))
                                        .foregroundColor(.green)
                                }
                                Text(lm.t("meals.add"))
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Text(lm.t("meals.add.hint"))
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 44)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.green.opacity(0.3), lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 20, leading: 16, bottom: 20, trailing: 16))
                    }
                } else {
                    // ── Zeitraum-Filter ──
                    Section {
                        VStack(spacing: 10) {
                            Picker("Zeitraum", selection: $selectedFilter) {
                                ForEach(MealFilter.allCases, id: \.self) { f in
                                    Text(f.rawValue).tag(f)
                                }
                            }
                            .pickerStyle(.segmented)

                            if selectedFilter != .alle {
                                HStack(spacing: 8) {
                                    Image(systemName: "calendar")
                                        .foregroundColor(.green)
                                        .font(.system(size: 15, weight: .regular))
                                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                                        .labelsHidden()
                                        .datePickerStyle(.compact)
                                    Spacer()
                                    Button {
                                        withOptionalAnimation(.easeInOut(duration: 0.2)) { selectedDate = Date() }
                                    } label: {
                                        Text(lm.t("misc.today"))
                                            .font(.caption)
                                            .foregroundColor(.green)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 5)
                                            .background(Color.green.opacity(0.1))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                                .transition(.move(edge: .top).combined(with: .opacity))
                            }
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                    }

                    // ── Header-Karte ──
                    Section {
                        ListHeaderCard(
                            icon: "fork.knife",
                            color: .green,
                            title: filterLabel,
                            countLabel: "\(filteredMeals.count) \(lm.t("meals.unit"))",
                            total: filteredTotal
                        )
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                    }

                    // ── Einträge ──
                    if filteredMeals.isEmpty {
                        Section {
                            HStack {
                                Spacer()
                                VStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 32))
                                        .foregroundColor(.secondary.opacity(0.6))
                                    Text(lm.t("misc.no.entries.period"))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, 20)
                                Spacer()
                            }
                            .listRowBackground(Color(.secondarySystemGroupedBackground))
                        }
                    } else {
                        Section(filterLabel) {
                            ForEach(filteredMeals) { meal in
                                MealRow(meal: meal, rates: store.mealRates(for: meal.region))
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        AppLogger.shared.logTap("Verpflegung bearbeiten: \(meal.date.shortDate)")
                                        editMeal = meal
                                    }
                                    .dynamicSwipeActions(
                                        onDelete: {
                                            AppLogger.shared.logTap("Verpflegung gelöscht: \(meal.date.shortDate)")
                                            store.deleteMeal(meal.id)
                                        },
                                        onEdit: { editMeal = meal }
                                    )
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(lm.t("tab.meals"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 4) {
                        // Export Button
                        Button {
                            showExport = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel("Exportieren")
                        // Drei Punkte Menü
                        Menu {
                            Button { showAdd = true } label: {
                                Label("Neuer Eintrag", systemImage: "plus")
                            }
                            Divider()
                            Button { showExport = true } label: {
                                Label("Exportieren", systemImage: "square.and.arrow.up")
                            }
                            Divider()
                            Button { showSettings = true } label: {
                                Label("Einstellungen", systemImage: "gearshape")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .confirmationDialog("Exportieren", isPresented: $showExport, titleVisibility: .visible) {
                Button("CSV exportieren") {
                    let mealDates = Set(filteredMeals.map { Calendar.current.startOfDay(for: $0.date) })
                    let relatedTrips = store.trips.filter { mealDates.contains(Calendar.current.startOfDay(for: $0.date)) }
                    let content = CSVExportService.generate(
                        store: store, trips: relatedTrips, meals: filteredMeals,
                        hotels: [], vehicleCosts: [], reiseSpesen: [], privateExpenses: []
                    )
                    let url = CSVExportService.fileURL(content: content, zeitraum: "Verpflegung")
                    shareFile(url)
                }
                Button("PDF Vorschau") {
                    let mealDates = Set(filteredMeals.map { Calendar.current.startOfDay(for: $0.date) })
                    let relatedTrips = store.trips.filter { mealDates.contains(Calendar.current.startOfDay(for: $0.date)) }
                    let data = PDFExportService.generatePDF(
                        store: store, trips: relatedTrips, meals: filteredMeals,
                        hotels: [], vehicleCosts: [], reiseSpesen: [], privateExpenses: [],
                        zeitraum: filterLabel
                    )
                    pdfPreviewData = data
                    pdfPreviewName = "Verpflegung_\(filterLabel).pdf"
                    showPDFPreview = true
                }
                Button("Abbrechen", role: .cancel) {}
            }
            .sheet(isPresented: $showPDFPreview) {
                if let data = pdfPreviewData {
                    PDFPreviewView(pdfData: data, filename: pdfPreviewName)
                }
            }
            .sheet(isPresented: $showSettings) { EinstellungenView() }
            .sheet(isPresented: $showAdd) { MealFormView(mode: .add) }
            .sheet(item: $editMeal) { meal in MealFormView(mode: .edit(meal)) }
        }
    }
    private func shareFile(_ url: URL) {
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(controller, animated: true)
        }
    }
}

// MARK: - Meal Row
struct MealRow: View {
    @EnvironmentObject var lm: LocalizationManager
    @EnvironmentObject var store: DataStore

    let meal: MealEntry
    let rates: MealRates

    private var monteurszulage: Double { store.monteurszulage(for: meal) }
    private var wochenendzulage: Double { store.wochenendzulage(for: meal) }
    private var allowance: Double { store.effectiveAllowance(for: meal) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(allowanceColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "fork.knife")
                    .foregroundColor(allowanceColor)
                    .font(.system(size: 17, weight: .regular))
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(meal.date.weekdayShortDate)
                        .font(.system(size: 15, weight: .regular))
                    // Region-Badge
                    Text(meal.region.localizedName)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(regionColor)
                        .clipShape(Capsule())
                }
                Text("\(meal.startTime.timeOnly) – \(meal.endTime.timeOnly)  ·  \(String(format: "%.1f", meal.hours)) h")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if !meal.note.isEmpty {
                    Text(meal.note).font(.caption).foregroundColor(.secondary).lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(allowance.euroFormatted)
                    .font(.system(size: 15, weight: .regular, design: .monospaced))
                    .foregroundColor(allowanceColor)
                HStack(spacing: 4) {
                    if meal.breakfastAmount > 0 || meal.providedBreakfast || meal.providedLunch || meal.providedDinner {
                        Text("Kürzung")
                            .font(.system(size: 9, weight: .regular))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.75))
                            .clipShape(Capsule())
                    }
                    if meal.ownBreakfastAmount > 0 {
                        Text("☕ +\(meal.ownBreakfastAmount.euroFormatted)")
                            .font(.system(size: 9, weight: .regular))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.75))
                            .clipShape(Capsule())
                    }
                    if monteurszulage > 0 {
                        Text("🔧 Lohn +\(monteurszulage.euroFormatted)")
                            .font(.system(size: 9, weight: .regular))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.75))
                            .clipShape(Capsule())
                    }
                    if wochenendzulage > 0 {
                        Text("📅 Lohn +\(wochenendzulage.euroFormatted)")
                            .font(.system(size: 9, weight: .regular))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.75))
                            .clipShape(Capsule())
                    }
                    Text(stufeBadge)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(allowanceColor.opacity(0.75))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var allowanceColor: Color {
        allowance == 0 ? Color(.systemGray2) : .iosGreen
    }

    private var regionColor: Color {
        switch meal.region {
        case .inland:  return .blue
        case .schweiz: return .red
        case .ausland: return .iosIndigo
        }
    }

    private var stufeBadge: String {
        store.effectiveAllowanceLabel(for: meal)
    }
}

// MARK: - Meal Form
enum MealFormMode { case add; case edit(MealEntry) }

/// Grund für einen Wochenend-/Feiertagseintrag – muss bei Sa/So explizit gewählt werden,
/// bevor gespeichert werden kann (Schutz gegen versehentliche Einträge durch Tippfehler beim Datum).
enum WeekendReason {
    case none, worked, awayOnly
}

struct MealFormView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var lm: LocalizationManager

    let mode: MealFormMode

    @State private var date              = Date()
    @State private var startTime         = Calendar.current.date(bySettingHour: 8,  minute: 0, second: 0, of: Date())!
    @State private var endTime           = Calendar.current.date(bySettingHour: 17, minute: 0, second: 0, of: Date())!
    @State private var note              = ""
    @State private var region            : TravelRegion = .inland
    @State private var breakfastChecked  = false   // Häkchen: Verpflegung von Dritten gestellt?
    @State private var ownBreakfastStr   = ""       // Eigenes Frühstück (selbst bezahlt)
    @State private var pauseMinutes: Int = 0
    @State private var includeTodaysTrips: Bool = true
    @State private var useManualHours: Bool = false
    @State private var manualHoursStr: String = ""
    @State private var workedAtPlant: Bool = false  // Am Werk (Heimatbetrieb) gearbeitet
    @State private var isHoliday: Bool = false
    @State private var isTraining: Bool = false
    @State private var weekendReason: WeekendReason = .none
    // v1.18 – Gesetzlicher Modus
    @State private var dayType: DayType = .automatisch
    @State private var providedBreakfast: Bool = false
    @State private var providedLunch:     Bool = false
    @State private var providedDinner:    Bool = false

    private var isEdit: Bool { if case .edit = mode { return true }; return false }
    private var editingMeal: MealEntry? { if case .edit(let m) = mode { return m }; return nil }

    /// Bei manueller Gesamtzeit-Eingabe wird die Endzeit aus Beginn + eingegebener Stundenzahl
    /// berechnet, statt sie separat per DatePicker zu erfassen.
    private var effectiveEndTime: Date {
        guard useManualHours else {
            return rolledOverIfNeeded(anchoredToFormDate(endTime), after: anchoredToFormDate(startTime))
        }
        let h = parseCurrency(manualHoursStr)
        return anchoredToFormDate(startTime).addingTimeInterval(h * 3600)
    }

    private var hours: Double {
        max(0, effectiveEndTime.timeIntervalSince(anchoredToFormDate(startTime)) / 3600)
    }
    private var rates: MealRates { store.mealRates(for: region) }
    /// Betrag aus Einstellungen – wird beim Setzen des Häkchens übernommen
    private var breakfastAmt: Double { breakfastChecked ? store.breakfastFlat : 0 }

    private var ownBreakfastAmt: Double { Double(ownBreakfastStr.replacingOccurrences(of: ",", with: ".")) ?? 0 }

    private var currentMeal: MealEntry {
        MealEntry(id: editingMeal?.id ?? UUID(), date: date,
                  startTime: anchoredToFormDate(startTime), endTime: effectiveEndTime,
                  note: note, region: region,
                  breakfastAmount: breakfastAmt, ownBreakfastAmount: ownBreakfastAmt,
                  pauseMinutes: pauseMinutes,
                  excludeTrips: useManualHours || !includeTodaysTrips,
                  workedAtPlant: workedAtPlant, isHoliday: isHoliday, isTraining: isTraining,
                  weekendAwayOnly: weekendReason == .awayOnly,
                  dayType: dayType,
                  providedBreakfast: providedBreakfast, providedLunch: providedLunch, providedDinner: providedDinner)
    }
    private var currentAllowance: Double { store.effectiveAllowance(for: currentMeal) }
    private var currentLabel: String { store.effectiveAllowanceLabel(for: currentMeal) }
    private var currentMonteurszulage: Double { store.monteurszulage(for: currentMeal) }
    private var currentWochenendzulage: Double { store.wochenendzulage(for: currentMeal) }
    private var isWeekend: Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        return weekday == 1 || weekday == 7
    }
    /// An Sa/So muss explizit gewählt werden, ob gearbeitet wurde oder man nur unterwegs/nicht
    /// zuhause war – bevor gespeichert werden kann (Schutz gegen Tippfehler beim Datum).
    private var canSave: Bool { !isWeekend || weekendReason != .none }

    var body: some View {
        NavigationStack {
            Form {
                // ── Fahrten dieses Tages (Kontext) ──
                let tripsToday = store.trips.filter {
                    Calendar.current.isDate($0.date, inSameDayAs: date)
                }
                if !tripsToday.isEmpty {
                    Section {
                        ForEach(tripsToday.sorted(by: { ($0.startTime ?? $0.date) < ($1.startTime ?? $1.date) })) { trip in
                            HStack(spacing: 10) {
                                Image(systemName: "car.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 13))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(trip.from) → \(trip.to)")
                                        .font(.system(size: 13, weight: .regular))
                                    if let st = trip.startTime, let et = trip.endTime {
                                        Text("\(st.timeOnly) – \(et.timeOnly)  ·  \(trip.fahrzeitText ?? "")")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    } else if let fz = trip.fahrzeitText {
                                        Text(fz).font(.caption).foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                        // Hinweis wenn Startzeit von Fahrt übernommen
                        if let lastEnd = tripsToday.compactMap({ $0.endTime }).max(),
                           !isEdit {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.caption)
                                Text("Arbeitszeit beginnt ab \(lastEnd.timeOnly) (Fahrtenende)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        Toggle(isOn: $includeTodaysTrips) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.forwardslash.minus")
                                    .foregroundColor(includeTodaysTrips ? .blue : .secondary)
                                    .font(.caption)
                                Text("Fahrzeit in Abwesenheit einrechnen")
                                    .font(.caption)
                                    .foregroundColor(includeTodaysTrips ? .primary : .secondary)
                            }
                        }
                        .tint(.blue)
                    } header: {
                        Label("Fahrten heute", systemImage: "car.fill")
                    }
                }

                // ── Region ──
                Section {
                    Picker(lm.t("common.region"), selection: $region) {
                        ForEach(TravelRegion.allCases, id: \.self) { r in
                            Label(r.localizedName, systemImage: r.icon).tag(r)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical, 4)

                    if region == .ausland {
                        Toggle(isOn: $workedAtPlant) {
                            HStack(spacing: 8) {
                                Label("Am Werk (\(store.werkOrt)) gearbeitet", systemImage: "building.2.fill")
                            }
                        }
                        .tint(.blue)
                    }
                } header: {
                    Text(lm.t("meals.region"))
                } footer: {
                    if region == .schweiz {
                        Text("Schweiz-Zulage (\(store.monteurszulageSchweiz.chfFormatted)) gilt automatisch, da das Werk (\(store.werkOrt)) selbst in der Schweiz liegt.")
                    } else if region == .ausland {
                        Text(workedAtPlant
                             ? "Am Werk (\(store.werkOrt)) gilt die Schweiz-Zulage (\(store.monteurszulageSchweiz.chfFormatted))."
                             : "Außerhalb des Werks gilt die Auslands-Zulage (\(store.monteurszulageAusland.euroFormatted)).")
                    }
                }

                // ── Feiertag / Weiterbildung (für Wochenendzulage) ──
                Section {
                    Toggle(isOn: $isHoliday) {
                        Label("Feiertag", systemImage: "calendar.badge.exclamationmark")
                    }
                    .tint(.blue)
                    Toggle(isOn: $isTraining) {
                        Label("Weiterbildung / Schulung", systemImage: "graduationcap.fill")
                    }
                    .tint(.blue)
                } footer: {
                    Text("An Samstagen, Sonntagen oder Feiertagen gilt zusätzlich eine Wochenendzulage – außer bei Weiterbildung/Schulung.")
                }

                // ── Arbeitszeit ──
                Section("Arbeitszeit") {
                    DatePicker(lm.t("common.date"),   selection: $date,      displayedComponents: .date)
                    if weekendReason != .awayOnly {
                        Toggle(isOn: $useManualHours.animation()) {
                            Label("Gesamtzeit manuell eingeben", systemImage: "clock.badge.checkmark")
                        }
                        .onChange(of: useManualHours) { _, newValue in
                            if newValue { includeTodaysTrips = false }
                        }
                        if useManualHours {
                            DatePicker("Beginn", selection: $startTime, displayedComponents: .hourAndMinute)
                            HStack {
                                Label("Abwesenheit gesamt", systemImage: "hourglass")
                                Spacer()
                                TextField("10", text: $manualHoursStr)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 60)
                                Text("Std.").foregroundColor(.secondary)
                            }
                            Text("Fahrt-, Arbeits- und Aufenthaltszeiten müssen nicht einzeln erfasst werden – die eingegebene Gesamtzeit wird direkt für die Verpflegungspauschale verwendet.")
                                .font(.caption2).foregroundColor(.secondary)
                        } else {
                        DatePicker(lm.t("meals.begin"),  selection: $startTime, displayedComponents: .hourAndMinute)
                        DatePicker(lm.t("meals.end"),    selection: $endTime,   displayedComponents: .hourAndMinute)
                        if anchoredToFormDate(endTime) < anchoredToFormDate(startTime) {
                            HStack(spacing: 6) {
                                Image(systemName: "moon.stars.fill").foregroundColor(.purple).font(.caption)
                                Text("Ende am Folgetag").font(.caption).foregroundColor(.purple)
                            }
                        }
                        HStack {
                            Label("Pause (Minuten)", systemImage: "pause.circle.fill")
                                .foregroundColor(.orange)
                            Spacer()
                            Stepper("\(pauseMinutes) min", value: $pauseMinutes, in: 0...120, step: 15)
                                .labelsHidden()
                            Text("\(pauseMinutes) min")
                                .foregroundColor(.secondary)
                                .frame(width: 55, alignment: .trailing)
                        }
                        }
                    } else {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill").foregroundColor(.blue)
                            Text("Keine Arbeitszeit – es gilt automatisch die volle Tagespauschale.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    HStack {
                        Label(lm.t("common.note"), systemImage: "note.text")
                        Spacer()
                        TextField(lm.t("common.optional"), text: $note).multilineTextAlignment(.trailing)
                    }
                }

                // ── Wochenend-Schutz ──
                if isWeekend {
                    Section {
                        Button {
                            if weekendReason == .awayOnly {
                                // Zurück zu "Gearbeitet": Arbeitszeit auf sinnvollen Default zurücksetzen
                                startTime = Calendar.current.date(bySettingHour: 8,  minute: 0, second: 0, of: date) ?? startTime
                                endTime   = Calendar.current.date(bySettingHour: 17, minute: 0, second: 0, of: date) ?? endTime
                            }
                            weekendReason = .worked
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: weekendReason == .worked ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(.orange)
                                Text("Gearbeitet")
                                    .foregroundColor(.primary)
                            }
                        }
                        Button {
                            // Keine Arbeitszeit: Start/Ende auf 0 Stunden setzen (Pauschale wird
                            // unabhängig davon automatisch auf den vollen Tagessatz gesetzt).
                            endTime = startTime
                            pauseMinutes = 0
                            weekendReason = .awayOnly
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: weekendReason == .awayOnly ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(.orange)
                                Text("Wochenende")
                                    .foregroundColor(.primary)
                            }
                        }
                    } footer: {
                        Text("An Samstagen und Sonntagen wird normalerweise keine Arbeitszeit erfasst. Bitte wähle, ob du gearbeitet hast (dann gilt zusätzlich die Wochenendzulage und die Arbeitszeit wird erfasst) oder \"Wochenende\" (keine Arbeitszeit, aber die volle Verpflegungspauschale gilt automatisch, keine Wochenendzulage) – sonst lässt sich der Eintrag nicht speichern.")
                    }
                }

                // ── Gestellte Mahlzeiten (Gesetzlich) ──
                if store.mealMode == .gesetzlich {
                    let (_, fullR) = store.legalRates(for: region)
                    Section {
                        // Land (nur Ausland)
                        if region == .ausland {
                            Menu {
                                ForEach(BmfAuslandData.sorted) { entry in
                                    Button(entry.name) {
                                        store.abroadCountryName  = entry.name
                                        store.legalAbroadDay     = entry.day
                                        store.legalAbroadFullDay = entry.fullDay
                                    }
                                }
                            } label: {
                                HStack {
                                    Label("Land", systemImage: "globe.europe.africa.fill")
                                    Spacer()
                                    Text(store.abroadCountryName)
                                        .foregroundStyle(.secondary).font(.subheadline)
                                    Image(systemName: "chevron.up.chevron.down").foregroundStyle(.secondary).font(.caption)
                                }
                            }
                        }
                        // Tagesart
                        Picker("Reisetag", selection: $dayType) {
                            ForEach(DayType.allCases, id: \.self) { dt in
                                Text(dt.localizedName).tag(dt)
                            }
                        }
                        .pickerStyle(.menu)

                        // Gestellte Mahlzeiten
                        Toggle(isOn: $providedBreakfast) {
                            HStack {
                                Label("Frühstück gestellt", systemImage: "cup.and.saucer.fill")
                                Spacer()
                                if providedBreakfast {
                                    Text("−\(String(format: "%.2f", fullR * 0.20).replacingOccurrences(of: ".", with: ",")) €")
                                        .font(.caption).foregroundColor(.red)
                                }
                            }
                        }.tint(.red)
                        Toggle(isOn: $providedLunch) {
                            HStack {
                                Label("Mittagessen gestellt", systemImage: "fork.knife")
                                Spacer()
                                if providedLunch {
                                    Text("−\(String(format: "%.2f", fullR * 0.40).replacingOccurrences(of: ".", with: ",")) €")
                                        .font(.caption).foregroundColor(.red)
                                }
                            }
                        }.tint(.red)
                        Toggle(isOn: $providedDinner) {
                            HStack {
                                Label("Abendessen gestellt", systemImage: "moon.stars.fill")
                                Spacer()
                                if providedDinner {
                                    Text("−\(String(format: "%.2f", fullR * 0.40).replacingOccurrences(of: ".", with: ",")) €")
                                        .font(.caption).foregroundColor(.red)
                                }
                            }
                        }.tint(.red)
                    } header: {
                        Text("Mehrtägige Reise & Mahlzeiten")
                    } footer: {
                        Text("Kürzungen berechnen sich immer auf Basis des vollen 24-Stunden-Satzes (\(String(format: "%.0f €", fullR))). Frühstück = 20 %, Mittag/Abend je 40 %.")
                            .font(.caption)
                    }
                }

                // ── Frühstück (Eigene Stufen) ──
                if store.mealMode == .eigeneStufen {
                    Section {
                        Toggle(isOn: $breakfastChecked) {
                            HStack(spacing: 8) {
                                Label("Verpflegung von Dritten bezahlt", systemImage: "cup.and.saucer.fill")
                                if breakfastChecked {
                                    Text("−\(store.breakfastFlat.euroFormatted)")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.red.opacity(0.12))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .tint(.red)

                        HStack {
                            Label("Eigenes Frühstück", systemImage: "sunrise.fill")
                                .foregroundColor(.orange)
                            Spacer()
                            TextField("0,00", text: $ownBreakfastStr)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text("€").foregroundColor(.secondary)
                        }
                    } header: {
                        Text("Frühstück")
                    } footer: {
                        Text("Verpflegung von Dritten: Pauschale (\(store.breakfastFlat.euroFormatted)) wird abgezogen. Eigenes Frühstück: selbst bezahlter Betrag wird zur Erstattung addiert.")
                            .font(.caption)
                    }
                }

                // ── Eigenes Frühstück (immer im Gesetzlich-Modus) ──
                if store.mealMode == .gesetzlich {
                    Section {
                        HStack {
                            Label("Eigenes Frühstück", systemImage: "sunrise.fill")
                                .foregroundColor(.orange)
                            Spacer()
                            TextField("0,00", text: $ownBreakfastStr)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text("€").foregroundColor(.secondary)
                        }
                    } footer: {
                        Text("Selbst bezahltes Frühstück wird zur Erstattung addiert.")
                            .font(.caption)
                    }
                }

                // ── Ergebnis ──
                Section(lm.t("meals.result")) {
                    // Fahrzeit + Arbeitszeit kombiniert anzeigen
                    let tripsForResult = includeTodaysTrips ? store.trips.filter {
                        Calendar.current.isDate($0.date, inSameDayAs: date)
                    } : []
                    let earliestTripStart = tripsForResult.compactMap { $0.startTime }.min()
                    let totalHours: Double = {
                        if let start = earliestTripStart {
                            let end = rolledOverIfNeeded(anchoredToFormDate(endTime), after: start)
                            return max(0, end.timeIntervalSince(start) / 3600.0)
                        }
                        return hours
                    }()

                    VStack(alignment: .leading, spacing: 6) {
                        if let tripStart = earliestTripStart {
                            HStack {
                                Image(systemName: "car.fill").foregroundColor(.blue).font(.caption)
                                Text("Abfahrt \(tripStart.timeOnly)")
                                    .font(.caption).foregroundColor(.secondary)
                                Text("→")
                                    .font(.caption).foregroundColor(.secondary)
                                Image(systemName: "briefcase.fill").foregroundColor(.green).font(.caption)
                                Text("Arbeitsende \(endTime.timeOnly)")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            HStack {
                                Text("Gesamtarbeitszeit")
                                Spacer()
                                Text(String(format: "%.1f Stunden", totalHours))
                                    .foregroundColor(.blue).fontWeight(.regular)
                            }
                            .font(.subheadline)
                        } else {
                            HStack {
                                Text("Arbeitszeit")
                                Spacer()
                                Text(String(format: "%.1f Stunden", hours))
                                    .foregroundColor(.secondary)
                            }
                            .font(.subheadline)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4).fill(Color(.systemFill)).frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(progressColor)
                                    .frame(width: geo.size.width * min(1, totalHours / 12), height: 8)
                                    .animation(.spring(response: 0.4), value: totalHours)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.vertical, 4)

                    // Pauschale basierend auf Gesamtarbeitszeit (oder nur Arbeitszeit wenn Toggle aus)
                    // Gleiche id wie beim Speichern (editingMeal?.id), damit totalWorkHours(for:)
                    // diesen Entwurf korrekt erkennt statt ihn als fremden, zusätzlichen Eintrag
                    // zu zählen oder (bei neuen Einträgen) komplett zu übersehen.
                    let effectiveMeal = MealEntry(
                        id: editingMeal?.id ?? UUID(),
                        date: date,
                        startTime: earliestTripStart ?? anchoredToFormDate(startTime),
                        endTime: effectiveEndTime, note: note, region: region,
                        breakfastAmount: breakfastAmt,
                        ownBreakfastAmount: ownBreakfastAmt,
                        pauseMinutes: pauseMinutes,
                        excludeTrips: useManualHours || !includeTodaysTrips,
                        workedAtPlant: workedAtPlant,
                        weekendAwayOnly: weekendReason == .awayOnly,
                        dayType: dayType,
                        providedBreakfast: providedBreakfast, providedLunch: providedLunch, providedDinner: providedDinner
                    )
                    let effectiveAmt = store.effectiveAllowance(for: effectiveMeal)
                    let effectiveLabel = store.effectiveAllowanceLabel(for: effectiveMeal)
                    LabeledRow(label: lm.t("meals.level"),
                               value: effectiveLabel,
                               valueColor: progressColor)

                    // Gesamt
                    HStack {
                        Text(lm.t("meals.allowance")).fontWeight(.regular)
                        Spacer()
                        Text(effectiveAmt.euroFormatted)
                            .font(.system(size: 18, weight: .regular, design: .monospaced))
                            .foregroundColor(.iosGreen)
                    }
                }

                // ── Monteurszulage (separat, NICHT Teil der Erstattung) ──
                if currentMonteurszulage > 0 {
                    Section {
                        HStack {
                            Label("Monteurszulage", systemImage: "wrench.and.screwdriver.fill")
                                .foregroundColor(.blue)
                            Spacer()
                            Text("+\(currentMonteurszulage.euroFormatted)")
                                .font(.system(size: 18, weight: .regular, design: .monospaced))
                                .foregroundColor(.blue)
                        }
                    } footer: {
                        Text("Wird über den Lohn ausbezahlt, nicht über die Spesen. Daher separat ausgewiesen und nicht in der Erstattung oben enthalten.")
                    }
                }

                // ── Wochenend-/Feiertagszulage (separat, NICHT Teil der Erstattung) ──
                if currentWochenendzulage > 0 {
                    Section {
                        HStack {
                            Label("Wochenend-/Feiertagszulage", systemImage: "calendar.badge.exclamationmark")
                                .foregroundColor(.blue)
                            Spacer()
                            Text("+\(currentWochenendzulage.euroFormatted)")
                                .font(.system(size: 18, weight: .regular, design: .monospaced))
                                .foregroundColor(.blue)
                        }
                    } footer: {
                        Text("Wird über den Lohn ausbezahlt, nicht über die Spesen. Daher separat ausgewiesen und nicht in der Erstattung oben enthalten.")
                    }
                }

                // ── Info-Tabelle ──
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        if store.mealMode == .gesetzlich {
                            let (dayR, fullR) = store.legalRates(for: region)
                            stufenRow("bis 8 h (eintägig)", "0,00 €")
                            stufenRow("ab 8 h / An- & Abreisetag", String(format: "%.2f €", dayR).replacingOccurrences(of: ".", with: ","))
                            stufenRow("voller Tag (24 h)", String(format: "%.2f €", fullR).replacingOccurrences(of: ".", with: ","))
                        } else {
                            stufenRow("< 1 h",   "0,00 €")
                            stufenRow("1 – 3 h", rates.rate1to3.euroFormatted)
                            stufenRow("3 – 6 h", rates.rate3to6.euroFormatted)
                            stufenRow("ab 6 h",  rates.rate6plus.euroFormatted)
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
                } header: {
                    Text("\(lm.t("meals.allowance")) (\(region.localizedName)) · \(store.mealMode.localizedName)")
                }
            }
            .navigationTitle(isEdit ? lm.t("meals.form.edit") : lm.t("meals.form.new"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(lm.t("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEdit ? lm.t("action.save") : lm.t("action.add")) { save() }
                        .fontWeight(.regular)
                        .disabled(!canSave)
                }
            }
            .onAppear { prefill() }
        }
    }

    @ViewBuilder
    private func stufenRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).frame(width: 70, alignment: .leading)
            Text(value)
        }
    }

    private var progressColor: Color {
        switch hours {
        case ..<1:  return Color(.systemGray)
        case ..<3:  return .iosOrange.opacity(0.7)
        case ..<6:  return .iosOrange
        default:    return .iosGreen
        }
    }

    private func prefill() {
        if let m = editingMeal {
            date                = m.date
            startTime           = m.startTime
            endTime             = m.endTime
            note                = m.note
            region              = m.region
            breakfastChecked    = m.breakfastAmount > 0
            pauseMinutes        = m.pauseMinutes
            includeTodaysTrips  = !m.excludeTrips
            // Die Beginn-/Ende-Picker zeigen nur Uhrzeiten ohne Datum und können über
            // anchoredToFormDate/rolledOverIfNeeded höchstens einen einmaligen Tagessprung
            // abbilden. Lässt sich die real gespeicherte Dauer damit nicht mehr exakt
            // rekonstruieren (z. B. eine über "Gesamtzeit manuell eingeben" erfasste, mehr als
            // 24-stündige Abwesenheit), würde ein erneutes Öffnen zum Bearbeiten die Dauer sonst
            // unbemerkt auf die Differenz der reinen Uhrzeiten zusammenstutzen. Der manuelle
            // Modus wird deshalb automatisch wiederhergestellt, sobald das passiert.
            let realDuration = m.endTime.timeIntervalSince(m.startTime)
            let anchoredStart = anchoredToFormDate(m.startTime)
            let reconstructedEnd = rolledOverIfNeeded(anchoredToFormDate(m.endTime), after: anchoredStart)
            let reconstructedDuration = reconstructedEnd.timeIntervalSince(anchoredStart)
            if abs(realDuration - reconstructedDuration) > 60 {
                useManualHours = true
                manualHoursStr = String(format: "%.2f", realDuration / 3600).replacingOccurrences(of: ".", with: ",")
            }
            workedAtPlant       = m.workedAtPlant
            isHoliday           = m.isHoliday
            isTraining          = m.isTraining
            // bestehender Eintrag: keine erneute Bestätigung nötig – Grund aus dem Eintrag übernehmen
            weekendReason       = m.weekendAwayOnly ? .awayOnly : .worked
            dayType             = m.dayType
            providedBreakfast   = m.providedBreakfast
            providedLunch       = m.providedLunch
            providedDinner      = m.providedDinner
            if m.ownBreakfastAmount > 0 {
                ownBreakfastStr = String(format: "%.2f", m.ownBreakfastAmount).replacingOccurrences(of: ".", with: ",")
            }
        } else {
            // Neuer Eintrag: Startzeit = Endzeit der letzten Fahrt des Tages (falls vorhanden)
            let cal = Calendar.current
            let today = date
            let tripsToday = store.trips.filter { cal.isDate($0.date, inSameDayAs: today) }
            if let lastTripEnd = tripsToday.compactMap({ $0.endTime }).max() {
                startTime = lastTripEnd
                // Endzeit = letzte Fahrt Ende + 8h (Richtwert)
                endTime = cal.date(byAdding: .hour, value: 8, to: lastTripEnd) ?? endTime
            }
        }
    }

    /// Verankert Stunde/Minute von [t] am Kalendertag von [date]. Ohne das kann eine Uhrzeit,
    /// die einmal über Mitternacht vorausgefüllt wurde (z. B. "Ende = letzte Fahrt + 8h"), beim
    /// späteren Nachjustieren über den Stunde/Minute-Picker unbemerkt auf dem falschen Tag
    /// hängen bleiben – die Anzeige zeigt weiterhin nur die Uhrzeit, aber die gespeicherte
    /// Dauer wäre dann um ~24 Std. zu lang (siehe totalWorkHours bei excludeTrips = true).
    private func anchoredToFormDate(_ t: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second], from: t)
        return cal.date(bySettingHour: comps.hour ?? 0, minute: comps.minute ?? 0,
                         second: comps.second ?? 0, of: date) ?? t
    }

    private func save() {
        let meal = MealEntry(id: editingMeal?.id ?? UUID(), date: date,
                             startTime: anchoredToFormDate(startTime), endTime: effectiveEndTime,
                             note: note, region: region,
                             breakfastAmount: breakfastAmt,
                             ownBreakfastAmount: ownBreakfastAmt,
                             pauseMinutes: pauseMinutes,
                             excludeTrips: useManualHours || !includeTodaysTrips,
                             workedAtPlant: workedAtPlant, isHoliday: isHoliday, isTraining: isTraining,
                             weekendAwayOnly: weekendReason == .awayOnly,
                             dayType: dayType,
                             providedBreakfast: providedBreakfast, providedLunch: providedLunch, providedDinner: providedDinner,
                             // Nachträgliche Bearbeitung eines bestehenden Eintrags nachvollziehbar
                             // markieren, ohne eine neue Erfassung dadurch als "bearbeitet" zu zeigen.
                             editedAt: isEdit ? Date() : editingMeal?.editedAt)
        if isEdit {
            store.updateMeal(meal)
            AppLogger.shared.log("Verpflegung aktualisiert: \(meal.date.shortDate), \(meal.startTime.timeOnly)–\(meal.endTime.timeOnly)", level: .store)
        } else {
            store.addMeal(meal)
            AppLogger.shared.log("Verpflegung gespeichert: \(meal.date.shortDate), \(meal.startTime.timeOnly)–\(meal.endTime.timeOnly)", level: .store)
        }
        dismiss()
    }
}
