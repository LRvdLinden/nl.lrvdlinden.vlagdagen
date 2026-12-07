import SwiftUI
import WidgetKit

struct FlagEntry: TimelineEntry {
    let date: Date
    let today: [FlagDay]
    let next: [FlagDay]
}

/// De widget leest de gekozen gemeenschap uit de gedeelde App Group.
private var sharedRegion: Region {
    let raw = UserDefaults(suiteName: "group.app.lrvdlinden.vlagdagen.be")?.string(forKey: "ui.region") ?? ""
    return Region(rawValue: raw) ?? .all
}

struct FlagProvider: TimelineProvider {
    func placeholder(in context: Context) -> FlagEntry { entry(for: .now) }
    func getSnapshot(in context: Context, completion: @escaping (FlagEntry) -> Void) { completion(entry(for: .now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<FlagEntry>) -> Void) {
        let today = FlagCalendar.startOfDay(.now)
        var entries = [entry(for: .now)]
        for offset in 1...7 { entries.append(entry(for: FlagCalendar.addDays(offset, to: today))) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
    private func entry(for date: Date) -> FlagEntry {
        let region = sharedRegion
        return FlagEntry(date: date,
                         today: FlagCalendar.flagDays(on: date, region: region),
                         next: FlagCalendar.next(after: date, region: region))
    }
}

struct VlagdagenBEWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FlagEntry

    private var national: FlagDay? { entry.today.first { !$0.kind.isRegional } }
    private var isYes: Bool { national != nil }
    private var answer: String { isYes ? L("today.yes") : (entry.today.isEmpty ? L("today.no") : L("today.regional")) }

    var body: some View {
        switch family {
        case .accessoryInline:
            if let day = entry.today.first {
                Label(day.kind.shortTitle, systemImage: "flag.fill")
            } else if let next = entry.next.first {
                Label(next.kind.shortTitle + " · " + FlagFormat.dayMonth.string(from: next.date), systemImage: "flag")
            }
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: isYes ? "flag.fill" : "flag")
                    if !isYes, let next = entry.next.first {
                        Text(verbatim: "\(FlagCalendar.daysUntil(next.date, from: entry.date))d").font(.headline)
                    }
                }
            }
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(answer).font(.headline)
                if let day = entry.today.first {
                    Text(day.title).lineLimit(1)
                } else if let next = entry.next.first {
                    Text(next.kind.shortTitle).lineLimit(1)
                    Text(FlagFormat.relative(FlagCalendar.daysUntil(next.date, from: entry.date))).font(.caption2)
                }
            }
        case .systemMedium:
            HStack(spacing: 16) {
                answerBlock
                Divider().overlay(.white.opacity(0.2))
                if let next = entry.next.first { nextBlock(next) }
            }
        default:
            VStack(alignment: .leading, spacing: 6) {
                answerBlock
                Spacer(minLength: 0)
                if entry.today.isEmpty, let next = entry.next.first {
                    Text(next.kind.shortTitle).font(.caption.weight(.semibold)).foregroundStyle(.white).lineLimit(2)
                    Text(FlagFormat.relative(FlagCalendar.daysUntil(next.date, from: entry.date)))
                        .font(.caption2).foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var answerBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(L("widget.question")).font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.gold)
                Spacer(minLength: 0)
                FlagGlyph(halfMast: national?.kind.isHalfMast ?? false, size: 24)
            }
            Text(answer)
                .font(Theme.display(entry.today.isEmpty || isYes ? 38 : 22, weight: .bold))
                .foregroundStyle(Theme.gold)
                .minimumScaleFactor(0.5)
            if let day = entry.today.first {
                Text(day.title).font(.caption.weight(.semibold)).foregroundStyle(.white).lineLimit(2)
            }
        }
    }

    private func nextBlock(_ next: FlagDay) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L("next.header")).font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.6))
            Text(next.title).font(Theme.display(15)).foregroundStyle(.white).lineLimit(2)
            Text(FlagFormat.full.string(from: next.date).capitalizedFirst)
                .font(.caption2).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
            Spacer(minLength: 0)
            Text(FlagFormat.relative(FlagCalendar.daysUntil(next.date, from: entry.date)))
                .font(.caption.weight(.bold)).foregroundStyle(Theme.gold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct VlagdagenBEWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "VlagdagenBEWidget", provider: FlagProvider()) { entry in
            VlagdagenBEWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
                .widgetURL(URL(string: "vlagdagenbe://today"))
        }
        .configurationDisplayName(L("app.name"))
        .description(L("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct VlagdagenBEWidgetBundle: WidgetBundle {
    var body: some Widget { VlagdagenBEWidget() }
}
