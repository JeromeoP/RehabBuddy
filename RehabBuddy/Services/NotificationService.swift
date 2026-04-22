import Foundation
import UserNotifications

struct NotificationService {
    static func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleReminders(times: [DateComponents], remainingSets: Int) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard remainingSets > 0 else { return }

        for (index, time) in times.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = String(localized: "reminder.notification.title")
            content.body = String(localized: "reminder.notification.body \(remainingSets)")
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let request = UNNotificationRequest(
                identifier: "rehab-reminder-\(index)",
                content: content,
                trigger: trigger
            )

            try? await center.add(request)
        }
    }
}
