import SwiftUI

/// M1 Memory: everything Yuki remembers, fully editable (spec §5, principle 4).
struct MemoryView: View {
    enum Phase { case loading, loaded, failed }

    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase
    @State private var editing: Memory?
    @State private var forgetting: Memory?
    @State private var showPaywall = false
    @State private var showBasic = false

    init(phase: Phase = .loaded) { _phase = State(initialValue: phase) }

    var body: some View {
        content
            .navigationTitle("Memory")
            .closeButton(dismiss)
            .navigationDestination(item: $editing) { MemoryEditView(memory: $0) }
            .sheet(isPresented: $showPaywall) { PaywallView(context: .settings) }
            .navigationDestination(isPresented: $showBasic) { BasicModeExplainer() }
            .animation(.default, value: app.memories)
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .loading: skeleton
        case .failed: failed
        case .loaded where app.memories.isEmpty && !app.isBasic: empty
        case .loaded: list
        }
    }

    // MARK: Loaded

    /// One gutter for title, subtitle, section labels and cards, so everything lines up with the large title.
    private let gutter: CGFloat = 16

    private var list: some View {
        let s = MemoryText.sections(app.memories)
        let groups = MemoryText.groups(s.aboutYou)
        return ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                if app.isBasic { basicBanner } else {
                    Text("Everything Yuki remembers about you. Tap to edit, hold to forget.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                }
                if !s.upcoming.isEmpty {
                    section("Upcoming", icon: "calendar", tint: Theme.moon, outlined: true) {
                        ForEach(Array(s.upcoming.enumerated()), id: \.element.id) { i, m in
                            if i > 0 { divider(inset: 66 + 2) }
                            PlanRow(memory: m, onTurnOn: turnOnNotifications, onPremium: { showPaywall = true })
                                .modifier(MemoryActions(memory: m, edit: { editing = m }, forget: { forgetting = m }))
                        }
                    }
                }
                ForEach(groups, id: \.title) { g in
                    section(g.title, icon: g.icon, tint: g.tint) {
                        ForEach(Array(g.items.enumerated()), id: \.element.id) { i, m in
                            if i > 0 { divider(inset: 16) }
                            FactRow(memory: m)
                                .modifier(MemoryActions(memory: m, edit: { editing = m }, forget: { forgetting = m }))
                        }
                    }
                }
                if app.isBasic {
                    Text("Yuki forgets these when this session ends.")
                        .font(.footnote).foregroundStyle(Theme.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, gutter)
            .padding(.bottom, 32)
        }
        .background(NightBackground())
        .confirmationDialog(forgetting.map { "Forget “\($0.text)”?" } ?? "", isPresented: forgetShown, titleVisibility: .visible, presenting: forgetting) { m in
            Button("Forget", role: .destructive) { app.memories.removeAll { $0.id == m.id } }
        } message: { m in
            Text(MemoryText.forgetMessage(m))
        }
    }

    private var forgetShown: Binding<Bool> {
        Binding(get: { forgetting != nil }, set: { if !$0 { forgetting = nil } })
    }

    /// Section label (fixed 18 pt icon slot so every label's text starts on the same edge) + a card.
    /// Plans get an outlined card; facts a softer, borderless one so single rows never look like text fields.
    private func section<Content: View>(_ title: String, icon: String, tint: Color = Theme.lilac, outlined: Bool = false, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.caption.weight(.bold)).foregroundStyle(tint).frame(width: 18)
                Text(title).font(Theme.headline).foregroundStyle(Theme.textPrimary)
            }
            .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) { content() }
                .background(outlined ? Theme.nightRaised : Theme.nightRaised.opacity(0.6), in: .rect(cornerRadius: Theme.cardRadius))
                .overlay { if outlined { RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.nightLine) } }
        }
    }

    private func divider(inset: CGFloat) -> some View {
        Rectangle().fill(Theme.nightLine).frame(height: 0.5).padding(.leading, inset)
    }

    private func turnOnNotifications() {
        // shortcut: fake permission state; real build asks UNUserNotificationCenter when not yet determined.
        if app.notificationPermission == .denied { UIApplication.shared.open(Links.iosSettings) }
        else { app.notificationPermission = .allowed }
    }

    private var basicBanner: some View {
        // icon sits on the title line, the text runs full width under it: no empty column below the icon
        VStack(alignment: .leading, spacing: 6) {
            Label {
                Text("Basic mode keeps nothing long-term").font(Theme.headline)
            } icon: {
                Image(systemName: "moon.zzz.fill").foregroundStyle(Theme.moon)
            }
            Text("Yuki remembers this session only. Memory and follow-ups need Companion mode.")
                .font(.subheadline).foregroundStyle(Theme.textSecondary)
            Button("Why, and how to turn on memory") { showBasic = true }
                .buttonStyle(.textLink)
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.indigo.opacity(0.7), in: .rect(cornerRadius: 20))
    }

    // MARK: Other phases

    private var empty: some View {
        StateMessage(icon: "moon.stars", title: "Nothing yet",
                     message: "Tell Yuki about your week and it shows up here. You can edit or forget anything she remembers.") {
            Button("Talk to Yuki") { dismiss() }.buttonStyle(.primary).frame(maxWidth: 220)
        }
    }

    private var failed: some View {
        StateMessage(icon: "wifi.exclamationmark", title: "Couldn't load your memories",
                     message: "Check your connection and try again.", tint: Theme.moon) {
            Button("Retry") { Task { await reload() } }.buttonStyle(.primary).frame(maxWidth: 220)
        }
    }

    private var skeleton: some View {
        List {
            Section("Upcoming") { ForEach(0..<3, id: \.self) { _ in SkeletonRow() } }.nightRow()
            Section("About you") { ForEach(0..<3, id: \.self) { _ in SkeletonRow() } }.nightRow()
        }
        .nightList()
        .redacted(reason: .placeholder)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading memories")
    }

    private func reload() async {
        phase = .loading
        try? await Task.sleep(for: .seconds(1))
        phase = .loaded
    }
}

