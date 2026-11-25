import SwiftUI

enum PaywallContext: Hashable { case settings, freeDaysOver, dailyLimit }

enum Legal {
    static let terms = URL(string: "https://tsukimate.app/terms")!
    static let privacy = URL(string: "https://tsukimate.app/privacy")!
    static let safety = URL(string: "https://tsukimate.app/safety")!
    static let support = URL(string: "mailto:support@tsukimate.app")!
    static let deleteRequest = URL(string: "mailto:support@tsukimate.app?subject=Delete%20my%20data")!
}

/// P1 Tsukimate Premium. No countdown, no guilt; App Store 3.1.2 items (price + period, auto-renew, Terms, Privacy, Restore).
struct PaywallView: View {
    var context: PaywallContext
    /// Overrides the app's mode for previews and screenshots.
    var basicOverride: Bool? = nil
    var service = FakePurchaseService()

    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var selected = Plan.yearly
    @State private var flow: PurchaseFlow?
    @State private var showBasicWhy = false

    private let plans = [Plan.yearly, Plan.monthly]
    private let heroHeight: CGFloat = 200
    private var isBasic: Bool { basicOverride ?? app.isBasic }
    private var saving: Int { Plan.yearly.savingPercent(against: .monthly) }

    var body: some View {
        ZStack(alignment: .top) {
            NightBackground()
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        hero
                        VStack(alignment: .leading, spacing: 20) {
                            header
                            benefits
                            planList
                            smallPrint
                        }
                        .padding(.horizontal, Theme.gutter)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.visible)
                .contentMargins(.bottom, 16, for: .scrollContent)
                .ignoresSafeArea(.container, edges: .top)
                actions
            }
            topBar
        }
        .foregroundStyle(Theme.textPrimary)
        .sheet(isPresented: $showBasicWhy) {
            NavigationStack {
                BasicModeExplainer()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button(role: .close) { showBasicWhy = false } }
                    }
            }
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: statusShown) {
            PurchaseStatusView(
                state: flow?.state ?? .idle,
                isBasic: isBasic,
                onRetry: { Task { await flow?.activate() } },
                onClose: closeStatus
            )
        }
        .onChange(of: flow?.state) { _, new in
            if new == .done || new == .restored { app.membership = .premium(renews: selected.renewalDate()) }
        }
    }

    private var topBar: some View {
        HStack {
            HelpNowLink(iconOnly: true)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.body.weight(.semibold)).frame(width: 44, height: 44)
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Close")
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.top, 8)
    }

    // MARK: Hero

    /// A wave says "hi"; on a limit screen a quiet sitting pose fits better.
    private var calm: Bool { context != .settings }

    private var hero: some View {
        ZStack(alignment: .bottom) {
            Image("room-night").resizable().scaledToFill()
                .frame(height: heroHeight + 60, alignment: .top)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(Theme.night.opacity(0.25))
            Image(calm ? "pose-calm" : "pose-wave").resizable().interpolation(.high).scaledToFit()
                .frame(height: calm ? 290 : 280)
                .offset(y: calm ? -20 : 95)
        }
        .frame(height: heroHeight + 60, alignment: .bottom)
        .clipped()
        .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.6), .init(color: .clear, location: 1)],
                             startPoint: .top, endPoint: .bottom))
        .padding(.bottom, -60 + 8)
        .accessibilityHidden(true)
    }

    // MARK: Header and benefits

    private var title: String {
        switch context {
        case .settings: String(localized: "Tsukimate Premium")
        case .freeDaysOver: String(localized: "Your 14 free days have ended")
        case .dailyLimit: String(localized: "Daily limit reached")
        }
    }

    private var subtitle: String {
        switch context {
        case .settings: String(localized: "More time with Yuki, and a friend who remembers your week.")
        case .freeDaysOver: String(localized: "Everything Yuki remembers is kept. Choose a plan to keep talking.")
        case .dailyLimit: String(localized: "You've sent today's \(app.dailyCap) messages. Your limit resets at midnight, or Premium lets you send up to 200 a day.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Theme.display(30)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle).font(.body).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 10) {
            BenefitRow(icon: "bubble.left.and.bubble.right.fill", title: "Up to 200 messages a day")
            if isBasic {
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill").foregroundStyle(Theme.lilac).font(.title3)
                        .accessibilityHidden(true)
                    Text("Memory and follow-ups need Companion mode").font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Button("Why?") { showBasicWhy = true }.buttonStyle(.textLink)
                        .accessibilityLabel("Why is this device in Basic mode?")
                }
                .padding(.leading, 14).padding(.trailing, 10)
                .background(Theme.lilac.opacity(0.10), in: .rect(cornerRadius: 16))
            } else {
                BenefitRow(icon: "moon.stars.fill", title: "Memory of your plans and people")
                BenefitRow(icon: "bell.badge.fill", title: "Follow-ups after the big days")
            }
        }
    }

    // MARK: Plans

    private var planList: some View {
        VStack(spacing: 10) {
            ForEach(plans) { plan in
                PlanCard(plan: plan, selected: plan == selected, saving: plan.period == .year ? saving : 0) {
                    withAnimation(.snappy(duration: 0.2)) { selected = plan }
                }
            }
        }
    }

    private var smallPrint: some View {
        Text("Yearly is \(Plan.yearly.priceText) a year. Monthly is \(Plan.monthly.priceText) a month. Payment is charged to your Apple Account when you confirm. Your subscription renews automatically at the same price unless you cancel at least 24 hours before the current period ends. Cancel any time in your Apple Account settings.")
            .font(.footnote)
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Actions (pinned)

    private var actions: some View {
        VStack(spacing: 0) {
            Text("Renews at \(selected.pricePerPeriod) until you cancel. Cancel any time in Settings.")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10).padding(.bottom, 8)

            Button { start { await $0.buy(selected) } } label: {
                Text("Subscribe for \(selected.pricePerPeriod)").multilineTextAlignment(.center).padding(.horizontal, 16)
            }
            .buttonStyle(.primary)

            HStack(spacing: 0) {
                Button("Restore") { start { await $0.restore() } }.frame(maxWidth: .infinity)
                    .accessibilityLabel("Restore purchases")
                Button("Terms of Use") { openURL(Legal.terms) }.frame(maxWidth: .infinity)
                Button("Privacy") { openURL(Legal.privacy) }.frame(maxWidth: .infinity)
            }
            .buttonStyle(.textLink)
            .padding(.top, 2)
        }
        .padding(.horizontal, Theme.gutter)
        .background {
            Theme.night.opacity(0.92)
                .overlay(alignment: .top) { Rectangle().fill(Theme.nightLine).frame(height: 1) }
                .ignoresSafeArea()
        }
    }

    private func start(_ work: @escaping @MainActor (PurchaseFlow) async -> Void) {
        let f = PurchaseFlow(service: service)
        flow = f
        Task { await work(f) }
    }

    private var statusShown: Binding<Bool> {
        Binding(get: { flow?.state.showsStatus ?? false }, set: { if !$0 { flow?.reset() } })
    }

    private func closeStatus() {
        let state = flow?.state
        flow?.reset()
        // shortcut: after a failed activation Home should retry in the background and show a banner; not built yet.
        if [.done, .restored, .waitingForApproval, .activationFailed].contains(state) { dismiss() }
    }
}

