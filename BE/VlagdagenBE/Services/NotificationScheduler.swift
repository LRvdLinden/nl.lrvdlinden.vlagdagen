import Foundation
import UserNotifications

/// Plant lokale meldingen in voor de komende vlagdagen (geen server nodig).
/// Eén melding per datum, ook als er twee vlagdagen op dezelfde dag vallen.
enum NotificationScheduler {
    static let prefix = "vlagdag-be."
    private static let maxPending = 60

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    @discardableResult
    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func reschedule(_ prefs: NotificationPreferences, now: Date = Date()) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(prefix) })

        guard prefs.enabled else { return }
        let status = await authorizationStatus()
        guard status == .authorized || status == .provisional || status == .ephemeral else { return }

        for request in makeRequests(prefs, now: now).prefix(maxPending) {
            try? await center.add(request)
        }
    }

    /// Bouwt de meldingen op (los te testen).
    static func makeRequests(_ prefs: NotificationPreferences, now: Date = Date()) -> [UNNotificationRequest] {
        let days = FlagCalendar.upcoming(from: now, region: prefs.region, limit: 40)
            .filter { prefs.enabledKinds.contains($0.kind) }
        let grouped = Dictionary(grouping: days, by: \.date).sorted { $0.key < $1.key }

        var items: [(Date, UNNotificationRequest)] = []
        for (date, group) in grouped.prefix(26) {
            let key = FlagCalendar.key(date)
            if let fire = time(on: date, hour: prefs.hour, minute: prefs.minute), fire > now {
                items.append((fire, request(id: "\(prefix)\(key).morning", fire: fire, content: morningContent(group))))
            }
            if prefs.eveningBefore,
               let fire = time(on: FlagCalendar.addDays(-1, to: date), hour: 20, minute: 0), fire > now {
                items.append((fire, request(id: "\(prefix)\(key).evening", fire: fire, content: eveningContent(group))))
            }
        }
        return items.sorted { $0.0 < $1.0 }.map(\.1)
    }

    static func morningContent(_ group: [FlagDay]) -> UNMutableNotificationContent {
        let c = UNMutableNotificationContent()
        let main = group[0]
        let names = group.map(\.title).joined(separator: " · ")
        if main.kind.isHalfMast {
            c.title = L("notify.morning.halfmast.title")
            c.body = L("notify.morning.halfmast.body", names)
        } else {
            c.title = L("notify.morning.title")
            c.body = names + "\n" + main.kind.instruction
        }
        c.sound = .default
        c.threadIdentifier = "vlagdagen-be"
        c.userInfo = ["flagDayID": main.id]
        return c
    }

    static func eveningContent(_ group: [FlagDay]) -> UNMutableNotificationContent {
        let c = UNMutableNotificationContent()
        c.title = L("notify.evening.title", group.map(\.title).joined(separator: " · "))
        c.body = group[0].kind.isHalfMast ? L("notify.evening.halfmast.body") : L("notify.evening.body")
        c.sound = .default
        c.threadIdentifier = "vlagdagen-be"
        c.userInfo = ["flagDayID": group[0].id]
        return c
    }

    private static func time(on day: Date, hour: Int, minute: Int) -> Date? {
        FlagCalendar.calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
    }

    private static func request(id: String, fire: Date, content: UNNotificationContent) -> UNNotificationRequest {
        var comps = FlagCalendar.calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        comps.timeZone = FlagCalendar.timeZone
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false))
    }
}
