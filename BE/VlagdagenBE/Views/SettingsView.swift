import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @AppStorage("ui.appearance") private var appearance: AppearanceSetting = .system
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var status: UNAuthorizationStatus = .notDetermined
    @State private var showWhatsNew = false
    @State private var testSent = 0

    var body: some View {
        NavigationStack {
            Form {
                // 1. App-specifieke instellingen
                Section {
                    Picker(selection: $settings.region) {
                        ForEach(Region.allCases) { Text($0.title).tag($0) }
                    } label: {
                        Label(L("settings.region"), systemImage: "map")
                    }
                } header: {
                    Text(L("settings.region.header"))
                } footer: {
                    Text(L("settings.region.footer"))
                }

                notificationsSection

                if settings.notificationsEnabled && status != .denied {
                    Section(L("settings.perDay")) {
                        ForEach(FlagDayKind.allCases.filter { !$0.isRegional || settings.region.regionalKinds.contains($0) }) { kind in
                            Toggle(isOn: Binding(get: { settings.isEnabled(kind) }, set: { settings.setEnabled(kind, $0) })) {
                                Label(kind.shortTitle, systemImage: kind.symbol)
                            }
                        }
                    }
                }

                Section {
                    CalendarExportBanner()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text(L("settings.calendar"))
                }

                // 2. Weergave
                Section(L("settings.appearance")) {
                    Picker(L("settings.appearance"), selection: $appearance) {
                        ForEach(AppearanceSetting.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                // 3. Links
                Section {
                    Link(destination: URL(string: "https://lrvdlinden.app/privacy")!) {
                        Label(L("settings.privacy"), systemImage: "hand.raised")
                    }
                    Link(destination: URL(string: "https://vlagdagen.be")!) {
                        Label(L("settings.support"), systemImage: "questionmark.circle")
                    }
                    Link(destination: URL(string: "https://apps.apple.com/nl/app/id6740135147?action=write-review")!) {
                        Label(L("settings.review"), systemImage: "star.bubble")
                    }
                    Button { showWhatsNew = true } label: {
                        Label(L("settings.whatsNew"), systemImage: "sparkles")
                    }
                    Link(destination: URL(string: "https://lrvdlinden.app/donate")!) {
                        Label(L("settings.donate"), systemImage: "heart")
                    }
                    ShareLink(item: URL(string: "https://vlagdagen.be")!, message: Text(L("settings.share.message"))) {
                        Label(L("settings.share"), systemImage: "square.and.arrow.up")
                    }
                    Button { settings.onboardingDone = false } label: {
                        Label(L("settings.showWelcome"), systemImage: "hand.wave")
                    }
                } footer: {
                    Text(L("settings.disclaimer"))
                }

                // 4. Ontdekken
                Section {
                    MoreAppsCard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text(MoreAppsText.current.section)
                }

                // 5. App-info
                Section {
                    AppInfoFooter()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(L("tab.settings"))
            .task { await refreshStatus() }
            .onChange(of: scenePhase) { _, p in if p == .active { Task { await refreshStatus() } } }
            .sheet(isPresented: $showWhatsNew) { WhatsNewView() }
            .sensoryFeedback(.success, trigger: testSent)
        }
    }

    private var notificationsSection: some View {
        Section {
            if status == .denied {
                VStack(alignment: .leading, spacing: 8) {
                    Label(L("settings.notify.denied"), systemImage: "bell.slash.fill").foregroundStyle(Theme.flagRed)
                    Button(L("settings.openSettings")) {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    }
                }
            } else {
                Toggle(isOn: Binding(get: { settings.notificationsEnabled }, set: { on in
                    settings.notificationsEnabled = on
                    if on && status == .notDetermined {
                        Task {
                            await NotificationScheduler.requestAuthorization()
                            await refreshStatus()
                            await NotificationScheduler.reschedule(settings.snapshot)
                        }
                    }
                })) {
                    Label(L("settings.notify.toggle"), systemImage: "bell.badge.fill")
                }
                if settings.notificationsEnabled {
                    DatePicker(selection: Binding(get: { settings.notifyTime }, set: { settings.notifyTime = $0 }),
                               displayedComponents: .hourAndMinute) {
                        Label(L("settings.notify.time"), systemImage: "alarm.fill")
                    }
                    Toggle(isOn: $settings.eveningBefore) {
                        Label(L("settings.notify.evening"), systemImage: "moon.stars.fill")
                    }
                    Button {
                        Task { await sendTest() }
                    } label: {
                        Label(L("settings.notify.test"), systemImage: "paperplane.fill")
                    }
                }
            }
        } header: {
            Text(L("settings.notify.header"))
        } footer: {
            if settings.notificationsEnabled && status != .denied {
                Text(L("settings.notify.footer", settings.notifyTimeLabel))
            }
        }
    }

    private func refreshStatus() async {
        status = await NotificationScheduler.authorizationStatus()
    }

    private func sendTest() async {
        let next = FlagCalendar.next(after: DemoMode.now, region: settings.region)
        guard !next.isEmpty else { return }
        let content = NotificationScheduler.morningContent(next)
        content.subtitle = L("settings.notify.testSubtitle")
        try? await UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "test.\(UUID().uuidString)", content: content,
                                  trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)))
        testSent += 1
    }
}

// MARK: - Wat is nieuw

struct WhatsNewView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(1...7, id: \.self) { i in
                        Label(L("whatsnew.\(i)"), systemImage: ["sparkles", "bell.badge.fill", "calendar.badge.plus",
                                                                  "map.fill", "flag.fill", "rectangle.3.group.fill",
                                                                  "globe"][i - 1])
                    }
                } header: {
                    Text(L("whatsnew.version", Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0.0"))
                }
            }
            .navigationTitle(L("settings.whatsNew"))
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(L("common.done")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Welkomstscherm (3 stappen)

struct OnboardingView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var page = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 24) {
                TabView(selection: $page) {
                    pageView(0, symbol: nil, title: L("onboarding.1.title"), body: L("onboarding.1.body")).tag(0)
                    pageView(1, symbol: "bell.badge.fill", title: L("onboarding.2.title"), body: L("onboarding.2.body")).tag(1)
                    regionPage.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    switch page {
                    case 0: withAnimation { page = 1 }
                    case 1:
                        Task {
                            _ = await NotificationScheduler.requestAuthorization()
                            settings.notificationsEnabled = true
                            withAnimation { page = 2 }
                        }
                    default:
                        settings.onboardingDone = true
                    }
                } label: {
                    Text(page == 1 ? L("onboarding.notify") : (page == 2 ? L("onboarding.start") : L("onboarding.next")))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .foregroundStyle(Theme.heroBottom)
                }
                if page == 1 {
                    Button(L("onboarding.later")) {
                        settings.notificationsEnabled = false
                        withAnimation { page = 2 }
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(24)
            .frame(maxWidth: 560)
        }
    }

    private func pageView(_ index: Int, symbol: String?, title: String, body: String) -> some View {
        VStack(spacing: 24) {
            Spacer()
            if let symbol {
                Image(systemName: symbol).font(.system(size: 72)).foregroundStyle(Theme.gold).accessibilityHidden(true)
            } else {
                WavingBelgianFlag(speed: 0.8).frame(width: 170, height: 136)
            }
            Text(title).font(Theme.display(34, weight: .bold)).foregroundStyle(.white).multilineTextAlignment(.center)
            Text(body).font(.body).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
            Spacer()
        }
    }

    private var regionPage: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "map.fill").font(.system(size: 64)).foregroundStyle(Theme.gold).accessibilityHidden(true)
            Text(L("onboarding.3.title")).font(Theme.display(32, weight: .bold)).foregroundStyle(.white).multilineTextAlignment(.center)
            Text(L("onboarding.3.body")).font(.body).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
            VStack(spacing: 8) {
                ForEach(Region.allCases) { region in
                    Button { settings.region = region } label: {
                        HStack {
                            Text(region.title)
                            Spacer()
                            if settings.region == region { Image(systemName: "checkmark.circle.fill") }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 11)
                        .background(.white.opacity(settings.region == region ? 0.18 : 0.08), in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
            }
            .sensoryFeedback(.selection, trigger: settings.region)
            Spacer()
        }
    }
}
