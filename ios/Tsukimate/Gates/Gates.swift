import SwiftUI

// Gates G1–G4 (design/app-screens.md §7). Calm and plain: icon, one title, one message, actions pinned at the bottom.
// Every gate links to H1 (Help now).

/// "Help now" link that opens H1 in a sheet. Use it on every gate.
struct HelpNowLink: View {
    /// A 44 pt glass circle for top bars instead of a text link.
    var iconOnly = false
    @State private var showing = false
    var body: some View {
        Group {
            if iconOnly {
                Button { showing = true } label: {
                    Image(systemName: "heart.fill").font(.body.weight(.semibold)).frame(width: 44, height: 44)
                }
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("Help now")
            } else {
                Button { showing = true } label: { Label("Help now", systemImage: "heart.fill") }
                    .buttonStyle(.textLink)
            }
        }
        .accessibilityHint("Shows crisis lines for your country")
        .sheet(isPresented: $showing) { NavigationStack { CrisisResourcesView() } }
    }
}

private struct GateCopy: View {
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 12) {
            Text(title).font(Theme.title).accessibilityAddTraits(.isHeader)
            Text(message).font(.body).foregroundStyle(Theme.textSecondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}

private struct GateIcon: View {
    let systemName: String
    var body: some View { IconBadge(systemName: systemName).padding(.top, 96).accessibilityHidden(true) }
}

/// G1 Adults only. Server lock; only support unlocks it.
struct AdultsOnlyGate: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        PageScaffold {
            GateIcon(systemName: "lock.fill")
        } content: {
            GateCopy(title: "Tsukimate is for adults",
                     message: "Based on the age range on this iPhone, Tsukimate can't be used here. If you think this is a mistake, contact support.")
        } actions: {
            Button("Contact support") { openURL(Legal.support) }.buttonStyle(.secondary)
            HelpNowLink()
            // shortcut: an email request until the account delete endpoint exists; the UI never claims a deletion it does not do.
            Button("Email support to delete my data") { openURL(Legal.deleteRequest) }
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .frame(minHeight: 44)
                .accessibilityHint("Opens an email to support asking to delete your data")
        }
    }
}

/// G2 Basic mode explainer: why this device is in Basic and the one action that fixes it.
struct BasicModeExplainer: View {
    /// Overrides the app's reason for previews and screenshots.
    var reason: AppState.BasicReason? = nil
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var sharing = false

    private var current: AppState.BasicReason {
        if let reason { return reason }
        if case .basic(let r) = app.mode { return r }
        return .ageNotShared
    }

    private var message: String {
        switch current {
        case .ageNotShared:
            "Your iPhone didn't share an age range, so Yuki can't keep long-term memories or send follow-ups. Tsukimate only sees a range like \u{201C}18 or over\u{201D}, never your birthday."
        case .sensitiveOff:
            "Sensitive topics are off. Memories can include health, relationships and feelings, so long-term memory and follow-ups need this permission."
        case .newYork:
            "Long-term memory isn't available in New York yet. New York requires an age check that Tsukimate doesn't offer yet. Chat works as usual."
        }
    }

    // shortcut: fakes the Declared Age Range request (adult result); call the real API with onboarding's O2 code.
    private func shareAgeRange() {
        sharing = true
        Task {
            try? await Task.sleep(for: .seconds(1))
            app.mode = .companion
            sharing = false
            dismiss()
        }
    }

    var body: some View {
        PageScaffold {
            GateIcon(systemName: "moon.circle")
        } content: {
            GateCopy(title: "You're in Basic mode", message: message)
            Card {
                Text("In Basic mode").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textSecondary)
                    .textCase(.uppercase)
                ModeRow(included: true, text: "Chat with Yuki")
                ModeRow(included: true, text: "Help now, any time")
                ModeRow(included: false, text: "Long-term memory")
                ModeRow(included: false, text: "Follow-ups")
            }
            .padding(.top, 8)
        } actions: {
            switch current {
            case .ageNotShared:
                Button { shareAgeRange() } label: {
                    if sharing { ProgressView().tint(Theme.ink) } else { Text("Share age range") }
                }
                .buttonStyle(.primary)
                .disabled(sharing)
                .accessibilityLabel(sharing ? "Sharing age range" : "Share age range")
                Button("Not now") { dismiss() }.buttonStyle(.textLink)
            case .sensitiveOff:
                Button("Allow sensitive topics") { app.sensitiveTopics = true; app.mode = .companion; dismiss() }.buttonStyle(.primary)
                Button("Not now") { dismiss() }.buttonStyle(.textLink)
            case .newYork:
                Button("OK") { dismiss() }.buttonStyle(.secondary)
            }
            HelpNowLink()
        }
    }
}

private struct ModeRow: View {
    let included: Bool
    let text: String
    var body: some View {
        Label {
            Text(text).font(.body).foregroundStyle(included ? Theme.textPrimary : Theme.textSecondary)
        } icon: {
            Image(systemName: included ? "checkmark.circle.fill" : "minus.circle")
                .foregroundStyle(included ? Theme.lilac : Theme.textTertiary)
        }
        .accessibilityLabel(included ? text : "Not included: \(text)")
    }
}

/// G3 Can't connect (first launch with no network). Elsewhere the app uses banners.
struct CantConnectGate: View {
    var onRetry: () -> Void = {}
    var body: some View {
        PageScaffold {
            GateIcon(systemName: "wifi.slash")
        } content: {
            GateCopy(title: "Can't connect",
                     message: "Tsukimate needs the internet to start for the first time. Check Wi-Fi or mobile data, then try again.")
        } actions: {
            Button("Try again", action: onRetry).buttonStyle(.primary)
            HelpNowLink()
            Text("Help now works without internet.").font(.footnote).foregroundStyle(Theme.textSecondary)
        }
    }
}

/// G4 No free days on this device (reinstall after account deletion).
struct NoFreeDaysGate: View {
    @State private var showPaywall = false
    var body: some View {
        PageScaffold {
            GateIcon(systemName: "moon.zzz")
        } content: {
            GateCopy(title: "Free days were already used on this device",
                     message: "This iPhone used its 14 free days before Tsukimate was reinstalled. Premium lets you keep talking with Yuki.")
        } actions: {
            Button("See Premium") { showPaywall = true }.buttonStyle(.primary)
            HelpNowLink()
        }
        .sheet(isPresented: $showPaywall) { PaywallView(context: .settings) }
    }
}
