import SwiftUI
import MessageUI
import UIKit

// MARK: - Mail Presenter (klassische UIKit-Präsentation statt .sheet + UIViewControllerRepresentable)
// MFMailComposeViewController über SwiftUIs .sheet/UIViewControllerRepresentable einzubetten, hat sich
// als unzuverlässig erwiesen: der per addAttachmentData gesetzte Anhang kam im Entwurf nie an, obwohl die
// Daten beim Vorbereiten nachweislich vorhanden waren (per Protokoll-Log geprüft). Direktes, klassisches
// Präsentieren über den Root-View-Controller umgeht diese SwiftUI/UIKit-Interop-Eigenheit.
final class MailPresenter: NSObject, MFMailComposeViewControllerDelegate {
    static let shared = MailPresenter()
    private var onFinish: ((MFMailComposeResult) -> Void)?

    func present(recipients: [String], subject: String, body: String,
                 attachmentData: Data?, attachmentMime: String?, attachmentName: String?,
                 onFinish: @escaping (MFMailComposeResult) -> Void) {
        guard MFMailComposeViewController.canSendMail() else { return }
        let vc = MFMailComposeViewController()
        vc.setToRecipients(recipients)
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        AppLogger.shared.log("Mail-Controller erstellt, Anhang: \(attachmentData?.count.description ?? "nil") Bytes, mime=\(attachmentMime ?? "nil"), name=\(attachmentName ?? "nil")", level: .info)
        if let data = attachmentData, let mime = attachmentMime, let name = attachmentName {
            vc.addAttachmentData(data, mimeType: mime, fileName: name)
        }
        vc.mailComposeDelegate = self
        self.onFinish = onFinish
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController else { return }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        top.present(vc, animated: true)
    }

    func mailComposeController(_ controller: MFMailComposeViewController,
                               didFinishWith result: MFMailComposeResult,
                               error: Error?) {
        controller.dismiss(animated: true)
        onFinish?(result)
        onFinish = nil
    }
}

// MARK: - Feedback & Support View

struct FeedbackView: View {

    enum MailMode { case feedback, withLog, support }

    @State private var feedbackText   = ""
    @State private var mailMode: MailMode = .feedback
    @State private var showNoMail     = false
    @State private var showLogSection = false
    @State private var logRefresh     = UUID()   // erzwingt Aktualisierung des Logs
    // Beim Tippen auf einen Senden-Button fest eingefroren, statt im .sheet-Inhalts-
    // Closure lazy über eine computed Property gelesen zu werden – damit das Mail-Sheet
    // garantiert den Anhangsstand vom Zeitpunkt des Tastendrucks bekommt.
    @State private var pendingAttachment: (data: Data, mime: String, name: String)? = nil
    @Environment(\.dismiss) private var dismiss

    private let supportEmail = "info@wagner-fahrtkosten.de"

