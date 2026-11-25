import SwiftUI

// STUB — owned by the onboarding agent. Keep this type name and initializer.
struct OnboardingFlow: View {
    var onFinish: () -> Void
    var body: some View { Button("Finish onboarding", action: onFinish).buttonStyle(.primary).padding() }
}
