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
                    screen(step)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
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
