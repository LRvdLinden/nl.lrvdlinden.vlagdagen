import Foundation

/// Demo-modus voor App Store-screenshots, via launch-argumenten:
///   -demoDate 2027-07-21T09:41   -demoTab today|agenda|guide|faq|settings
///   -demoFlagDay <id>   -demoGuide hoist|halfmast|order   -skipSplash YES
enum DemoMode {
    private static let args = ProcessInfo.processInfo.arguments

    static func value(_ key: String) -> String? {
        guard let i = args.firstIndex(of: "-\(key)"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    static let isActive = value("demoDate") != nil

    private static let offset: TimeInterval = {
        guard let raw = value("demoDate") else { return 0 }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = FlagCalendar.timeZone
        f.dateFormat = raw.contains("T") ? "yyyy-MM-dd'T'HH:mm" : "yyyy-MM-dd"
        guard let target = f.date(from: raw) else { return 0 }
        return target.timeIntervalSinceNow
    }()

    static var now: Date { Date().addingTimeInterval(offset) }
    static func adjust(_ date: Date) -> Date { date.addingTimeInterval(offset) }
    static var skipSplash: Bool { value("skipSplash") == "YES" }
    static var flagDayID: String? { value("demoFlagDay") }
    static var guide: String? { value("demoGuide") }
    static var tab: String? { value("demoTab") }
}
