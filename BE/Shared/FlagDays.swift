import Foundation

// Bron: koninklijk besluit van 5 juli 1974 betreffende de bevlagging van de openbare gebouwen,
// laatst gewijzigd bij KB van 29 mei 2015; plus de feestdagen van de gemeenschappen en gewesten.
// In België schuift een vlagdag niet op als hij op een zondag valt.

/// Welke vlag op die dag op de openbare gebouwen gaat.
enum FlagKind: String, CaseIterable, Codable, Identifiable {
    case belgium, europe, flanders, wallonia, brussels, fwb, german
    var id: String { rawValue }
    var title: String { L("flag.\(rawValue)") }
    var shortTitle: String { L("flag.\(rawValue).short") }
}

/// Gemeenschap of gewest, om de regionale vlagdagen te filteren.
enum Region: String, CaseIterable, Codable, Identifiable {
    case all, flanders, wallonia, brussels, german, none
    var id: String { rawValue }
    var title: String { L("region.\(rawValue)") }

    /// Welke regionale vlagdagen bij deze keuze horen.
    var regionalKinds: Set<FlagDayKind> {
        switch self {
        case .all: return [.brusselsDay, .flemishCommunity, .walloonRegion, .frenchCommunity, .germanCommunity]
        case .flanders: return [.flemishCommunity]
        case .wallonia: return [.walloonRegion, .frenchCommunity]
        case .brussels: return [.brusselsDay, .flemishCommunity, .frenchCommunity]
        case .german: return [.germanCommunity, .walloonRegion]
        case .none: return []
        }
    }
}

enum FlagDayKind: String, CaseIterable, Codable, Identifiable {
    // Nationaal (KB 5 juli 1974)
    case queenMathilde
    case royalFamily
    case peacekeepers
    case kingPhilippe
    case labourDay
    case councilOfEurope
    case victoryDay
    case europeDay
    case kingAlbert
    case albertPaolaWedding
    case nationalDay
    case nationalDay2
    case nationalDay3
    case queenPaola
    case unitedNations
    case armistice
    case kingsFeast
    case philippeMathildeWedding
    // Gemeenschappen en gewesten
    case brusselsDay
    case flemishCommunity
    case walloonRegion
    case frenchCommunity
    case germanCommunity

    var id: String { rawValue }

    var title: String { L("day.\(rawValue).title") }
    var shortTitle: String { L("day.\(rawValue).short") }
    var about: String { L("day.\(rawValue).about") }

    var isRegional: Bool {
        switch self {
        case .brusselsDay, .flemishCommunity, .walloonRegion, .frenchCommunity, .germanCommunity: return true
        default: return false
        }
    }

    var isHalfMast: Bool { self == .royalFamily }

    /// Verplichte vlaggen op de openbare gebouwen.
    var flags: [FlagKind] {
        switch self {
        case .victoryDay, .armistice: return [.belgium]
        case .europeDay: return [.europe]
        case .brusselsDay: return [.brussels]
        case .flemishCommunity: return [.flanders]
        case .walloonRegion: return [.wallonia]
        case .frenchCommunity: return [.fwb]
        case .germanCommunity: return [.german]
        default: return [.belgium, .europe]
        }
    }

    /// Hoort de Belgische vlag uit? (Op 9 mei alleen de Europese vlag verplicht.)
    var belgianFlag: Bool { flags.contains(.belgium) }

    var instruction: String {
        if isHalfMast { return L("instruction.halfmast") }
        if isRegional { return L("instruction.regional", flags.first?.title ?? "") }
        if !belgianFlag { return L("instruction.europeOnly") }
        if flags.contains(.europe) { return L("instruction.belgiumEurope") }
        return L("instruction.belgium")
    }

    var symbol: String {
        switch self {
        case .queenMathilde, .kingPhilippe, .kingAlbert, .queenPaola: return "gift.fill"
        case .royalFamily: return "flame.fill"
        case .peacekeepers, .armistice, .victoryDay: return "medal.fill"
        case .labourDay: return "hammer.fill"
        case .councilOfEurope, .europeDay: return "star.circle.fill"
        case .albertPaolaWedding, .philippeMathildeWedding: return "heart.fill"
        case .nationalDay, .nationalDay2, .nationalDay3: return "sparkles"
        case .unitedNations: return "globe.europe.africa.fill"
        case .kingsFeast: return "crown.fill"
        case .brusselsDay, .flemishCommunity, .walloonRegion, .frenchCommunity, .germanCommunity: return "map.fill"
        }
    }
}

