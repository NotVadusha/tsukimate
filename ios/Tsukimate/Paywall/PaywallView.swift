import SwiftUI

enum PaywallContext: Hashable { case settings, freeDaysOver, dailyLimit }

enum Legal {
    static let terms = URL(string: "https://tsukimate.app/terms")!
    static let privacy = URL(string: "https://tsukimate.app/privacy")!
    static let safety = URL(string: "https://tsukimate.app/safety")!
    static let support = URL(string: "mailto:support@tsukimate.app")!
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
    private var isBasic: Bool { basicOverride ?? app.isBasic }
    private var saving: Int { Plan.yearly.savingPercent(against: .monthly) }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NightBackground()
            VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero
                    VStack(alignment: .leading, spacing: 26) {
                        header
                        benefits
                        planList
                        smallPrint
                    }
                    .padding(.horizontal, Theme.gutter)
                    .padding(.bottom, 20)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(.container, edges: .top)
            actions
            }

            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.body.weight(.semibold)).frame(width: 44, height: 44)
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .padding(.trailing, Theme.gutter).padding(.top, 8)
            .accessibilityLabel("Close")
        }
        .foregroundStyle(Theme.textPrimary)
        .sheet(isPresented: $showBasicWhy) { BasicModeExplainer() }
        .fullScreenCover(isPresented: statusShown) {
            PurchaseStatusView(
                state: flow?.state ?? .idle,
                onRetry: { Task { await flow?.activate() } },
                onClose: closeStatus
            )
        }
        .onChange(of: flow?.state) { _, new in
            if new == .done { app.membership = .premium(renews: selected.renewalDate()) }
        }
    }

    // MARK: Hero

    private var hero: some View {
        ZStack(alignment: .bottom) {
            Image("room-night").resizable().scaledToFill()
                .frame(height: 260, alignment: .top)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(Theme.night.opacity(0.25))
            Image("pose-wave").resizable().interpolation(.high).scaledToFit()
                .frame(height: 340)
                .offset(y: 120)          // show her from the head to the waist
                .frame(height: 260, alignment: .bottom)
                .clipped()
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: Theme.night.opacity(0.85), location: 0.7), .init(color: Theme.night, location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 140)
        }
        .frame(height: 260)
        .accessibilityHidden(true)
    }

    // MARK: Header and benefits

    private var title: String {
        switch context {
        case .settings: "Tsukimate Premium"
        case .freeDaysOver: "Your 14 free days have ended"
        case .dailyLimit: "Daily limit reached"
        }
    }

    private var subtitle: String {
        switch context {
        case .settings: "More time with Yuki, and a friend who remembers your week."
        case .freeDaysOver: "Everything Yuki remembers is kept. Choose a plan to keep talking."
        case .dailyLimit: "You've sent today's \(app.dailyCap) messages. Your limit resets at midnight, or Premium lets you send up to 200 a day."
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.display(30)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle).font(.body).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, -18)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            BenefitRow(icon: "bubble.left.and.bubble.right.fill", title: "Up to 200 messages a day")
            if isBasic {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "info.circle.fill").foregroundStyle(Theme.lilac).font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Memory and follow-ups need Companion mode").font(.subheadline.weight(.semibold))
                        Text("This device is in Basic mode, so Premium adds more messages only.")
                            .font(.footnote).foregroundStyle(Theme.textSecondary)
                        Button("Why?") { showBasicWhy = true }.buttonStyle(.textLink)
                            .accessibilityLabel("Why is this device in Basic mode?")
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.lilac.opacity(0.10), in: .rect(cornerRadius: 16))
            } else {
                BenefitRow(icon: "moon.stars.fill", title: "Memory of your plans and people")
                BenefitRow(icon: "bell.badge.fill", title: "Follow-ups after the big days")
            }
        }
    }

    // MARK: Plans

    private var planList: some View {
        VStack(spacing: 12) {
            ForEach(plans) { plan in
                PlanCard(plan: plan, selected: plan == selected, saving: plan.period == .year ? saving : 0) {
                    withAnimation(.snappy(duration: 0.2)) { selected = plan }
                }
            }
        }
    }

    private var smallPrint: some View {
        Text("\(Plan.yearly.name) is \(Plan.yearly.priceText) a year. \(Plan.monthly.name) is \(Plan.monthly.priceText) a month. Payment is charged to your Apple Account when you confirm. Your subscription renews automatically at the same price unless you cancel at least 24 hours before the current period ends. Cancel any time in your Apple Account settings.")
            .font(.footnote)
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Actions (pinned)

    private var actions: some View {
        VStack(spacing: 4) {
            Button { start { await $0.buy(selected) } } label: {
                Text("Subscribe for \(selected.priceText)/\(selected.unit)").multilineTextAlignment(.center).padding(.horizontal, 16)
            }
            .buttonStyle(.primary)
            .accessibilityLabel("Subscribe for \(selected.priceText) per \(selected.unit)")
            .padding(.top, 12)

            HStack(spacing: 0) {
                Button("Restore") { start { await $0.activate() } }.frame(maxWidth: .infinity)
                    .accessibilityLabel("Restore purchases")
                Button("Terms") { openURL(Legal.terms) }.frame(maxWidth: .infinity)
                Button("Privacy") { openURL(Legal.privacy) }.frame(maxWidth: .infinity)
            }
            .buttonStyle(.textLink)
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.bottom, 4)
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
        if state == .done || state == .waitingForApproval { dismiss() }
    }
}

private struct BenefitRow: View {
    let icon: String
    let title: String
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.moon)
                .frame(width: 36, height: 36)
                .background(Theme.moon.opacity(0.14), in: .rect(cornerRadius: 11))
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
        plan.period == .year ? "\(plan.monthlyEquivalentText)/mo, billed yearly" : "Billed monthly"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(selected ? Theme.moon : Theme.textTertiary)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(plan.name).font(Theme.headline)
                        if saving > 0 {
                            Pill(text: "Save \(saving)%", tint: Theme.moon).foregroundStyle(Theme.ink)
                        }
                    }
                    Text(detail).font(.subheadline).foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.priceText).font(.system(.title3, design: .rounded, weight: .bold))
                    Text("per \(plan.unit)").font(.footnote).foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Theme.moon.opacity(0.10) : Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius)
                .strokeBorder(selected ? Theme.moon : Theme.nightLine, lineWidth: selected ? 2 : 1))
            .contentShape(.rect(cornerRadius: Theme.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var accessibilityText: String {
        var parts = ["\(plan.name), \(plan.priceText) per \(plan.unit)"]
        if plan.period == .year { parts.append("\(plan.monthlyEquivalentText) per month") }
        if saving > 0 { parts.append("save \(saving) percent") }
        return parts.joined(separator: ", ")
    }
}
