import Foundation
import SwiftUI

/// Gebruikersinstellingen (UserDefaults, keys met prefix per onderwerp).
@MainActor
final class AppSettings: ObservableObject {
    private let defaults = UserDefaults.standard

    @Published var notificationsEnabled: Bool { didSet { defaults.set(notificationsEnabled, forKey: "notify.enabled") } }
    @Published var notifyHour: Int { didSet { defaults.set(notifyHour, forKey: "notify.hour") } }
    @Published var notifyMinute: Int { didSet { defaults.set(notifyMinute, forKey: "notify.minute") } }
    @Published var eveningBefore: Bool { didSet { defaults.set(eveningBefore, forKey: "notify.eveningBefore") } }
    @Published var region: Region {
        didSet {
            defaults.set(region.rawValue, forKey: "ui.region")
            // Gedeeld met de widget
            UserDefaults(suiteName: AppSettings.appGroup)?.set(region.rawValue, forKey: "ui.region")
        }
    }
    static let appGroup = "group.app.lrvdlinden.vlagdagen.be"
    @Published var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: "onboarding.done") } }
    @Published private(set) var mutedKinds: Set<String> { didSet { defaults.set(Array(mutedKinds), forKey: "notify.muted") } }

    init() {
        defaults.register(defaults: [
            "notify.enabled": true,
            "notify.hour": 8,
            "notify.minute": 0,
            "notify.eveningBefore": false,
            "ui.region": Region.all.rawValue,
            "onboarding.done": false,
        ])
        notificationsEnabled = defaults.bool(forKey: "notify.enabled")
        notifyHour = defaults.integer(forKey: "notify.hour")
        notifyMinute = defaults.integer(forKey: "notify.minute")
        eveningBefore = defaults.bool(forKey: "notify.eveningBefore")
        let storedRegion = Region(rawValue: defaults.string(forKey: "ui.region") ?? "") ?? .all
        region = storedRegion
        UserDefaults(suiteName: AppSettings.appGroup)?.set(storedRegion.rawValue, forKey: "ui.region")
        onboardingDone = defaults.bool(forKey: "onboarding.done")
        mutedKinds = Set(defaults.stringArray(forKey: "notify.muted") ?? [])
    }

    var notifyTime: Date {
        get { Calendar.current.date(bySettingHour: notifyHour, minute: notifyMinute, second: 0, of: Date()) ?? Date() }
        set {
            let c = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            notifyHour = c.hour ?? 8
            notifyMinute = c.minute ?? 0
        }
    }

    var notifyTimeLabel: String { String(format: "%02d:%02d", notifyHour, notifyMinute) }

    func isEnabled(_ kind: FlagDayKind) -> Bool { !mutedKinds.contains(kind.rawValue) }

    func setEnabled(_ kind: FlagDayKind, _ on: Bool) {
        if on { mutedKinds.remove(kind.rawValue) } else { mutedKinds.insert(kind.rawValue) }
    }

    var snapshot: NotificationPreferences {
        NotificationPreferences(enabled: notificationsEnabled, hour: notifyHour, minute: notifyMinute,
                                eveningBefore: eveningBefore, region: region,
                                enabledKinds: Set(FlagDayKind.allCases.filter { isEnabled($0) }))
    }
}

struct NotificationPreferences: Equatable, Sendable {
    var enabled: Bool
    var hour: Int
    var minute: Int
    var eveningBefore: Bool
    var region: Region
    var enabledKinds: Set<FlagDayKind>
}
