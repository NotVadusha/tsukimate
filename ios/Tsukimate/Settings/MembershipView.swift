import SwiftUI

/// S2 Membership: plan, dates, Restore purchases, Manage in Apple (spec §6).
struct MembershipView: View {
    enum Restore: Equatable { case idle, restoring, restored, nothingToRestore, failed }

    @Environment(AppState.self) private var app
    @State private var restore: Restore
    @State private var showPaywall = false

    init(restore: Restore = .idle) { _restore = State(initialValue: restore) }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Image(systemName: planIcon).font(.title3.weight(.semibold)).foregroundStyle(Theme.moon)
                            .accessibilityHidden(true)
                        Text(planName).font(Theme.title)
                    }
                    Text(planDetail).font(.subheadline).foregroundStyle(Theme.textSecondary)
                    if let status { Pill(text: status.text, tint: status.tint).foregroundStyle(.white) }
                }
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)

                if showsPlansButton {
                    Button("See Premium plans") { showPaywall = true }
                        .buttonStyle(.primary).padding(.vertical, 6)
                        .listRowSeparator(.hidden)
                }
            }
            .listRowBackground(MembershipHeader.background(app.membership))

            Section {
                Button { Task { await runRestore() } } label: {
                    HStack {
                        SettingsRow(title: "Restore purchases", icon: "arrow.clockwise", tint: RowTint.violet)
                        if restore == .restoring { ProgressView().accessibilityLabel("Restoring") }
                    }
                }
                .disabled(restore == .restoring)
                LinkRow(title: "Manage in Apple", icon: "applelogo", tint: RowTint.grey, url: Links.manageSubscription)
            } footer: {
                restoreFooter
            }
            .nightRow()

            Section {
            } footer: {
                Text("Payment goes through your Apple account. Premium renews automatically until you cancel it in Apple, at least 24 hours before the end of the period.")
            }
        }
        .nightList()
        .navigationTitle("Membership")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) { PaywallView(context: .settings) }
    }

    // MARK: Plan text per membership state

    private var planName: String {
        switch app.membership {
        case .freeDays: "Free days"
        case .freeDaysOver: "Free days ended"
        case .premium, .cancelled, .billingRetry: "Tsukimate Premium"
        case .expired: "Premium ended"
        case .refunded: "Premium refunded"
        }
    }

    private var planIcon: String {
        switch app.membership {
        case .premium, .cancelled, .billingRetry: "sparkles"
        default: "moon.stars.fill"
        }
    }

    private var planDetail: String {
        switch app.membership {
        case .freeDays(let left): "\(left) free days left. Then Premium from $9.99 a month. No card needed now."
        case .freeDaysOver: "Your 14 free days have ended. Your memories are kept."
        case .premium(let d): "Renews on \(long(d)). Up to 200 messages a day, memory and follow-ups."
        case .cancelled(let d): "Premium ends on \(long(d)). You won't be charged again. Your memories are kept."
        case .billingRetry: "Apple couldn't renew your plan. Update your payment method in Apple to keep Premium."
        case .expired: "Your Premium plan ended. Your memories are kept."
        case .refunded: "Apple refunded your last payment, so Premium is off. Your memories are kept."
        }
    }

    private var status: (text: String, tint: Color)? {
        switch app.membership {
        case .premium: ("ACTIVE", RowTint.teal)
        case .cancelled: ("CANCELLED", RowTint.grey)
        case .billingRetry: ("BILLING PROBLEM", RowTint.red)
        default: nil
        }
    }

    private var showsPlansButton: Bool {
        switch app.membership {
        case .premium, .cancelled, .billingRetry: false
        default: true
        }
    }

    private func long(_ d: Date) -> String { d.formatted(.dateTime.day().month(.wide).year()) }

    // MARK: Restore

    @ViewBuilder private var restoreFooter: some View {
        switch restore {
        case .idle: Text("Bought Premium on another phone? Restore it here.")
        case .restoring: Text("Checking your Apple purchases…")
        case .restored: Label("Premium restored. Your memories are kept.", systemImage: "checkmark.circle.fill").foregroundStyle(RowTint.teal)
        case .nothingToRestore: Label("No Premium purchase found for this Apple account.", systemImage: "info.circle")
        case .failed: Label("Couldn't reach the App Store. Try again.", systemImage: "exclamationmark.triangle.fill").foregroundStyle(Theme.danger)
        }
    }

    private func runRestore() async {
        restore = .restoring
        // shortcut: fake StoreKit restore; real build calls AppStore.sync() then /v1/billing/sync.
        try? await Task.sleep(for: .seconds(1.5))
        restore = app.isPremium ? .restored : .nothingToRestore
    }
}
