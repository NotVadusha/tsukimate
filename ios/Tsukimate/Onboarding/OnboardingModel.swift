import Foundation
import Observation

/// Steps after O1 Welcome. O1 is the root of the flow's navigation stack.
enum OnboardingStep: Hashable { case age, terms, sensitive, meet, adultsOnly }

/// Result of the iOS Declared Age Range sheet (`ageGates: 18`).
enum AgeRangeResult { case adult, minor, declined }

/// Onboarding decisions (design/app-screens.md §1 and §3). Writes the outcome to `AppState` on every answer,
/// so going back and changing an answer always leaves the right mode.
@MainActor @Observable
final class OnboardingModel {
    let app: AppState
    var path: [OnboardingStep] = []
    private(set) var ageShared: Bool?
    private(set) var termsAgreedAt: Date?

    init(app: AppState) { self.app = app }

    func start() { path = [.age] }

    func ageRange(_ result: AgeRangeResult) {
        switch result {
        case .minor: path.append(.adultsOnly)
        case .adult, .declined:
            ageShared = result == .adult
            updateMode()
            path.append(.terms)
        }
    }

    func agreeToTerms(now: Date = .now) {
        termsAgreedAt = now
        app.aiDataConsent = true
        path.append(.sensitive)
    }

    func sensitiveTopics(allow: Bool) {
        app.sensitiveTopics = allow
        updateMode()
        path.append(.meet)
    }

    /// Companion needs an adult signal and sensitive-topics consent. The first missing one is the Basic reason.
    private func updateMode() {
        if ageShared == false { app.mode = .basic(.ageNotShared) }
        else if !app.sensitiveTopics { app.mode = .basic(.sensitiveOff) }
        else { app.mode = .companion }
        if app.isBasic { app.romance = .friend }
    }

    /// Fake StoreKit restore. shortcut: always finds Premium; replace with `AppStore.sync()` + `/v1/me` attach.
    func restore() -> RestoreResult {
        app.membership = .premium(renews: Fixtures.day(30))
        return .restored
    }
}

enum RestoreResult: Equatable { case restored, nothingFound }