struct FlagDay: Identifiable, Hashable {
    let kind: FlagDayKind
    /// 00:00 Europe/Brussels
    let date: Date
    var id: String { "\(kind.rawValue)-\(FlagCalendar.key(date))" }
    var title: String { kind.title }
}

enum FlagCalendar {
    static let timeZone = TimeZone(identifier: "Europe/Brussels")!

    static let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        cal.firstWeekday = 2
        return cal
    }()

    static func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d))!
    }

    static func addDays(_ n: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: n, to: date)!
    }

    static func startOfDay(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    static func key(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    /// Alle vlagdagen in een jaar, gefilterd op gemeenschap/gewest.
    static func flagDays(in year: Int, region: Region = .all) -> [FlagDay] {
        func d(_ k: FlagDayKind, _ m: Int, _ day: Int) -> FlagDay { FlagDay(kind: k, date: date(year, m, day)) }

        // Waals Gewest: derde zondag van september
        var sunday = date(year, 9, 1)
        while calendar.component(.weekday, from: sunday) != 1 { sunday = addDays(1, to: sunday) }
        let walloon = addDays(14, to: sunday)

        let all: [FlagDay] = [
            d(.queenMathilde, 1, 20),
            d(.royalFamily, 2, 17),
            d(.peacekeepers, 4, 7),
            d(.kingPhilippe, 4, 15),
            d(.labourDay, 5, 1),
            d(.councilOfEurope, 5, 5),
            d(.victoryDay, 5, 8),
            d(.brusselsDay, 5, 8),
            d(.europeDay, 5, 9),
            d(.kingAlbert, 6, 6),
            d(.albertPaolaWedding, 7, 2),
            d(.flemishCommunity, 7, 11),
            d(.nationalDay, 7, 21),
            d(.nationalDay2, 7, 22),
            d(.nationalDay3, 7, 23),
            d(.queenPaola, 9, 11),
            FlagDay(kind: .walloonRegion, date: walloon),
            d(.frenchCommunity, 9, 27),
            d(.unitedNations, 10, 24),
            d(.armistice, 11, 11),
            d(.kingsFeast, 11, 15),
            d(.germanCommunity, 11, 15),
            d(.philippeMathildeWedding, 12, 4),
        ]
        let allowed = region.regionalKinds
        return all
            .filter { !$0.kind.isRegional || allowed.contains($0.kind) }
            .sorted { $0.date == $1.date ? (!$0.kind.isRegional && $1.kind.isRegional) : $0.date < $1.date }
    }

    /// Vlagdagen op deze dag (er kunnen er twee zijn, bv. 8 mei en 15 november).
    static func flagDays(on day: Date, region: Region = .all) -> [FlagDay] {
        let start = startOfDay(day)
        return flagDays(in: calendar.component(.year, from: start), region: region).filter { $0.date == start }
    }

    /// Vlagdagen vanaf vandaag (inclusief).
    static func upcoming(from now: Date, region: Region = .all, limit: Int = 30) -> [FlagDay] {
        let today = startOfDay(now)
        let year = calendar.component(.year, from: today)
        var result: [FlagDay] = []
        var y = year
        while result.count < limit && y <= year + 5 {
            result += flagDays(in: y, region: region).filter { $0.date >= today }
            y += 1
        }
        return Array(result.prefix(limit))
    }

    /// Eerstvolgende vlagdag(en) ná vandaag, gegroepeerd per datum.
    static func next(after now: Date, region: Region = .all) -> [FlagDay] {
        let list = upcoming(from: addDays(1, to: startOfDay(now)), region: region, limit: 4)
        guard let first = list.first else { return [] }
        return list.filter { $0.date == first.date }
    }

    static func daysUntil(_ date: Date, from now: Date) -> Int {
        calendar.dateComponents([.day], from: startOfDay(now), to: date).day ?? 0
    }
}

enum FlagFormat {
    private static func make(_ template: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Lang.locale
        f.timeZone = FlagCalendar.timeZone
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }
    static var full: DateFormatter { make("EEEEdMMMMyyyy") }
    static var dayMonth: DateFormatter { make("dMMMM") }
    static var weekday: DateFormatter { make("EEEE") }
    static var month: DateFormatter { make("MMM") }

    static func relative(_ days: Int) -> String {
        switch days {
        case 0: return L("relative.today")
        case 1: return L("relative.tomorrow")
        default: return L("relative.inDays", days)
        }
    }
}
