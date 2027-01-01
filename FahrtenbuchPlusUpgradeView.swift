import SwiftUI
import StoreKit

struct FahrtenbuchPlusUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var proMgr: ProManager

    private enum Tier {
        case monthly, yearly

        var productID: String {
            switch self {
            case .monthly: return ProManager.monthlyProductID
            case .yearly: return ProManager.yearlyProductID
            }
        }
        var priceText: String {
            switch self {
            case .monthly: return "1,99 €"
            case .yearly: return "19,99 €"
            }
        }
        var periodText: String {
            switch self {
            case .monthly: return "pro Monat"
            case .yearly: return "pro Jahr"
            }
        }
    }

    @State private var selectedTier: Tier = .yearly

    let features: [(String, String, Color, String)] = [
        ("number",            "Kilometerstand",         .orange, "Start/Ende statt nur Strecke – wie im Papier-Fahrtenbuch"),
        ("list.bullet.clipboard", "Änderungsprotokoll",  .indigo, "Jede nachträgliche Änderung oder Löschung unveränderlich protokolliert"),
        ("checkmark.seal.fill", "Prüfbare Hashkette",    .cyan,   "Mit externen Zeitstempeln, exportierbar für Betriebsprüfung"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    VStack(spacing: 16) {
                        Image(systemName: "lock.doc.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.white, .orange)
                            .padding(.top, 8)

                        Text("Fahrtenbuch Plus")
                            .font(.title.bold())

                        Text("Für die Fahrtenbuchmethode bei Privatnutzung eines Betriebsfahrzeugs: schließt die technischen Lücken Kilometerstand, Abwesenheitsspanne und Änderungsprotokoll.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    VStack(spacing: 0) {
                        ForEach(features, id: \.1) { icon, title, color, desc in
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 9)
                                        .fill(color.opacity(0.15))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: icon)
                                        .foregroundColor(color)
                                        .font(.system(size: 17))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(title).font(.system(size: 15, weight: .semibold))
                                    Text(desc).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.iosGreen)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            if features.last?.1 != title {
                                Divider().padding(.leading, 74)
                            }
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                    .padding(.horizontal)

                    // ── Laufzeit-Auswahl ──────────────────────────────────────
                    VStack(spacing: 10) {
                        Picker("Laufzeit", selection: $selectedTier) {
                            Text("Monatlich").tag(Tier.monthly)
                            Text("Jährlich").tag(Tier.yearly)
                        }
                        .pickerStyle(.segmented)

                        if selectedTier == .yearly {
                            Text("19,99 €/Jahr statt 23,88 € bei monatlicher Zahlung – rund 16 % günstiger.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(selectedTier.priceText)
                                .font(.system(size: 36, weight: .bold, design: .monospaced))
                            Text(selectedTier.periodText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                    .padding(.horizontal)

                    if let err = proMgr.errorMessage {
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Button {
                        Task { await proMgr.purchase(productID: selectedTier.productID) }
                    } label: {
                        Group {
                            if proMgr.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Jetzt abonnieren – \(selectedTier.priceText) \(selectedTier.periodText)")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(proMgr.isLoading)
                    .padding(.horizontal)

                    Button {
                        Task { await proMgr.restore() }
                    } label: {
                        Text("Kauf wiederherstellen")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .disabled(proMgr.isLoading)

                    Text("Abo über Apple In-App-Käufe, jederzeit kündbar über die Apple-ID-Einstellungen.\nVerlängert sich automatisch, bis es gekündigt wird.")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    // Von Apple bei Abos direkt auf der Kaufseite verlangt (Richtlinie 3.1.2).
                    HStack(spacing: 16) {
                        Link("Nutzungsbedingungen", destination: URL(string: "https://wagner-fahrtkosten.de/nutzungsbedingungen#fahrtkosten")!)
                        Link("Datenschutz", destination: URL(string: "https://wagner-fahrtkosten.de/datenschutz")!)
                    }
                    .font(.caption)
                    .padding(.bottom, 8)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Fahrtenbuch Plus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
            }
            .onChange(of: proMgr.hasFahrtenbuchSubscription) { _, hasSubscription in
                if hasSubscription { dismiss() }
            }
        }
    }
}
