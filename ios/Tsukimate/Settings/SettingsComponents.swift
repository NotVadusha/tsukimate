import SwiftUI

/// SF Symbol in a tinted rounded square, the leading icon of every Memory and Settings row.
struct IconTile: View {
    let systemName: String
    var tint: Color = Theme.violet
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 30

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: side * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: side, height: side)
            .background(LinearGradient(colors: [tint, tint.opacity(0.75)], startPoint: .top, endPoint: .bottom),
                        in: .rect(cornerRadius: side * 0.27))
            .accessibilityHidden(true)
    }
}

/// Standard row label: icon tile, title, optional trailing value.
struct SettingsRow: View {
    let title: String
    let icon: String
    var tint: Color = Theme.violet
    var value: String? = nil

    var body: some View {
        LabeledContent {
            if let value { Text(value).foregroundStyle(Theme.textSecondary) }
        } label: {
            Label { Text(title).foregroundStyle(Theme.textPrimary) } icon: { IconTile(systemName: icon, tint: tint) }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }
}

/// Row that opens an outside link (Terms, mail, Apple subscriptions).
struct LinkRow: View {
    let title: String
    let icon: String
    var tint: Color = Theme.violet
    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack {
                SettingsRow(title: title, icon: icon, tint: tint)
                Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textTertiary)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityHint("Opens outside Tsukimate")
    }
}

/// Row tints, one per area, so each section reads at a glance.
enum RowTint {
    static let moon = Theme.moon
    static let violet = Theme.violet
    static let blue = Color(red: 0.33, green: 0.55, blue: 0.95)
    static let teal = Color(red: 0.20, green: 0.68, blue: 0.66)
    static let pink = Color(red: 0.93, green: 0.42, blue: 0.62)
    static let red = Color(red: 0.92, green: 0.33, blue: 0.36)
    static let grey = Color(red: 0.45, green: 0.45, blue: 0.56)
}

extension View {
    /// insetGrouped List on the night background instead of system grey.
    func nightList() -> some View {
        self.listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(NightBackground())
            .tint(Theme.lilac)
    }

    func nightRow() -> some View { listRowBackground(Theme.nightRaised) }

    /// Close button for a screen that is the root of a sheet.
    func closeButton(_ dismiss: DismissAction) -> some View {
        toolbar { ToolbarItem(placement: .topBarTrailing) { Button(role: .close) { dismiss() } } }
    }
}

/// Prices formatted from a Decimal in the current locale's currency, the same way PaywallView does.
/// shortcut: fixed Decimal amounts until StoreKit products are loaded; then use Product.displayPrice.
enum Price {
    static let monthly = Decimal(string: "9.99")!
    static var currencyCode: String { Locale.current.currency?.identifier ?? "USD" }
    static func format(_ amount: Decimal) -> String { amount.formatted(.currency(code: currencyCode)) }
    /// " from 9,99 US$ a month", appended to "Then Premium".
    static var fromMonthly: String { " from \(format(monthly)) a month" }
}

enum Links {
    static let terms = URL(string: "https://tsukimate.app/terms")!
    static let privacy = URL(string: "https://tsukimate.app/privacy")!
    static let safety = URL(string: "https://tsukimate.app/safety")!
    static let contact = URL(string: "mailto:support@tsukimate.app")!
    static let report = URL(string: "mailto:support@tsukimate.app?subject=Report%20a%20problem")!
    static let dataRequest = URL(string: "mailto:privacy@tsukimate.app?subject=Request%20my%20data")!
    static let manageSubscription = URL(string: "https://apps.apple.com/account/subscriptions")!
    static let iosSettings = URL(string: UIApplication.openSettingsURLString)!
}
