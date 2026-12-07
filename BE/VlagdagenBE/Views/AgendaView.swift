import SwiftUI

struct AgendaView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var showPast = false
    @State private var selected: FlagDay?
    @State private var search = ""

    private var years: [Int] {
        let y = FlagCalendar.calendar.component(.year, from: DemoMode.now)
        return Array(y...(y + 2))
    }

    var body: some View {
        NavigationStack {
            List {
                Section { CalendarExportBanner() }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))

                ForEach(years, id: \.self) { year in
                    let today = FlagCalendar.startOfDay(DemoMode.now)
                    let days = FlagCalendar.flagDays(in: year, region: settings.region)
                        .filter { showPast || $0.date >= today }
                        .filter { search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) }
                    if !days.isEmpty {
                        Section {
                            ForEach(days) { day in
                                Button { selected = day } label: {
                                    FlagDayRow(day: day).opacity(day.date < today ? 0.45 : 1)
                                }
                                .buttonStyle(.plain)
                            }
                        } header: {
                            Text(verbatim: String(year)).font(Theme.display(20)).foregroundStyle(Theme.ink).textCase(nil)
                        }
                    }
                }

                Section {
                    Text(L("agenda.rules")).font(.footnote).foregroundStyle(Theme.muted)
                } footer: {
                    Text(L("agenda.source"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(L("tab.agenda"))
            .searchable(text: $search, prompt: Text(L("agenda.search")))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle(isOn: $showPast.animation()) {
                        Label(L("agenda.showPast"), systemImage: "clock.arrow.circlepath")
                    }
                    .toggleStyle(.button)
                }
            }
            .sheet(item: $selected) { day in
                NavigationStack { FlagDayDetailView(day: day) }
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

/// Knop om alle vlagdagen in een eigen agenda op het toestel te zetten.
struct CalendarExportBanner: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var busy = false
    @State private var message: String?
    @State private var success = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "calendar.badge.plus").font(.title2).foregroundStyle(Theme.gold)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L("calendar.banner.title")).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    Text(L("calendar.banner.body")).font(.caption).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                Button {
                    Task { await export() }
                } label: {
                    Group {
                        if busy { ProgressView().tint(Theme.heroBottom) }
                        else { Text(CalendarExporter.isInstalled ? L("calendar.update") : L("calendar.add")) }
                    }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Theme.gold, in: Capsule())
                    .foregroundStyle(Theme.heroBottom)
                }
                .disabled(busy)
            }
            if let message {
                Text(message).font(.caption).foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(14)
        .background(LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .sensoryFeedback(.success, trigger: success)
    }

    private func export() async {
        busy = true
        defer { busy = false }
        switch await CalendarExporter.export(region: settings.region) {
        case .added(let n):
            message = L("calendar.added", n)
            success += 1
        case .denied:
            message = L("calendar.denied")
        case .failed(let error):
            message = L("calendar.failed", error)
        }
    }
}

// MARK: - Detail

struct FlagDayDetailView: View {
    let day: FlagDay
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(FlagFormat.relative(FlagCalendar.daysUntil(day.date, from: DemoMode.now)).uppercased())
                            .font(Theme.eyebrow).foregroundStyle(Theme.accent)
                        Text(day.title).font(Theme.display(28)).foregroundStyle(Theme.ink)
                        Text(FlagFormat.full.string(from: day.date).capitalizedFirst)
                            .font(.subheadline).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    FlagGlyph(halfMast: day.kind.isHalfMast, size: 60)
                }

                card(L("detail.how"), "flag.fill") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(day.kind.instruction)
                        day.kind.badges
                    }
                }
                card(L("detail.about"), day.kind.symbol) { Text(day.kind.about) }
                card(L("detail.who"), "building.columns.fill") {
                    Text(day.kind.isRegional ? L("detail.who.regional") : L("detail.who.national"))
                }

                Toggle(isOn: Binding(get: { settings.isEnabled(day.kind) }, set: { settings.setEnabled(day.kind, $0) })) {
                    Label(L("detail.notify", day.kind.shortTitle), systemImage: "bell.badge.fill")
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                ShareLink(item: URL(string: "https://vlagdagen.be")!,
                          message: Text(verbatim: "\(day.title) – \(FlagFormat.full.string(from: day.date)). \(day.kind.instruction)")) {
                    Label(L("detail.share"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button(L("common.done")) { dismiss() } }
        }
    }

    private func card<C: View>(_ title: String, _ symbol: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
            content().font(.subheadline).foregroundStyle(Theme.ink)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
