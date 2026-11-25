import SwiftUI

/// Icon, title and lead paragraph at the top of O2–O4.
struct OnboardingHeader: View {
    let icon: String?
    let title: LocalizedStringKey
    var lead: LocalizedStringKey?
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let icon { IconBadge(systemName: icon) }
            Text(title)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let lead {
                Text(lead).font(.body).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: O2 Adults only

struct AgeRangeView: View {
    var onResult: (AgeRangeResult) -> Void
    @State private var askingSystem = false

    var body: some View {
        PageScaffold {
            EmptyView()
        } content: {
            OnboardingHeader(icon: "person.badge.shield.checkmark", title: "Tsukimate is for adults, 18+.",
                             lead: "iOS can confirm this for us without showing us your birthday.")
            Card {
                Text("What's shared").font(Theme.headline)
                InfoRow(icon: "checkmark.circle", text: "An age range from your Apple Account, nothing else.")
                InfoRow(icon: "xmark.circle", text: "Not your birthday, your name or your Apple Account.")
                InfoRow(icon: "moon.zzz", text: "If you don't share it, you can still chat in Basic mode. Yuki won't remember after each session.")
            }
        } actions: {
            Button("Share my age range") { askingSystem = true }.buttonStyle(.primary)
            Button("Not now") { onResult(.declined) }.buttonStyle(.textLink)
        }
        // shortcut: stands in for DeclaredAgeRange's system sheet (AgeRangeService.requestAgeRange(ageGates: 18)) until the
        // entitlement is set up; wire the real call here.
        .confirmationDialog("Share your age range with Tsukimate?", isPresented: $askingSystem, titleVisibility: .visible) {
            Button("Share 18 or over") { onResult(.adult) }
            Button("Share under 18") { onResult(.minor) }
            Button("Don't Share", role: .cancel) { onResult(.declined) }
        } message: {
            Text("Tsukimate will only see whether you're 18 or over.")
        }
    }
}

// MARK: O3 Terms & AI data

struct TermsView: View {
    var onAgree: () -> Void
    @Environment(AppState.self) private var app
    @State var declined = false
    @State private var showCloseInfo = false

    var body: some View {
        if declined { declinedPage } else { termsPage }
    }

    private var termsPage: some View {
        @Bindable var app = app
        return PageScaffold {
            EmptyView()
        } content: {
            OnboardingHeader(icon: nil, title: "Your chats and your data")
            Card {
                InfoRow(icon: "paperplane", text: "Your messages and saved memories are sent to Anthropic to generate Yuki's replies.")
                InfoRow(icon: "server.rack", text: "They're stored on our servers. We're an EU company and use US processors.")
                InfoRow(icon: "trash", text: "You can delete your chat history or your account any time in Settings.")
                Divider().overlay(Theme.nightLine)
                HStack(spacing: 20) {
                    Link("Terms of Use", destination: URL(string: "https://tsukimate.app/terms")!)
                    Link("Privacy Policy", destination: URL(string: "https://tsukimate.app/privacy")!)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.lilac)
                .frame(minHeight: 44)
            }
            Toggle(isOn: $app.usageStats) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Share anonymous usage stats").font(.body)
                    Text("Optional. Helps us find bugs. Never includes your messages.")
                        .font(.footnote).foregroundStyle(Theme.textSecondary)
                }
            }
            .tint(Theme.violet)
            .padding(16)
            .background(Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.nightLine))
        } actions: {
            Button("Agree and continue", action: onAgree).buttonStyle(.primary)
            Button("Don't agree") { withAnimation { declined = true } }.buttonStyle(.textLink)
        }
    }

    private var declinedPage: some View {
        PageScaffold {
            EmptyView()
        } content: {
            OnboardingHeader(icon: "exclamationmark.bubble", title: "Tsukimate can't work without this",
                             lead: "Yuki's replies are written by an AI model run by Anthropic, so your messages have to be sent there. Nothing has been saved yet.")
            if showCloseInfo {
                Card {
                    Text("Leaving is fine").font(Theme.headline)
                    InfoRow(icon: "hand.draw", text: "Swipe up from the bottom edge to close Tsukimate. You can delete it from your Home Screen like any app.")
                    InfoRow(icon: "arrow.uturn.backward", text: "If you change your mind, open it again and you'll start here.")
                }
                .transition(.opacity)
            }
        } actions: {
            Button("Back") { withAnimation { declined = false } }.buttonStyle(.primary)
            Button("How to leave") { withAnimation { showCloseInfo = true } }
                .buttonStyle(.textLink)
                .opacity(showCloseInfo ? 0 : 1)
                .accessibilityHidden(showCloseInfo)
        }
    }
}

// MARK: O4 Sensitive topics

struct SensitiveTopicsView: View {
    var onAnswer: (Bool) -> Void

    var body: some View {
        PageScaffold {
            EmptyView()
        } content: {
            OnboardingHeader(icon: "heart.text.square", title: "Sensitive topics",
                             lead: "Chats sometimes touch health, relationships or hard days. Allow Tsukimate to process and remember these topics?")
            Card {
                Text("If you choose Not now").font(Theme.headline)
                InfoRow(icon: "moon.zzz", text: "Tsukimate runs in Basic mode: Yuki forgets everything after each session, so nothing sensitive is saved.")
                InfoRow(icon: "paperplane", text: "Your messages are still sent to generate a reply, and deleted with your history.")
            }
            Text("You can change this any time in Settings › Privacy & data.")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            Button("Allow") { onAnswer(true) }.buttonStyle(.primary)
            Button("Not now") { onAnswer(false) }.buttonStyle(.textLink)
        }
    }
}
