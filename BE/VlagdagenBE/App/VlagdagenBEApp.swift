import SwiftUI
import UserNotifications
import WidgetKit

@main
struct VlagdagenBEApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var settings = AppSettings()
    @StateObject private var router = Router.shared
    @AppStorage("ui.appearance") private var appearance: AppearanceSetting = .system
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(router)
                .tint(Theme.accent)
                .preferredColorScheme(appearance.colorScheme)
                .task { await refresh() }
                .onChange(of: settings.snapshot) { _, _ in Task { await refresh() } }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { Task { await refresh() } }
                }
                .onOpenURL { url in router.handle(url) }
        }
    }

    private func refresh() async {
        await NotificationScheduler.reschedule(settings.snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

@MainActor
final class Router: ObservableObject {
    static let shared = Router()

    enum Tab: String, Hashable { case today, agenda, guide, faq, settings }

    @Published var tab: Tab = Tab(rawValue: DemoMode.tab ?? "") ?? .today
    @Published var openFlagDayID: String?

    /// vlagdagenbe://today, vlagdagenbe://agenda, vlagdagenbe://day/<id>
    func handle(_ url: URL) {
        guard url.scheme == "vlagdagenbe" else { return }
        switch url.host {
        case "agenda": tab = .agenda
        case "day": tab = .today; openFlagDayID = url.pathComponents.dropFirst().first
        default: tab = .today
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // Info.plist geeft alle vier de standen op (iPad-multitasking); iPhone blijft staand.
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .pad ? .all : .portrait
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        let id = response.notification.request.content.userInfo["flagDayID"] as? String
        await MainActor.run {
            Router.shared.tab = .today
            Router.shared.openFlagDayID = id
        }
    }
}