/// Tap = edit, long-press = Edit / Forget, plus VoiceOver actions. No per-row ⋯ (it repeated on every row).
private struct MemoryActions: ViewModifier {
    let memory: Memory
    let edit: () -> Void
    let forget: () -> Void
    func body(content: Content) -> some View {
        Button(action: edit) { content.contentShape(.rect) }
            .buttonStyle(RowPressStyle())
            .contextMenu {
                Button("Edit", systemImage: "pencil", action: edit)
                Button("Forget", systemImage: "trash", role: .destructive, action: forget)
            }
            .accessibilityHint("Edit")
            .accessibilityAction(named: "Forget", forget)
    }
}

private struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.background(configuration.isPressed ? Color.white.opacity(0.06) : .clear)
    }
}

/// Upcoming plan: compact date chip, title, and one line with time + follow-up status.
struct PlanRow: View {
    let memory: Memory
    var onTurnOn: () -> Void = {}
    var onPremium: () -> Void = {}
    @ScaledMetric(relativeTo: .body) private var chip: CGFloat = 38

    var body: some View {
        HStack(spacing: 12) {
            if let date = memory.planDate {
                // plain calendar typography, no tile: the date is content, not a decoration
                VStack(spacing: 0) {
                    Text(date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                        .font(.system(.caption2, design: .rounded, weight: .bold)).foregroundStyle(Theme.moon)
                    Text(date.formatted(.dateTime.day())).font(.system(.title3, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                }
                .frame(width: chip)
                .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(memory.text).font(.body.weight(.medium)).foregroundStyle(Theme.textPrimary).lineLimit(2)
                subline
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            switch memory.followup {
            case .notificationsOff: pill("Turn on", onTurnOn)
            case .needsPremium: pill("See plans", onPremium)
            default: EmptyView()
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 11)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private var subline: some View {
        HStack(spacing: 5) {
            if let d = memory.planDate {
                Text(d.formatted(date: .omitted, time: .shortened)).foregroundStyle(Theme.textSecondary)
            }
            if let status = shortStatus {
                Text("·").foregroundStyle(Theme.textTertiary)
                Image(systemName: statusIcon).font(.caption2.weight(.semibold))
                Text(status)
            }
        }
        .font(.footnote)
        .foregroundStyle(statusColor)
        .lineLimit(1)
    }

    /// Short form for the row ("asks Fri 19:00"); the full sentence stays in VoiceOver and M2.
    private var shortStatus: String? {
        switch memory.followup {
        case .scheduled(let d): "Yuki asks \(MemoryText.when(d))"
        case .notificationsOff: "notifications off"
        case .needsPremium: "needs Premium"
        case .followupsOff: "no follow-up"
        case .none: nil
        }
    }

    private func pill(_ title: String, _ run: @escaping () -> Void) -> some View {
        Button(title, action: run)
            .font(.footnote.weight(.semibold)).foregroundStyle(Theme.moon)
            .padding(.horizontal, 12).frame(minHeight: 30)
            .background(Theme.moon.opacity(0.16), in: .capsule)
            .contentShape(.rect.inset(by: -8))
            .buttonStyle(.plain)
    }

    private var statusIcon: String {
        switch memory.followup {
        case .scheduled: "bell.fill"
        case .notificationsOff: "bell.slash.fill"
        case .needsPremium: "lock.fill"
        default: "bell.slash"
        }
    }

    private var statusColor: Color {
        switch memory.followup {
        case .scheduled: Theme.lilac
        default: Theme.textSecondary
        }
    }

    private var accessibilityText: String {
        var parts = [memory.text]
        if let d = memory.planDate { parts.append(d.formatted(.dateTime.weekday(.wide).month().day().hour().minute())) }
        if let s = MemoryText.followup(memory.followup) { parts.append(s) }
        return parts.joined(separator: ", ")
    }
}

/// A fact about you: one clean line, the group header carries the icon.
struct FactRow: View {
    let memory: Memory
    var body: some View {
        Text(memory.text)
            .font(.body).foregroundStyle(Theme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .accessibilityLabel("\(memory.icon.label), \(memory.text)")
    }
}

private struct SkeletonRow: View {
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12).fill(Theme.nightLine).frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 6) {
                Text("Placeholder memory title")
                Text("Thu 7 PM").font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Centered icon + title + message (+ action) for empty and failed states.
struct StateMessage<Actions: View>: View {
    let icon: String
    let title: String
    let message: String
    var tint: Color = Theme.lilac
    @ViewBuilder var actions: Actions

    var body: some View {
        ZStack {
            NightBackground()
            ScrollView {
                VStack(spacing: 14) {
                    IconBadge(systemName: icon, tint: tint)
                    Text(title).font(Theme.title).multilineTextAlignment(.center)
                    Text(message).font(.body).foregroundStyle(Theme.textSecondary).multilineTextAlignment(.center)
                    actions.padding(.top, 8)
                }
                .padding(.horizontal, 32)
                .frame(maxWidth: .infinity)
                .padding(.top, 120)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .foregroundStyle(Theme.textPrimary)
    }
}

extension StateMessage where Actions == EmptyView {
    init(icon: String, title: String, message: String, tint: Color = Theme.lilac) {
        self.init(icon: icon, title: title, message: message, tint: tint) { EmptyView() }
    }
}