private struct BenefitRow: View {
    let icon: String
    let title: LocalizedStringKey
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.moon)
                .frame(width: 36, height: 36)
                .background(Theme.violet.opacity(0.22), in: .rect(cornerRadius: 11))
                .accessibilityHidden(true)
            Text(title).font(Theme.headline).fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct PlanCard: View {
    let plan: Plan
    let selected: Bool
    let saving: Int
    let action: () -> Void

    private var detail: String {
        plan.period == .year
            ? String(localized: "\(plan.monthlyEquivalentText) per month, billed yearly")
            : String(localized: "Cancel any time")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(selected ? Theme.moon : Theme.textTertiary)
                // Price moves under the name when a long localized price or large text does not fit on one row.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        nameAndDetail
                        Spacer(minLength: 8)
                        price(alignment: .trailing)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        nameAndDetail
                        price(alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Theme.violet.opacity(0.22) : Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius)
                .strokeBorder(selected ? Theme.moon : Theme.nightLine, lineWidth: selected ? 2 : 1))
            .contentShape(.rect(cornerRadius: Theme.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var nameAndDetail: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Text(plan.name).font(Theme.headline)
                if saving > 0 {
                    Text("Save \(saving)%").font(.caption.weight(.bold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(Theme.moon, in: .rect(cornerRadius: 6))
                }
            }
            Text(detail).font(.subheadline).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                // Zero ideal width: the detail wraps and never forces ViewThatFits into the stacked layout.
                .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
    }

    private func price(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(plan.priceText).font(.system(.title3, design: .rounded, weight: .bold))
                .lineLimit(1).minimumScaleFactor(0.8)
            Text(plan.perPeriod).font(.footnote).foregroundStyle(Theme.textSecondary)
        }
        .fixedSize()
    }

    private var accessibilityText: String {
        var parts = ["\(plan.name), \(plan.priceText) \(plan.perPeriod)"]
        if plan.period == .year { parts.append(String(localized: "\(plan.monthlyEquivalentText) per month")) }
        if saving > 0 { parts.append(String(localized: "save \(saving) percent")) }
        return parts.joined(separator: ", ")
    }
}
