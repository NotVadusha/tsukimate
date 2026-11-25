import SwiftUI

/// First run: O1 Welcome → O2 Age → O3 Terms & AI data → O4 Sensitive topics → O5 Meet Yuki → `onFinish` (Home, first chat).
struct OnboardingFlow: View {
    var onFinish: () -> Void
    @Environment(AppState.self) private var app
    @State private var model: OnboardingModel?

    var body: some View {
        if let model {
            FlowStack(model: model, onFinish: onFinish)
        } else {
            Color.clear.onAppear { model = OnboardingModel(app: app) }
        }
    }
}

private struct FlowStack: View {
    @Bindable var model: OnboardingModel
    var onFinish: () -> Void

    var body: some View {
        NavigationStack(path: $model.path) {
            WelcomeView(onStart: model.start, onRestore: model.restore)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(for: OnboardingStep.self) { step in
                    screen(step).onboardingPage()
                }
        }
    }

    @ViewBuilder private func screen(_ step: OnboardingStep) -> some View {
        switch step {
        case .age: AgeRangeView(onResult: model.ageRange)
        case .terms: TermsView(onAgree: { model.agreeToTerms() })
        case .sensitive: SensitiveTopicsView(onAnswer: model.sensitiveTopics)
        case .meet: MeetYukiView(onSayHi: onFinish)
        case .adultsOnly: AdultsOnlyGate().navigationBarBackButtonHidden()
        }
    }
}

extension View {
    /// Pushed onboarding page: system back chevron, transparent bar.
    func onboardingPage() -> some View {
        navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
    }
}

/// Shows a page one level deep in a NavigationStack, so catalog shots match the real flow (back chevron included).
struct InFlow<Content: View>: View {
    @ViewBuilder var content: Content
    @State private var path = [0]
    var body: some View {
        NavigationStack(path: $path) {
            Theme.night.ignoresSafeArea()
                .navigationDestination(for: Int.self) { _ in content.onboardingPage() }
        }
    }
}
