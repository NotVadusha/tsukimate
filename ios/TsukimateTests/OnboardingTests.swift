import Testing
import Foundation
@testable import Tsukimate

@Suite("Onboarding")
@MainActor
struct OnboardingTests {
    @Test func adultWhoAllowsEverythingGetsCompanion() {
        let m = OnboardingModel(app: AppState())
        m.start()
        m.ageRange(.adult)
        m.agreeToTerms()
        m.sensitiveTopics(allow: true)
        #expect(m.path == [.age, .terms, .sensitive, .meet])
        #expect(m.app.mode == .companion)
        #expect(m.termsAgreedAt != nil)
    }

    @Test func declinedAgeIsBasicEvenIfSensitiveAllowed() {
        let m = OnboardingModel(app: AppState())
        m.start()
        m.ageRange(.declined)
        m.agreeToTerms()
        m.sensitiveTopics(allow: true)
        #expect(m.app.mode == .basic(.ageNotShared))
    }

    @Test func sensitiveNotNowIsBasicAndForcesFriend() {
        let app = AppState()
        app.romance = .sweeter
        let m = OnboardingModel(app: app)
        m.start()
        m.ageRange(.adult)
        m.agreeToTerms()
        m.sensitiveTopics(allow: false)
        #expect(app.mode == .basic(.sensitiveOff))
        #expect(app.romance == .friend)
    }

    @Test func minorGoesToAdultsOnlyGate() {
        let m = OnboardingModel(app: AppState())
        m.start()
        m.ageRange(.minor)
        #expect(m.path == [.age, .adultsOnly])
        #expect(m.app.mode == .companion) // unchanged; G1 decides what happens next
    }

    @Test func goingBackAndChangingAnAnswerFixesTheMode() {
        let m = OnboardingModel(app: AppState())
        m.start()
        m.ageRange(.adult)
        m.agreeToTerms()
        m.sensitiveTopics(allow: false)
        m.path.removeLast()            // back to O4
        m.sensitiveTopics(allow: true)
        #expect(m.app.mode == .companion)
    }
}
