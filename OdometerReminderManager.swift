import Foundation
import UserNotifications

extension Notification.Name {
    static let openOdometerCapture = Notification.Name("fahrtkosten.openOdometerCapture")
}

/// Monatliche lokale Erinnerung, ein neues Tachofoto aufzunehmen (Fahrtenbuchmodus,
/// Zusatznachweis für Betriebsprüfungen). Rein lokal über UNUserNotificationCenter, kein
/// eigener Server beteiligt.
final class OdometerReminderManager: NSObject {
    static let shared = OdometerReminderManager()
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    private static let notificationIdentifier = "odometerPhotoReminder"
    private static let intervalDays = 30
    private static let enabledKey = "odometerReminderEnabled"

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Self.enabledKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.enabledKey)
            if !newValue { cancel() }
        }
    }

    /// Plant die nächste Erinnerung `intervalDays` nach dem übergebenen Datum (letztes
    /// gespeichertes Tachofoto, oder heute, falls noch keins existiert). Fragt bei Bedarf
    /// die Notification-Berechtigung an.
    func schedule(from lastPhotoDate: Date?) {
        guard isEnabled else { return }
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                self.scheduleNotification(from: lastPhotoDate)
            case .notDetermined:
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    guard granted else { return }
                    self.scheduleNotification(from: lastPhotoDate)
                }
            default:
                break   // explizit verweigert – nicht erneut nachfragen
            }
        }
    }

    private func scheduleNotification(from lastPhotoDate: Date?) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.notificationIdentifier])
        let base = lastPhotoDate ?? Date()
        guard let fireDate = Calendar.current.date(byAdding: .day, value: Self.intervalDays, to: base) else { return }

        let content = UNMutableNotificationContent()
        content.title = "Tachostand-Foto"
        content.body = "Zeit für ein neues Tachofoto als Nachweis für den Fahrtenbuchmodus."
        content.sound = .default

        let interval = max(60, fireDate.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: Self.notificationIdentifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.notificationIdentifier])
    }
}

extension OdometerReminderManager: UNUserNotificationCenterDelegate {
    /// Zeigt die Erinnerung auch an, während die App im Vordergrund ist.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                 withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    /// Tipp auf die Benachrichtigung öffnet direkt die Tachofoto-Aufnahme (siehe
    /// FahrtkostenApp.swift / ContentView.swift, die auf .openOdometerCapture lauschen).
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                 withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.identifier == Self.notificationIdentifier {
            NotificationCenter.default.post(name: .openOdometerCapture, object: nil)
        }
        completionHandler()
    }
}
