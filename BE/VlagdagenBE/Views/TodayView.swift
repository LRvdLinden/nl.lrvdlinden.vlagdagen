import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var settings: AppSettings
    @State private var advice: WeatherAdvice?
    @State private var adviceFailed = false

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { context in
                let now = DemoMode.adjust(context.date)
                let today = FlagCalendar.flagDays(on: now, region: settings.region)
                ScrollView {
                    VStack(spacing: 20) {
                        answer(today: today, now: now)
                        let next = FlagCalendar.next(after: now, region: settings.region)
                        if !next.isEmpty { NextFlagDayCard(days: next) }
                        adviceCard
                        upcoming(now: now)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }
                .background(Theme.background.ignoresSafeArea())
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        FlagGlyph(size: 22)
                        Text(L("app.name")).font(Theme.display(18))
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .task { await loadAdvice() }
            .refreshable { await loadAdvice() }
        }
    }

    // MARK: Mag de vlag vandaag uit?

    @ViewBuilder
    private func answer(today: [FlagDay], now: Date) -> some View {
        let national = today.first { !$0.kind.isRegional }
        let yes = national != nil
        VStack(spacing: 10) {
            Text(L("today.question"))
                .font(Theme.display(17, weight: .regular))
                .foregroundStyle(Theme.muted)
                .padding(.top, 12)

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(yes ? L("today.yes") : (today.isEmpty ? L("today.no") : L("today.regional")))
                    .font(Theme.display(yes || today.isEmpty ? 104 : 54, weight: .bold))
                    .foregroundStyle(Theme.gold)
                    .shadow(color: .black.opacity(0.12), radius: 0, x: 0, y: 1)
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                Circle().fill(Theme.flagRed).frame(width: 14, height: 14).padding(.bottom, 18)
            }
            .accessibilityElement(children: .combine)

            if today.isEmpty {
                Text(L("today.none", FlagFormat.full.string(from: now)))
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 10) {
                    if let national { FlagGlyph(halfMast: national.kind.isHalfMast, size: 64) }
                    ForEach(today) { day in
                        Button { router.openFlagDayID = day.id } label: {
                            VStack(spacing: 5) {
                                Text(day.title).font(Theme.display(21)).foregroundStyle(Theme.ink).multilineTextAlignment(.center)
                                Text(day.kind.instruction).font(.subheadline).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                                day.kind.badges
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Vlagadvies

    private var adviceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("advice.header")).font(Theme.eyebrow).foregroundStyle(Theme.muted)
            if let advice {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: advice.symbol)
                        .font(.title2)
                        .foregroundStyle(advice.level == .good ? Color.green : (advice.level == .caution ? Color.orange : Theme.flagRed))
                        .frame(width: 32)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(advice.title).font(Theme.display(20)).foregroundStyle(Theme.ink)
                        Text(advice.detail).font(.subheadline).foregroundStyle(Theme.muted)
                        Text(L("advice.values", Int(advice.windKmh), Int(advice.gustKmh), Int(advice.temperature.rounded())))
                            .font(.caption).foregroundStyle(Theme.muted)
                    }
                }
            } else if adviceFailed {
                ContentUnavailableView {
                    Label(L("advice.failed.title"), systemImage: "cloud.slash")
                } description: {
                    Text(L("advice.failed.body"))
                } actions: {
                    Button(L("common.retry")) { Task { await loadAdvice() } }
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func loadAdvice() async {
        if DemoMode.isActive {
            advice = .evaluate(wind: 14, gust: 27, precipitation: 0, code: 1, temperature: 18)
            return
        }
        do {
            advice = try await WeatherService.fetch()
            adviceFailed = false
        } catch {
            adviceFailed = advice == nil
        }
    }

    // MARK: Daarna

    @ViewBuilder
    private func upcoming(now: Date) -> some View {
        let next = FlagCalendar.next(after: now, region: settings.region)
        let list = FlagCalendar.upcoming(from: FlagCalendar.addDays(1, to: now), region: settings.region, limit: 6)
            .filter { day in !next.contains(day) }
            .prefix(4)
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(L("today.then")).font(Theme.eyebrow).foregroundStyle(Theme.muted)
                Spacer()
                Button(L("today.fullAgenda")) { router.tab = .agenda }.font(.subheadline.weight(.semibold))
            }
            .padding(.bottom, 6)
            ForEach(Array(list)) { day in
                Button { router.openFlagDayID = day.id } label: { FlagDayRow(day: day, now: now) }
                    .buttonStyle(.plain)
                if day.id != list.last?.id { Divider() }
            }
        }
        .padding(16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// MARK: - Volgende vlagdag

struct NextFlagDayCard: View {
    let days: [FlagDay]
    @EnvironmentObject private var router: Router

    var body: some View {
        let day = days[0]
        VStack(alignment: .leading, spacing: 14) {
            Text(L("next.header")).font(Theme.eyebrow).foregroundStyle(Theme.gold)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(days) { d in
                    Text(d.title).font(Theme.display(days.count > 1 ? 22 : 26)).foregroundStyle(.white)
                }
                Text(FlagFormat.full.string(from: day.date).capitalizedFirst)
                    .font(.subheadline).foregroundStyle(.white.opacity(0.75))
                day.kind.badges.padding(.top, 2)
            }
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = max(0, day.date.timeIntervalSince(DemoMode.adjust(context.date)))
                HStack(spacing: 8) {
                    CountdownBox(value: Int(remaining) / 86_400, label: L("countdown.days"))
                    CountdownBox(value: Int(remaining) % 86_400 / 3_600, label: L("countdown.hours"))
                    CountdownBox(value: Int(remaining) % 3_600 / 60, label: L("countdown.minutes"))
                    CountdownBox(value: Int(remaining) % 60, label: L("countdown.seconds"))
                }
            }
            Button { router.openFlagDayID = day.id } label: {
                Text(L("common.moreInfo"))
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Theme.gold, in: Capsule())
                    .foregroundStyle(Theme.heroBottom)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(alignment: .topTrailing) {
            FlagGlyph(halfMast: day.kind.isHalfMast, size: 54).padding(18)
        }
    }
}

struct CountdownBox: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(verbatim: "\(value)")
                .font(Theme.display(28, weight: .semibold))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(value)))
                .foregroundStyle(.white)
            Text(label.uppercased()).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.6))
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct FlagDayRow: View {
    let day: FlagDay
    var now: Date = DemoMode.now

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(verbatim: String(FlagCalendar.calendar.component(.day, from: day.date)))
                    .font(Theme.display(22, weight: .bold))
                    .foregroundStyle(Theme.accent)
                Text(FlagFormat.month.string(from: day.date).uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.muted)
            }
            .frame(width: 50, height: 52)
            .background(Theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(day.title).font(.body.weight(.semibold)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: "\(FlagFormat.weekday.string(from: day.date).capitalizedFirst) · \(FlagFormat.relative(FlagCalendar.daysUntil(day.date, from: now)))")
                    .font(.caption).foregroundStyle(Theme.muted)
                day.kind.badges
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.muted.opacity(0.6))
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
