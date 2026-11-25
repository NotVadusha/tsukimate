import SwiftUI

/// S1 Settings (spec §6): membership header card, then the setting areas and the legal links.
struct SettingsView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section {
                if app.membership == .billingRetry {
                    // the fix lives in Apple, so skip the extra step through S2
                    Link(destination: Links.manageSubscription) {
                        HStack {
                            MembershipHeader(membership: app.membership)
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold))
                                .foregroundStyle(Theme.textTertiary).accessibilityHidden(true)
                        }
                    }
                        .accessibilityHint("Opens your Apple subscriptions")
                } else {
                    NavigationLink { MembershipView() } label: { MembershipHeader(membership: app.membership) }
                }
            }
            .listRowBackground(MembershipHeader.background(app.membership))

            Section {
                NavigationLink { MembershipView() } label: { SettingsRow(title: "Membership", icon: "moon.stars.fill", tint: RowTint.moon) }
                NavigationLink { NotificationsView() } label: {
                    SettingsRow(title: "Notifications", icon: "bell.fill", tint: RowTint.red, value: notificationsValue)
                }
                NavigationLink { PrivacyView() } label: { SettingsRow(title: "Privacy & data", icon: "hand.raised.fill", tint: RowTint.blue) }
                NavigationLink { HelpSafetyView() } label: { SettingsRow(title: "Help & safety", icon: "heart.text.square.fill", tint: RowTint.pink) }
            }
            .nightRow()

            Section {
                LinkRow(title: "Terms", icon: "doc.text.fill", tint: RowTint.grey, url: Links.terms)
                LinkRow(title: "Privacy Policy", icon: "lock.doc.fill", tint: RowTint.grey, url: Links.privacy)
                LinkRow(title: "Contact", icon: "envelope.fill", tint: RowTint.teal, url: Links.contact)
            } footer: {
                VStack(spacing: 4) {
                    Image(systemName: "moon.fill").foregroundStyle(Theme.moon.opacity(0.7)).accessibilityHidden(true)
                    Text("Tsukimate \(Self.version)")
                    Text("Yuki is an AI and can be wrong.")
                }
                .font(.footnote)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
            }
            .nightRow()
        }
        .nightList()
        .navigationTitle("Settings")
        .closeButton(dismiss)
    }

    private var notificationsValue: String {
        if app.notificationPermission == .denied { return "Off in iOS" }
        return app.followupsOn ? "On" : "Off"
    }

    static var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
    }
}

/// S1 header card: "Free days · 9 left" / "Premium · renews 2 Apr" / "Premium · ends 2 Apr" / "Billing problem · update in Apple".
struct MembershipHeader: View {
    let membership: AppState.Membership

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2.weight(.semibold))
                .foregroundStyle(problem ? Theme.danger : Theme.moon)
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.08), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.headline).foregroundStyle(Theme.textPrimary)
                Text(subtitle).font(.subheadline).foregroundStyle(problem ? Theme.danger : Theme.textSecondary)
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }

    private var problem: Bool { membership == .billingRetry }

    private var icon: String {
        switch membership {
        case .freeDays: "moon.stars.fill"
        case .premium, .cancelled: "sparkles"
        case .billingRetry: "exclamationmark.triangle.fill"
        case .freeDaysOver, .expired, .refunded: "moon"
        }
    }

    var title: String {
        switch membership {
        case .freeDays(let left): "Free days · \(left) left"
        case .freeDaysOver: "Free days ended"
        case .premium(let d): "Premium · renews \(MembershipHeader.short(d))"
        case .cancelled(let d): "Premium · ends \(MembershipHeader.short(d))"
        case .billingRetry: "Billing problem"
        case .expired: "Premium ended"
        case .refunded: "Premium refunded"
        }
    }

    private var subtitle: String {
        switch membership {
        case .freeDays: "Then Premium\(Price.fromMonthly)"
        case .premium: "Memory, follow-ups, up to 200 messages a day"
        case .cancelled: "You won't be charged again"
        case .billingRetry: "Update your payment in Apple"
        case .freeDaysOver, .expired, .refunded: "See Premium plans"
        }
    }

    static func short(_ d: Date) -> String { d.formatted(.dateTime.day().month(.wide)) }

    static func background(_ m: AppState.Membership) -> some View {
        LinearGradient(colors: m == .billingRetry ? [Theme.danger.opacity(0.22), Theme.nightRaised]
                                                  : [Theme.indigo, Theme.violet.opacity(0.55)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
