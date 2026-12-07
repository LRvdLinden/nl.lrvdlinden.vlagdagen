import SwiftUI

struct RootView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var router: Router
    @State private var showSplash = !DemoMode.skipSplash

    private var showOnboarding: Bool { !settings.onboardingDone && !showSplash }

    var body: some View {
        ZStack {
            tabs
                .fullScreenCover(isPresented: Binding(
                    get: { showOnboarding },
                    set: { if !$0 { settings.onboardingDone = true } }
                )) {
                    OnboardingView()
                }
                .sheet(item: Binding(
                    get: { showSplash ? nil : router.openFlagDayID.flatMap(flagDay(for:)) },
                    set: { router.openFlagDayID = $0?.id }
                )) { day in
                    NavigationStack { FlagDayDetailView(day: day) }
                        .presentationDetents(DemoMode.isActive ? [.large] : [.medium, .large])
                }

            if showSplash {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.4)) { showSplash = false }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.04)))
                .zIndex(1)
            }
        }
        .reviewPrompt(isCalm: !showSplash && settings.onboardingDone && router.openFlagDayID == nil)
        .task {
            if let id = DemoMode.flagDayID { router.openFlagDayID = id }
        }
    }

    private var tabs: some View {
        TabView(selection: $router.tab) {
            TodayView()
                .tabItem { Label(L("tab.today"), systemImage: "flag.fill") }
                .tag(Router.Tab.today)
            AgendaView()
                .tabItem { Label(L("tab.agenda"), systemImage: "calendar") }
                .tag(Router.Tab.agenda)
            GuideView()
                .tabItem { Label(L("tab.guide"), systemImage: "book.fill") }
                .tag(Router.Tab.guide)
            FAQView()
                .tabItem { Label(L("tab.faq"), systemImage: "questionmark.circle.fill") }
                .tag(Router.Tab.faq)
            SettingsView()
                .tabItem { Label(L("tab.settings"), systemImage: "gearshape.fill") }
                .tag(Router.Tab.settings)
        }
    }

    private func flagDay(for id: String) -> FlagDay? {
        let year = FlagCalendar.calendar.component(.year, from: DemoMode.now)
        return (year - 1...year + 3).flatMap { FlagCalendar.flagDays(in: $0) }.first { $0.id == id }
    }
}

/// Geanimeerd openingsscherm (max. ~1 s): de Belgische vlag gaat omhoog en wappert.
struct SplashView: View {
    var onFinish: () -> Void
    @State private var hoisted = false
    @State private var showTitle = false

    var body: some View {
        GeometryReader { geo in
            let mast = min(geo.size.height * 0.34, 300)
            let flagW = mast * 0.78
            ZStack {
                LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                VStack(spacing: 26) {
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [.white, Color(hex: 0xC9CCD4)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 6, height: mast)
                            .offset(x: -3)
                        Circle().fill(Theme.gold).frame(width: 16, height: 16).offset(x: -8, y: -12)
                        WavingBelgianFlag()
                            .frame(width: flagW, height: flagW * 0.8)
                            .offset(x: 3, y: hoisted ? 4 : mast - flagW * 0.7)
                    }
                    .frame(width: flagW + 6, height: mast, alignment: .topLeading)
                    VStack(spacing: 6) {
                        Text(verbatim: "Vlagdagen")
                            .font(Theme.display(42, weight: .bold))
                            .foregroundStyle(.white)
                        Text(L("splash.country"))
                            .font(Theme.display(20, weight: .regular))
                            .foregroundStyle(Theme.gold)
                    }
                    .opacity(showTitle ? 1 : 0)
                    .offset(y: showTitle ? 0 : 12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { hoisted = true }
            withAnimation(.easeOut(duration: 0.35).delay(0.25)) { showTitle = true }
            try? await Task.sleep(for: .milliseconds(1000))
            onFinish()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L("app.name"))
    }
}
