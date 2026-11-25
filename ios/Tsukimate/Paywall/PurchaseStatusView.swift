import SwiftUI

/// P2 Purchase status. Speaks as the app, not as Yuki (billing is a system fact).
struct PurchaseStatusView: View {
    let state: PurchaseState
    /// Basic mode keeps memory for one session only, so "your memories are kept" would not be true.
    var isBasic = false
    var onRetry: () -> Void = {}
    var onClose: () -> Void = {}
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            NightBackground()
            VStack(spacing: 0) {
                Spacer(minLength: 24)
                VStack(spacing: 18) {
                    symbol
                    VStack(spacing: 10) {
                        Text(copy.title).font(Theme.title).accessibilityAddTraits(.isHeader)
                        Text(copy.message).font(.body).foregroundStyle(Theme.textSecondary)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.gutter + 8)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 24)
                actions
                    .padding(.horizontal, Theme.gutter)
                    .padding(.bottom, 12)
            }
        }
        .foregroundStyle(Theme.textPrimary)
        .animation(.easeInOut(duration: 0.25), value: state)
        .interactiveDismissDisabled(isBusy)
    }

    private var isBusy: Bool { [.idle, .purchasing, .activating, .restoring].contains(state) }

    private var doneMessage: String {
        isBasic ? "You can send up to 200 messages a day." : "Your memories are kept."
    }

    private var copy: (title: String, message: String) {
        switch state {
        case .idle, .purchasing:
            ("Connecting to the App Store", "Confirm the purchase in the App Store sheet.")
        case .waitingForApproval:
            ("Waiting for approval", "A family organizer needs to approve this purchase. Premium starts as soon as they do. You can keep using Tsukimate.")
        case .activating:
            ("Activating Premium", "Your payment went through. This takes a few seconds.")
        case .activationFailed:
            ("Premium isn't active yet", "Your purchase is safe and you won't be charged again. We couldn't confirm it with our server. You can close this and we'll keep trying.")
        case .cancelled:
            ("Purchase cancelled", "You weren't charged.")
        case .done:
            ("You're on Premium", doneMessage)
        case .restoring:
            ("Restoring purchases", "Checking your Apple Account.")
        case .nothingToRestore:
            ("Nothing to restore", "No purchases to restore on this Apple ID.")
        case .restored:
            ("Restored \u{2014} you're on Premium", doneMessage)
        }
    }

    @ViewBuilder private var symbol: some View {
        switch state {
        case .idle, .purchasing, .activating, .restoring:
            ProgressView().controlSize(.large).tint(Theme.lilac)
                .frame(width: 72, height: 72)
                .background(Theme.lilac.opacity(0.14), in: .circle)
        case .waitingForApproval: IconBadge(systemName: "person.2.fill")
        case .activationFailed: IconBadge(systemName: "arrow.clockwise", tint: Theme.moon)
        case .cancelled: IconBadge(systemName: "xmark")
        case .nothingToRestore: IconBadge(systemName: "magnifyingglass")
        case .done, .restored: IconBadge(systemName: "moon.stars.fill", tint: Theme.moon)
        }
    }

    @ViewBuilder private var actions: some View {
        switch state {
        case .idle, .purchasing, .activating, .restoring:
            EmptyView()
        case .waitingForApproval, .cancelled, .nothingToRestore:
            Button("OK", action: onClose).buttonStyle(.secondary)
        case .activationFailed:
            VStack(spacing: 4) {
                Button("Retry activation", action: onRetry).buttonStyle(.primary)
                HStack(spacing: 0) {
                    Button("Not now", action: onClose).frame(maxWidth: .infinity)
                    Button("Contact support") { openURL(Legal.support) }.frame(maxWidth: .infinity)
                }
                .buttonStyle(.textLink)
            }
        case .done, .restored:
            Button("Continue", action: onClose).buttonStyle(.primary)
        }
    }
}
