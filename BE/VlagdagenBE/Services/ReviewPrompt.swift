import StoreKit
import SwiftUI

/// App Store-beoordeling: eerste keer 4 uur na het eerste gebruik op dit toestel,
/// daarna hoogstens één keer per week, alleen op een rustig moment.
enum ReviewPrompter {
    private static let firstUseKey = "review.firstUseDate"
    private static let lastAskKey = "review.lastRequestDate"
    static let firstDelay: TimeInterval = 4 * 60 * 60
    static let interval: TimeInterval = 7 * 24 * 60 * 60

    static func registerUse(now: Date = .now, defaults: UserDefaults = .standard) {
        if defaults.object(forKey: firstUseKey) == nil { defaults.set(now, forKey: firstUseKey) }
    }

    static func isEligible(now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        isEligible(now: now,
                   firstUse: defaults.object(forKey: firstUseKey) as? Date,
                   lastAsk: defaults.object(forKey: lastAskKey) as? Date)
    }

    static func isEligible(now: Date, firstUse: Date?, lastAsk: Date?) -> Bool {
        guard let firstUse, now.timeIntervalSince(firstUse) >= firstDelay else { return false }
        if let lastAsk, now.timeIntervalSince(lastAsk) < interval { return false }
        return true
    }

    static func markRequested(now: Date = .now, defaults: UserDefaults = .standard) {
        defaults.set(now, forKey: lastAskKey)
    }
}

/// Hang aan de root-view: .reviewPrompt(isCalm: ...)
struct ReviewPromptModifier: ViewModifier {
    let isCalm: Bool
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var task: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .onAppear { ReviewPrompter.registerUse() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { schedule() } else { task?.cancel() }
            }
            .onChange(of: isCalm) { _, calm in
                if calm { schedule() } else { task?.cancel() }
            }
            .task { schedule() }
    }

    private func schedule() {
        task?.cancel()
        guard !DemoMode.isActive, isCalm, ReviewPrompter.isEligible() else { return }
        task = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled, isCalm, scenePhase == .active, ReviewPrompter.isEligible() else { return }
            ReviewPrompter.markRequested()
            requestReview()
        }
    }
}

extension View {
    func reviewPrompt(isCalm: Bool) -> some View { modifier(ReviewPromptModifier(isCalm: isCalm)) }
}
