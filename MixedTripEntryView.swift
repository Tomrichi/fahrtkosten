import SwiftUI

// MARK: - Fahrt mit privater Unterbrechung (ersetzt die alte "Gemischt"-Einzeilen-Eingabe)
// Rechtlich korrekte Form einer Geschäftsfahrt mit privatem Abstecher: drei getrennte
// Fahrtenbuch-Einträge mit jeweils eigenem Kilometerstand, statt einer Zeile mit geschätztem
// Privatanteil (siehe Rechtsabgleich gegen hsf-rechtundsteuern.de). Führt den Nutzer durch die
// drei Etappen und legt am Ende drei normale `Trip`-Objekte an – kein neues Datenmodell-Feld,
// die Zusammengehörigkeit ergibt sich aus fortlaufendem Kilometerstand/Datum und der Notiz.

private enum MixedTripStep: Int {
    case leg1 = 0, leg2, leg3

    var title: String {
        switch self {
        case .leg1: return "Etappe 1 von 3 · Hinfahrt"
        case .leg2: return "Etappe 2 von 3 · Private Unterbrechung"
        case .leg3: return "Etappe 3 von 3 · Weiterfahrt"
        }
    }
}

struct MixedTripEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: DataStore

    @State private var step: MixedTripStep = .leg1
    @State private var date = Date()

    // Etappe 1 – geschäftlich, Hinfahrt
    @State private var from1 = ""
    @State private var to1 = ""
    @State private var purpose1 = ""
    @State private var kunde1 = ""
    @State private var km1String = ""
    @State private var odometerStart1Override = ""
    @State private var odometerEnd1String = ""

    // Etappe 2 – privat, Unterbrechung
    @State private var to2 = ""
    @State private var km2String = ""
    @State private var odometerEnd2String = ""

    // Etappe 3 – geschäftlich, Weiterfahrt
    @State private var to3 = ""
    @State private var purpose3 = ""
    @State private var kunde3 = ""
    @State private var km3String = ""
    @State private var odometerEnd3String = ""

    private var fahrtenbuchModus: Bool { store.fahrtenbuchModusEnabled }

    /// nil nur, wenn es noch gar keine vorherige Fahrt mit Kilometerstand gibt (erste Fahrt
    /// überhaupt) – dann muss der Start-Kilometerstand einmalig manuell eingegeben werden,
    /// genau wie beim normalen Fahrt-Formular (`TripFormView.suggestedOdometerStart`).
    private var suggestedOdometerStart1: Double? { store.lastOdometerEnd(before: date) }
    private var odometerStart1: Double? {
        if let suggested = suggestedOdometerStart1 { return suggested }
        return odometerStart1Override.isEmpty ? nil : parseCurrency(odometerStart1Override)
    }
    private var odometerEnd1: Double? { odometerEnd1String.isEmpty ? nil : parseCurrency(odometerEnd1String) }
    private var odometerEnd2: Double? { odometerEnd2String.isEmpty ? nil : parseCurrency(odometerEnd2String) }
    private var odometerEnd3: Double? { odometerEnd3String.isEmpty ? nil : parseCurrency(odometerEnd3String) }

    private var km1: Double {
        if fahrtenbuchModus, let s = odometerStart1, let e = odometerEnd1 { return max(0, e - s) }
        return parseCurrency(km1String)
    }
    private var km2: Double {
        if fahrtenbuchModus, let e1 = odometerEnd1, let e2 = odometerEnd2 { return max(0, e2 - e1) }
        return parseCurrency(km2String)
    }
    private var km3: Double {
        if fahrtenbuchModus, let e2 = odometerEnd2, let e3 = odometerEnd3 { return max(0, e3 - e2) }
        return parseCurrency(km3String)
    }

    private var leg1Valid: Bool {
        guard !from1.isEmpty, !to1.isEmpty, !purpose1.isEmpty else { return false }
        guard fahrtenbuchModus else { return parseCurrency(km1String) > 0 }
        guard let s = odometerStart1, let e = odometerEnd1 else { return false }
        return e >= s
    }
    private var leg2Valid: Bool {
        guard !to2.isEmpty else { return false }
        guard fahrtenbuchModus else { return parseCurrency(km2String) > 0 }
        guard let e1 = odometerEnd1, let e2 = odometerEnd2 else { return false }
        return e2 >= e1
    }
    private var leg3Valid: Bool {
        guard !to3.isEmpty, !purpose3.isEmpty else { return false }
        guard fahrtenbuchModus else { return parseCurrency(km3String) > 0 }
        guard let e2 = odometerEnd2, let e3 = odometerEnd3 else { return false }
        return e3 >= e2
    }
    private var currentStepValid: Bool {
        switch step {
        case .leg1: return leg1Valid
        case .leg2: return leg2Valid
        case .leg3: return leg3Valid
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(step.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.teal)
                }
                if step == .leg1 {
                    DatePicker("Datum", selection: $date, displayedComponents: .date)
                }

                switch step {
                case .leg1: leg1Section
                case .leg2: leg2Section
                case .leg3: leg3Section
                }
            }
            .navigationTitle("Private Unterbrechung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                if step != .leg1 {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Zurück") { back() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(step == .leg3 ? "Speichern" : "Weiter") { advance() }
                        .disabled(!currentStepValid)
                }
            }
        }
    }

    // MARK: - Etappe 1
    @ViewBuilder
    private var leg1Section: some View {
        Section {
            TextField("Von", text: $from1)
            TextField("Nach", text: $to1)
            TextField("Zweck (z. B. Kundentermin)", text: $purpose1)
            TextField("Kunde (optional)", text: $kunde1)
        } header: {
            Text("Geschäftliche Hinfahrt")
        } footer: {
            Text("Danach beginnt die private Unterbrechung ab dem Ort \"Nach\".")
        }

        if fahrtenbuchModus {
            Section("Kilometerstand") {
                if let suggested = suggestedOdometerStart1 {
                    HStack {
                        Text("Start")
                        Spacer()
                        Text(suggested.kmFormatted).foregroundStyle(.secondary)
                    }
                } else {
                    HStack {
                        Text("Start")
                        Spacer()
                        TextField("km-Stand", text: $odometerStart1Override)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                HStack {
                    Text("Ende")
                    Spacer()
                    TextField("km-Stand", text: $odometerEnd1String)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                if let s = odometerStart1, let e = odometerEnd1, e < s {
                    Text("Kilometerstand-Ende darf nicht kleiner als Start sein")
                        .font(.caption2).foregroundStyle(.red)
                }
            }
        } else {
            Section("Strecke") {
                HStack {
                    TextField("0", text: $km1String)
                        .keyboardType(.decimalPad)
                    Text("km").foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Etappe 2
    @ViewBuilder
    private var leg2Section: some View {
        Section {
            HStack {
                Text("Von")
                Spacer()
                Text(to1).foregroundStyle(.secondary)
            }
            TextField("Nach", text: $to2)
        } header: {
            Text("Private Unterbrechung")
        } footer: {
            Text("Danach geht die Geschäftsfahrt ab dem Ort \"Nach\" weiter.")
        }

        if fahrtenbuchModus {
            Section("Kilometerstand") {
                HStack {
                    Text("Start")
                    Spacer()
                    Text(odometerEnd1?.kmFormatted ?? "–").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Ende")
                    Spacer()
                    TextField("km-Stand", text: $odometerEnd2String)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                if let e1 = odometerEnd1, let e2 = odometerEnd2, e2 < e1 {
                    Text("Kilometerstand-Ende darf nicht kleiner als Start sein")
                        .font(.caption2).foregroundStyle(.red)
                }
            }
        } else {
            Section("Strecke") {
                HStack {
                    TextField("0", text: $km2String)
                        .keyboardType(.decimalPad)
                    Text("km").foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Etappe 3
    @ViewBuilder
    private var leg3Section: some View {
        Section {
            HStack {
                Text("Von")
                Spacer()
                Text(to2).foregroundStyle(.secondary)
            }
            TextField("Nach", text: $to3)
            TextField("Zweck (z. B. Kundentermin)", text: $purpose3)
            TextField("Kunde (optional)", text: $kunde3)
        } header: {
            Text("Geschäftliche Weiterfahrt")
        }

        if fahrtenbuchModus {
            Section("Kilometerstand") {
                HStack {
                    Text("Start")
                    Spacer()
                    Text(odometerEnd2?.kmFormatted ?? "–").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Ende")
                    Spacer()
                    TextField("km-Stand", text: $odometerEnd3String)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                if let e2 = odometerEnd2, let e3 = odometerEnd3, e3 < e2 {
                    Text("Kilometerstand-Ende darf nicht kleiner als Start sein")
                        .font(.caption2).foregroundStyle(.red)
                }
            }
        } else {
            Section("Strecke") {
                HStack {
                    TextField("0", text: $km3String)
                        .keyboardType(.decimalPad)
                    Text("km").foregroundStyle(.secondary)
                }
            }
        }
    }

    private func advance() {
        switch step {
        case .leg1: step = .leg2
        case .leg2: step = .leg3
        case .leg3: save()
        }
    }
    private func back() {
        switch step {
        case .leg1: break
        case .leg2: step = .leg1
        case .leg3: step = .leg2
        }
    }

    private func save() {
        let trip1 = Trip(from: from1, to: to1, date: date, km: km1,
                          note: "Fahrt mit privater Unterbrechung (Etappe 1/3)", art: .geschaeftlich,
                          purpose: purpose1, kunde: kunde1,
                          odometerStart: fahrtenbuchModus ? odometerStart1 : nil,
                          odometerEnd: fahrtenbuchModus ? odometerEnd1 : nil)
        let trip2 = Trip(from: to1, to: to2, date: date, km: km2,
                          note: "Fahrt mit privater Unterbrechung (Etappe 2/3)", art: .privat,
                          odometerStart: fahrtenbuchModus ? odometerEnd1 : nil,
                          odometerEnd: fahrtenbuchModus ? odometerEnd2 : nil)
        let trip3 = Trip(from: to2, to: to3, date: date, km: km3,
                          note: "Fahrt mit privater Unterbrechung (Etappe 3/3)", art: .geschaeftlich,
                          purpose: purpose3, kunde: kunde3,
                          odometerStart: fahrtenbuchModus ? odometerEnd2 : nil,
                          odometerEnd: fahrtenbuchModus ? odometerEnd3 : nil)
        store.addTrip(trip1)
        store.addTrip(trip2)
        store.addTrip(trip3)
        AppLogger.shared.log("Fahrt mit privater Unterbrechung gespeichert: \(from1) → \(to1) → \(to2) → \(to3)", level: .store)
        dismiss()
    }
}
