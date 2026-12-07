import CoreGraphics
import EventKit
import Foundation

/// Zet de vlagdagen in een eigen agenda "Vlagdagen België" op het toestel (EventKit).
/// Bij opnieuw uitvoeren worden de afspraken in die agenda ververst, zonder dubbele items.
@MainActor
enum CalendarExporter {
    enum Outcome: Equatable {
        case added(Int)
        case denied
        case failed(String)
    }

    private static let calendarIDKey = "calendar.identifier"
    private static let store = EKEventStore()

    static var isInstalled: Bool {
        guard let id = UserDefaults.standard.string(forKey: calendarIDKey) else { return false }
        return store.calendar(withIdentifier: id) != nil
    }

    static func export(region: Region, years: Int = 3, now: Date = Date()) async -> Outcome {
        do {
            guard try await store.requestFullAccessToEvents() else { return .denied }
        } catch {
            return .failed(error.localizedDescription)
        }
        do {
            let calendar = try ownCalendar()
            // Oude afspraken in onze agenda weghalen
            let start = FlagCalendar.addDays(-400, to: now)
            let end = FlagCalendar.addDays(366 * (years + 1), to: now)
            let old = store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: [calendar]))
            for event in old { try store.remove(event, span: .thisEvent, commit: false) }

            let year = FlagCalendar.calendar.component(.year, from: now)
            var count = 0
            for y in year..<(year + years) {
                for day in FlagCalendar.flagDays(in: y, region: region) {
                    let event = EKEvent(eventStore: store)
                    event.calendar = calendar
                    event.title = "🇧🇪 " + day.title
                    event.isAllDay = true
                    event.startDate = day.date
                    event.endDate = FlagCalendar.addDays(1, to: day.date)
                    event.notes = day.kind.instruction + "\n\n" + day.kind.about
                    event.availability = .free
                    try store.save(event, span: .thisEvent, commit: false)
                    count += 1
                }
            }
            try store.commit()
            return .added(count)
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    static func remove() throws {
        guard let id = UserDefaults.standard.string(forKey: calendarIDKey),
              let calendar = store.calendar(withIdentifier: id) else { return }
        try store.removeCalendar(calendar, commit: true)
        UserDefaults.standard.removeObject(forKey: calendarIDKey)
    }

    private static func ownCalendar() throws -> EKCalendar {
        if let id = UserDefaults.standard.string(forKey: calendarIDKey),
           let existing = store.calendar(withIdentifier: id) {
            existing.title = L("calendar.name")
            try? store.saveCalendar(existing, commit: false)
            return existing
        }
        let calendar = EKCalendar(for: .event, eventStore: store)
        calendar.title = L("calendar.name")
        calendar.cgColor = CGColor(red: 0xEF / 255, green: 0x33 / 255, blue: 0x40 / 255, alpha: 1)
        // Liefst dezelfde bron als de standaardagenda (iCloud), anders lokaal
        let sources = store.sources
        calendar.source = store.defaultCalendarForNewEvents?.source
            ?? sources.first { $0.sourceType == .calDAV && $0.title.lowercased().contains("icloud") }
            ?? sources.first { $0.sourceType == .local }
            ?? sources.first
        try store.saveCalendar(calendar, commit: true)
        UserDefaults.standard.set(calendar.calendarIdentifier, forKey: calendarIDKey)
        return calendar
    }
}