    // MARK: Hilfseigenschaften

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }

    private var deviceInfo: String {
        "iOS \(UIDevice.current.systemVersion) · \(UIDevice.current.model) · App \(appVersion)"
    }

    private var mailSubject: String {
        switch mailMode {
        case .feedback: return "Fahrtkosten App – Feedback"
        case .withLog:  return "Fahrtkosten App – Feedback mit Protokoll"
        case .support:  return "Fahrtkosten App – Support-Anfrage"
        }
    }

    private var mailBody: String {
        let text = feedbackText.isEmpty ? "(kein Text eingegeben)" : feedbackText
        switch mailMode {
        case .feedback:
            return text
        case .withLog:
            return "\(text)\n\n---\nGeräteinformation:\n\(deviceInfo)"
        case .support:
            return "Support-Anfrage\n\nGeräteinformation:\n\(deviceInfo)\n\n---\nZusatzinformationen:\n\(text)"
        }
    }

    // MARK: Body

    var body: some View {
        NavigationStack {
            Form {

                // ── Hinweistext ──────────────────────────────────────────
                Section {
                    Text("""
Ihr Feedback können Sie im folgenden Dialog mit einer Protokolldatei über Ihre E-Mail-Adresse an Thomas Wagner senden. \
Diese Daten werden streng vertraulich behandelt und nicht an Dritte weitergegeben.
""")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
                }

                // ── Freitextfeld ─────────────────────────────────────────
                Section(header: Text("Ihr Feedback / Ihre Anfrage")) {
                    ZStack(alignment: .topLeading) {
                        if feedbackText.isEmpty {
                            Text("Beschreiben Sie hier Ihr Anliegen, Fehler oder Verbesserungsvorschläge …")
                                .foregroundColor(Color(uiColor: .placeholderText))
                                .padding(.top, 8)
                                .padding(.horizontal, 4)
                                .allowsHitTesting(false)
                        }
                        TextEditor(text: $feedbackText)
                            .frame(minHeight: 130)
                    }
                }

                // ── Senden-Buttons ───────────────────────────────────────
                Section(header: Text("Senden")) {
                    Button {
                        prepareMail(mode: .feedback)
                    } label: {
                        Label("Feedback senden", systemImage: "paperplane.fill")
                    }

                    Button {
                        prepareMail(mode: .withLog)
                    } label: {
                        Label("Feedback + Protokoll senden", systemImage: "doc.badge.ellipsis")
                    }

                    Button {
                        prepareMail(mode: .support)
                    } label: {
                        Label("Support-Daten senden", systemImage: "wrench.and.screwdriver.fill")
                    }
                }

                // ── Protokoll-Viewer ─────────────────────────────────────
                Section {
                    Button {
                        withOptionalAnimation { showLogSection.toggle() }
                    } label: {
                        HStack {
                            Label("Protokoll anzeigen", systemImage: "doc.text.magnifyingglass")
                                .foregroundColor(.primary)
                            Spacer()
                            if AppLogger.shared.logFileExists {
                                Text(AppLogger.shared.logFileSizeText)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Image(systemName: showLogSection ? "chevron.up" : "chevron.down")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .accessibilityHidden(true)
                        }
                    }
                    .accessibilityLabel("Protokoll anzeigen")
                    .accessibilityHint(showLogSection ? "Tippen zum Einklappen" : "Tippen zum Aufklappen")

                    if showLogSection {
                        let logContent = AppLogger.shared.logFileContents
                        if logContent.isEmpty {
                            Text("Keine Protokolleinträge vorhanden.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                                .padding(.vertical, 4)
                        } else {
                            ScrollView(.vertical) {
                                Text(logContent)
                                    .font(.system(size: 11, design: .monospaced))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(6)
                            }
                            .frame(maxHeight: 280)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .cornerRadius(8)
                        }

                        if AppLogger.shared.logFileExists {
                            Button(role: .destructive) {
                                AppLogger.shared.clearLog()
                                logRefresh = UUID()
                            } label: {
                                Label("Protokoll löschen", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    Text("Protokoll")
                }
            }
            .navigationTitle("Feedback & Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Schließen") { dismiss() }
                }
            }
            // Kein E-Mail-Client konfiguriert
            .alert("E-Mail nicht verfügbar", isPresented: $showNoMail) {
                Button("OK") {}
            } message: {
                Text("Auf diesem iPhone ist keine E-Mail-App konfiguriert. Bitte richte die Mail-App ein und versuche es erneut.")
            }
        }
    }

    // MARK: Hilfsmethoden

    private func prepareMail(mode: MailMode) {
        mailMode = mode
        if mode == .feedback {
            pendingAttachment = nil
        } else {
            let content = AppLogger.shared.logFileContents
            if let data = content.data(using: .utf8) {
                pendingAttachment = (data, "text/plain", "fahrtkosten_log.txt")
            } else {
                pendingAttachment = nil
            }
        }
        // Diagnose: im Protokoll selbst sichtbar, ob und wie groß der Anhang beim
        // Vorbereiten der Mail tatsächlich war.
        AppLogger.shared.log("Feedback-Mail vorbereitet (\(mode)), Anhang: \(pendingAttachment?.data.count.description ?? "kein Anhang") Bytes", level: .info)
        openMail()
    }

    private func openMail() {
        guard MFMailComposeViewController.canSendMail() else {
            showNoMail = true
            return
        }
        MailPresenter.shared.present(
            recipients:     [supportEmail],
            subject:        mailSubject,
            body:           mailBody,
            attachmentData: pendingAttachment?.data,
            attachmentMime: pendingAttachment?.mime,
            attachmentName: pendingAttachment?.name
        ) { _ in }
    }
}
