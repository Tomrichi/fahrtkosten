import SwiftUI
import Charts

// MARK: - Statistik View
struct StatistikView: View {
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var lm: LocalizationManager
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var selectedTab: StatTab = .monate

    private var availableYears: [Int] {
        let years = Set(store.trips.map { Calendar.current.component(.year, from: $0.date) })
        return years.sorted().reversed()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Jahr-Picker
                yearPicker

                // Jahres-Zusammenfassung
                jahresSummary

                // Tab-Auswahl
                tabPicker

                // Inhalt je nach Tab
                switch selectedTab {
                case .monate:   monatsChart
                case .strecken: streckenListe
                case .steuer:   steuerAuswertung
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Jahr Picker
    private var yearPicker: some View {
        HStack {
            Button {
                if let prev = availableYears.last(where: { $0 < selectedYear }) {
                    selectedYear = prev
                }
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(availableYears.contains(where: { $0 < selectedYear }) ? .primary : .secondary.opacity(0.3))
            }
            .accessibilityLabel("Vorheriges Jahr")
            .accessibilityHint("Wechselt zu \(selectedYear - 1)")
            .disabled(!availableYears.contains(where: { $0 < selectedYear }))
            Spacer()
            Text(String(selectedYear))
                .font(.title3.bold())
                .accessibilityLabel("Jahr \(selectedYear)")
            Spacer()
            Button {
                if let next = availableYears.first(where: { $0 > selectedYear }) {
                    selectedYear = next
                }
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(availableYears.contains(where: { $0 > selectedYear }) ? .primary : .secondary.opacity(0.3))
            }
            .accessibilityLabel("Nächstes Jahr")
            .accessibilityHint("Wechselt zu \(selectedYear + 1)")
            .disabled(!availableYears.contains(where: { $0 > selectedYear }))
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }

    // MARK: - Jahres-Zusammenfassung
    private var jahresSummary: some View {
        let trips     = tripsForYear
        let km        = trips.reduce(0) { $0 + $1.km }
        // Erstattung: nur geschäftliche Fahrten sind nach § 9 EStG erstattungsfähig.
        let euro      = tripReimbursement(trips, rate: store.kmRate)
        let avgKm     = trips.isEmpty ? 0.0 : km / Double(trips.count)
        let kmBiz     = trips.filter { !$0.isStorno }.reduce(0) { $0 + $1.businessKm }
        // kmPrivat aus der stornofreien Gesamtstrecke ableiten, nicht aus `km` (das auch
        // stornierte Fahrten enthält) – sonst landet bei einer stornierten gemischten/privaten
        // Fahrt deren volle Strecke fälschlich im Privatanteil, obwohl `kmBiz` sie schon korrekt
        // ausschließt.
        let kmNonStorno = trips.filter { !$0.isStorno }.reduce(0) { $0 + $1.km }
        let kmPrivat  = kmNonStorno - kmBiz
        let bizPct    = km > 0 ? kmBiz / km * 100 : 0
        let privatPct = km > 0 ? kmPrivat / km * 100 : 0

        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                summaryTile(icon: "car.fill",        color: .orange, value: "\(trips.count)",   label: lm.t("stat.trips.label"))
                summaryTile(icon: "road.lanes",      color: .blue,   value: "\(Int(km)) km",    label: lm.t("stat.km.label"))
            }
            HStack(spacing: 12) {
                summaryTile(icon: "eurosign.circle", color: .green,  value: euro.euroFormatted, label: lm.t("stat.reimbursement.label"))
                summaryTile(icon: "arrow.left.and.right", color: .purple,
                            value: trips.isEmpty ? "–" : String(format: "%.1f km", avgKm).replacingOccurrences(of: ".", with: ","),
                            label: "Ø km/Fahrt")
            }
            if !trips.isEmpty {
                HStack(spacing: 12) {
                    summaryTile(icon: "briefcase.fill", color: .blue,
                                value: "\(Int(kmBiz)) km",
                                label: "Geschäftlich (\(Int(bizPct.rounded())) %)")
                    summaryTile(icon: "person.fill", color: .orange,
                                value: "\(Int(kmPrivat)) km",
                                label: "Privat (\(Int(privatPct.rounded())) %)")
                }
            }
        }
    }

    private func summaryTile(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .accessibilityHidden(true)
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Tab Picker
    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(StatTab.allCases) { tab in
                Button {
                    withOptionalAnimation(.easeInOut(duration: 0.2)) { selectedTab = tab }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 12))
                            .accessibilityHidden(true)
                        Text({
                            switch tab {
                            case .monate:   return lm.t("stat.tab.months")
                            case .strecken: return lm.t("stat.tab.routes")
                            case .steuer:   return lm.t("stat.tab.tax")
                            }
                        }())
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? .white : .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        selectedTab == tab
                            ? Color.orange
                            : Color.clear
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .accessibilityAddTraits(selectedTab == tab ? [.isSelected] : [])
            }
        }
        .padding(4)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityLabel("Ansicht wählen")
    }

    // MARK: - Monats-Chart
    private var monatsChart: some View {
        let data     = monthlyData
        let prevData = monthlyDataForYear(selectedYear - 1)
        let hasPrev  = prevData.contains { $0.euro > 0 }

        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(lm.t("stat.reimbursement.per.month"))
                    .font(.headline)
                Spacer()
                if hasPrev {
                    HStack(spacing: 8) {
                        legendDot(color: .orange.opacity(0.45), label: String(selectedYear))
                        legendDot(color: .blue.opacity(0.35),   label: String(selectedYear - 1))
                    }
                }
            }

            if data.allSatisfy({ $0.euro == 0 }) {
                emptyState(icon: "chart.bar.xaxis", text: "Keine Fahrten in \(selectedYear)")
            } else {
                Chart {
                    ForEach(data) { item in
                        BarMark(
                            x: .value("Monat", item.shortMonth),
                            y: .value("Euro", item.euro),
                            width: hasPrev ? .ratio(0.45) : .automatic
                        )
                        .foregroundStyle(item.isCurrentMonth ? Color.orange : Color.orange.opacity(0.55))
                        .cornerRadius(4)
                        .position(by: .value("Jahr", "aktuell"))
                    }
                    if hasPrev {
                        ForEach(prevData) { item in
                            BarMark(
                                x: .value("Monat", item.shortMonth),
                                y: .value("Euro", item.euro),
                                width: .ratio(0.45)
                            )
                            .foregroundStyle(Color.blue.opacity(0.35))
                            .cornerRadius(4)
                            .position(by: .value("Jahr", "vorjahr"))
                        }
                    }
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel().font(.system(size: 10))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text("\(Int(v))€").font(.system(size: 10))
                            }
                        }
                        AxisGridLine()
                    }
                }

                // Spitzenwert
                if let best = data.max(by: { $0.euro < $1.euro }), best.euro > 0 {
                    HStack {
                        Image(systemName: "trophy.fill").foregroundColor(.orange)
                            .accessibilityHidden(true)
                        Text("**\(best.month)** · \(best.euro.euroFormatted)")
                            .font(.subheadline)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityElement(children: .combine)
                }

                // ── Monatliche km-Aufteilung Geschäftlich/Privat ──────────
                monatsKmTabelle(data)
            }

            // ── Wochentags-Verteilung ──────────────────────────────────
            weekdayChart
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func monatsKmTabelle(_ data: [MonthData]) -> some View {
        let monthsWithKm = data.filter { $0.kmTotal > 0 }
        return Group {
            if !monthsWithKm.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Kilometer: Geschäftlich / Privat")
                        .font(.subheadline.bold())
                    VStack(spacing: 0) {
                        ForEach(monthsWithKm) { item in
                            HStack {
                                Text(item.month)
                                    .font(.caption)
                                    .frame(width: 70, alignment: .leading)
                                Text("\(Int(item.kmTotal)) km")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("\(Int(item.kmGeschaeftlich)) km (\(Int(item.geschaeftlichPercent.rounded())) %)")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                                Text("·")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text("\(Int(item.kmPrivat)) km (\(Int(item.privatPercent.rounded())) %)")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                            }
                            .padding(.vertical, 6)
                            Divider()
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
    }

    // MARK: - Wochentags-Chart
    private var weekdayChart: some View {
        let data = weekdayData
        guard data.contains(where: { $0.count > 0 }) else { return AnyView(EmptyView()) }
        let maxCount = data.map(\.count).max() ?? 1

        return AnyView(VStack(alignment: .leading, spacing: 10) {
            Divider()
            Text("Fahrten nach Wochentag")
                .font(.subheadline.bold())

            Chart(data) { item in
                BarMark(
                    x: .value("Tag", item.shortDay),
                    y: .value("Fahrten", item.count)
                )
                .foregroundStyle(item.count == maxCount ? Color.orange : Color.orange.opacity(0.4))
                .cornerRadius(4)
                .annotation(position: .top) {
                    if item.count > 0 {
                        Text("\(item.count)").font(.system(size: 9, weight: .medium)).foregroundColor(.secondary)
                    }
                }
            }
            .frame(height: 110)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel().font(.system(size: 11))
                }
            }
            .chartYAxis(.hidden)
        })
    }

    // MARK: - Häufigste Strecken
    private var streckenListe: some View {
        let strecken = topRoutes

        return VStack(alignment: .leading, spacing: 16) {
            Text(lm.t("stat.top.routes"))
                .font(.headline)

            if strecken.isEmpty {
                emptyState(icon: "road.lanes", text: "Keine Fahrten in \(selectedYear)")
            } else {
                let maxCount = strecken.first?.count ?? 1

                VStack(spacing: 10) {
                    ForEach(Array(strecken.enumerated()), id: \.element.route) { index, item in
                        HStack(spacing: 12) {
                            // Rang
                            Text("\(index + 1)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(.secondary)
                                .frame(width: 20)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.route)
                                    .font(.system(size: 14, weight: .medium))
                                    .lineLimit(1)
                                Text("\(item.count)× · Ø \(String(format: "%.0f", item.avgKm)) km · \((item.totalKm * store.kmRate).euroFormatted)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            // Balken
                            GeometryReader { geo in
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.orange.opacity(0.3 + 0.5 * Double(item.count) / Double(maxCount)))
                                    .frame(width: geo.size.width * CGFloat(item.count) / CGFloat(maxCount))
                            }
                            .frame(width: 50, height: 6)
                        }
                        .padding(12)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Steuer-Auswertung
    private var steuerAuswertung: some View {
        let trips   = tripsForYear
        // Nur geschäftliche Fahrten sind erstattungsfähig (§ 9 EStG).
        let km      = trips.filter { !$0.isStorno }.reduce(0) { $0 + $1.businessKm }
        let euro    = tripReimbursement(trips, rate: store.kmRate)
        let meals   = store.meals.filter { Calendar.current.component(.year, from: $0.date) == selectedYear }
        let hotels  = store.hotels.filter { Calendar.current.component(.year, from: $0.date) == selectedYear }
        let mealSum = meals.reduce(0.0) { $0 + store.effectiveAllowance(for: $1) }
        let hotelSum = hotels.reduce(0.0) { $0 + $1.amount(flat: store.hotelFlat) }
        let monteurszulageSum = store.totalMonteurszulage(meals)
        let gesamt  = euro + mealSum + hotelSum

        return VStack(alignment: .leading, spacing: 16) {
            Text(String(format: lm.t("stat.tax.year"), String(selectedYear)))
                .font(.headline)

            VStack(spacing: 0) {
                steuerZeile(icon: "car.fill",       color: .orange, label: "Fahrtkostenpauschale", value: euro,     detail: "\(Int(km)) km × \(store.kmRate.euroFormatted)")
                Divider().padding(.leading, 48)
                steuerZeile(icon: "fork.knife",     color: .green,  label: "Verpflegungskosten",   value: mealSum,  detail: "\(meals.count) Einträge")
                Divider().padding(.leading, 48)
                steuerZeile(icon: "bed.double.fill", color: .blue,  label: "Übernachtungskosten",  value: hotelSum, detail: "\(hotels.count) Nächte")
            }
            .background(Color(.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Gesamt
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: lm.t("stat.total.reimbursement"), String(selectedYear)))
                        .font(.subheadline.bold())
                    Text(lm.t("stat.tax.annex.n"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(gesamt.euroFormatted)
                    .font(.title3.bold())
                    .foregroundColor(.orange)
            }
            .padding(14)
            .background(Color.orange.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Monteurszulage – separat, NICHT Teil der Reisekosten-Erstattung
            if monteurszulageSum > 0 {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: lm.t("stat.mechanic.allowance"), String(selectedYear)))
                            .font(.subheadline.bold())
                        Text(lm.t("stat.payroll.note"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(monteurszulageSum.euroFormatted)
                        .font(.title3.bold())
                        .foregroundColor(.blue)
                }
                .padding(14)
                .background(Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Hinweis
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "info.circle")
                    .foregroundColor(.secondary)
                    .font(.footnote)
                    .accessibilityHidden(true)
                Text(lm.t("stat.disclaimer"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func steuerZeile(icon: String, color: Color, label: String, value: Double, detail: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(color.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.system(size: 14))
                Text(detail).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Text(value.euroFormatted)
                .font(.system(size: 14, weight: .semibold))
        }
        .padding(12)
    }

    // MARK: - Empty State
    private func emptyState(icon: String, text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(.secondary.opacity(0.4))
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Daten-Berechnung
    private var tripsForYear: [Trip] {
        store.trips.filter { Calendar.current.component(.year, from: $0.date) == selectedYear }
    }

    private var monthlyData: [MonthData] { monthlyDataForYear(selectedYear) }

    private func monthlyDataForYear(_ year: Int) -> [MonthData] {
        let cal = Calendar.current
        let now = Date()
        let currentMonth = cal.component(.month, from: now)
        let currentYear  = cal.component(.year, from: now)
        let trips = store.trips.filter { cal.component(.year, from: $0.date) == year }

        return (1...12).map { month in
            let monthTrips = trips.filter { cal.component(.month, from: $0.date) == month }
            let euro       = tripReimbursement(monthTrips, rate: store.kmRate)
            let kmBiz      = monthTrips.filter { !$0.isStorno }.reduce(0) { $0 + $1.businessKm }
            let kmPrivat   = monthTrips.filter { !$0.isStorno }.reduce(0) { $0 + $1.privateKm }
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "de_DE")
            var comps = DateComponents(); comps.month = month; comps.year = year
            let date = cal.date(from: comps) ?? Date()
            formatter.dateFormat = "MMM"
            let short = formatter.string(from: date)
            formatter.dateFormat = "MMMM"
            let full = formatter.string(from: date)
            return MonthData(
                month: full,
                shortMonth: short,
                euro: euro,
                kmGeschaeftlich: kmBiz,
                kmPrivat: kmPrivat,
                isCurrentMonth: month == currentMonth && year == currentYear
            )
        }
    }

    private var weekdayData: [WeekdayData] {
        let cal = Calendar.current
        // Mo=1…So=7 (ISO-Reihenfolge)
        let names = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
        var counts = Array(repeating: 0, count: 7)
        for trip in tripsForYear {
            // weekday: 1=So,2=Mo,…7=Sa → ISO-Index: (weekday+5)%7
            let wd = cal.component(.weekday, from: trip.date)
            let idx = (wd + 5) % 7
            counts[idx] += 1
        }
        return (0..<7).map { WeekdayData(shortDay: names[$0], count: counts[$0]) }
    }

    private var topRoutes: [RouteData] {
        var counts: [String: (count: Int, kmSum: Double)] = [:]
        for trip in tripsForYear {
            let key = "\(trip.from) → \(trip.to)"
            let existing = counts[key] ?? (0, 0)
            counts[key] = (existing.count + 1, existing.kmSum + trip.km)
        }
        return counts.map { key, val in
            RouteData(route: key, count: val.count, totalKm: val.kmSum, avgKm: val.count > 0 ? val.kmSum / Double(val.count) : 0)
        }
        .sorted { $0.count > $1.count }
        .prefix(10)
        .map { $0 }
    }
}

// MARK: - Hilfstypen
enum StatTab: String, CaseIterable, Identifiable {
    case monate   = "Monate"
    case strecken = "Strecken"
    case steuer   = "Steuer"

    var id: String { rawValue }
    var label: String { rawValue }
    var icon: String {
        switch self {
        case .monate:   return "chart.bar.fill"
        case .strecken: return "road.lanes"
        case .steuer:   return "doc.text.fill"
        }
    }
}

struct MonthData: Identifiable {
    let id = UUID()
    let month: String
    let shortMonth: String
    let euro: Double
    let kmGeschaeftlich: Double
    let kmPrivat: Double
    let isCurrentMonth: Bool

    var kmTotal: Double { kmGeschaeftlich + kmPrivat }
    var geschaeftlichPercent: Double { kmTotal > 0 ? kmGeschaeftlich / kmTotal * 100 : 0 }
    var privatPercent: Double { kmTotal > 0 ? kmPrivat / kmTotal * 100 : 0 }
}

struct RouteData {
    let route: String
    let count: Int
    let totalKm: Double
    let avgKm: Double
}

struct WeekdayData: Identifiable {
    let id = UUID()
    let shortDay: String
    let count: Int
}

// MARK: - Preview
#Preview {
    StatistikView()
        .environmentObject(DataStore())
}
