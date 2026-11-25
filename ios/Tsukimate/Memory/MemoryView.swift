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

    private var list: some View {
        let s = MemoryText.sections(app.memories)
        return List {
            if app.isBasic { basicBanner } else {
                Section {
                    Text("Everything Yuki remembers about you. Edit or forget anything.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init(top: 0, leading: 20, bottom: 4, trailing: 20))
            }
            if !s.upcoming.isEmpty {
                Section("Upcoming") { ForEach(s.upcoming) { row($0) } }.nightRow()
            }
            Section {
                ForEach(s.aboutYou) { row($0) }
            } header: {
                if !s.aboutYou.isEmpty { Text("About you") }
            } footer: {
                if app.isBasic {
                    Text("Yuki forgets these when this session ends.")
                        .frame(maxWidth: .infinity).multilineTextAlignment(.center).padding(.top, 8)
                }
            }
            .nightRow()
        }
        .nightList()
    }

    private func row(_ m: Memory) -> some View {
        MemoryRow(memory: m, onOpen: { editing = m }, onForget: { forgetting = m },
                  onTurnOn: turnOnNotifications, onPremium: { showPaywall = true })
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button("Forget", systemImage: "trash", role: .destructive) { forgetting = m }
            }
            .confirmationDialog("Forget “\(m.text)”?", isPresented: forgetBinding(m), titleVisibility: .visible) {
                Button("Forget", role: .destructive) { app.memories.removeAll { $0.id == m.id } }
            } message: {
                Text(MemoryText.forgetMessage(m))
            }
    }

    private func forgetBinding(_ m: Memory) -> Binding<Bool> {
        Binding(get: { forgetting?.id == m.id }, set: { if !$0 { forgetting = nil } })
    }

    private func turnOnNotifications() {
        // shortcut: fake permission state; real build asks UNUserNotificationCenter when not yet determined.
        if app.notificationPermission == .denied { UIApplication.shared.open(Links.iosSettings) }
        else { app.notificationPermission = .allowed }
    }

    private var basicBanner: some View {
        Section {
            HStack(alignment: .top, spacing: 14) {
                IconTile(systemName: "moon.zzz.fill", tint: RowTint.grey)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Basic mode keeps nothing long-term").font(Theme.headline)
                    Text("Yuki remembers this session only. Memory and follow-ups need Companion mode.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                    Button("Why, and how to turn on memory") { showBasic = true }
                        .buttonStyle(.textLink)
                }
            }
            .padding(.vertical, 6)
        }
        .listRowBackground(Theme.indigo.opacity(0.7))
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

/// One memory: plan rows show a date tile and the follow-up status; the rest show a kind icon.
struct MemoryRow: View {
    let memory: Memory
    var onOpen: () -> Void
    var onForget: () -> Void
    var onTurnOn: () -> Void
    var onPremium: () -> Void
    @ScaledMetric(relativeTo: .body) private var tile: CGFloat = 46
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            mainLine
            statusLine
        }
        .accessibilityActions {
            Button("Forget", action: onForget)
            if memory.followup == .notificationsOff { Button("Turn on notifications", action: onTurnOn) }
            if memory.followup == .needsPremium { Button("See Premium", action: onPremium) }
        }
    }

    private var mainLine: some View {
        HStack(spacing: 12) {
            Button(action: onOpen) {
                HStack(spacing: 14) {
                    leading
                    VStack(alignment: .leading, spacing: 3) {
                        Text(memory.text).font(.body.weight(.medium)).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let date = memory.planDate {
                            Text(date.formatted(date: .omitted, time: .shortened)).font(.subheadline).foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityText)
            .accessibilityHint("Edit")

            Menu {
                Button("Edit", systemImage: "pencil", action: onOpen)
                Button("Forget", systemImage: "trash", role: .destructive, action: onForget)
            } label: {
                Image(systemName: "ellipsis").font(.body.weight(.semibold)).foregroundStyle(Theme.textTertiary)
                    .frame(width: 44, height: 44).contentShape(.rect)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("More for \(memory.text)")
        }
        .padding(.vertical, 2)
        .alignmentGuide(.listRowSeparatorLeading) { _ in tile + 14 }
    }

    @ViewBuilder private var leading: some View {
        if let date = memory.planDate {
            VStack(spacing: 0) {
                Text(date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .font(.caption2.weight(.bold)).foregroundStyle(Theme.moon)
                Text(date.formatted(.dateTime.day())).font(.system(.title3, design: .rounded, weight: .bold))
            }
            .frame(width: tile, height: tile * 1.05)
            .background(Theme.indigo, in: .rect(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.nightLine))
            .accessibilityHidden(true)
        } else {
            let tint: Color = switch memory.kind {
            case .person: RowTint.pink
            case .like: RowTint.red
            default: RowTint.teal
            }
            IconTile(systemName: memory.icon.name, tint: tint)
                .frame(width: tile)
        }
    }

    /// Follow-up status under a plan; actionable statuses carry their own 44 pt button.
    @ViewBuilder private var statusLine: some View {
        if let text = MemoryText.followup(memory.followup) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 6))
            layout {
                Label { Text(text) } icon: { Image(systemName: statusIcon) }
                    .labelStyle(StatusLabelStyle())
                    .fixedSize(horizontal: false, vertical: true)
                    .font(.footnote.weight(.medium))
                switch memory.followup {
                case .notificationsOff: action("Turn on", onTurnOn)
                case .needsPremium: action("See plans", onPremium)
                default: EmptyView()
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            }
            .foregroundStyle(statusColor)
            .padding(.leading, tile + 14)
            .frame(minHeight: 28)
            .accessibilityElement(children: .contain)
        }
    }

    private func action(_ title: String, _ run: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            if !typeSize.isAccessibilitySize { Text("·").accessibilityHidden(true) }
            Button(title, action: run).font(.footnote.weight(.semibold)).buttonStyle(.borderless)
                .foregroundStyle(Theme.lilac).contentShape(.rect.inset(by: -10))
        }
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
        case .notificationsOff, .needsPremium: Theme.moon
        default: Theme.textSecondary
        }
    }

    private var accessibilityText: String {
        var parts = [memory.text]
        if let d = memory.planDate { parts.append(d.formatted(.dateTime.weekday(.wide).month().day().hour().minute())) }
        else { parts.insert(memory.icon.label, at: 0) }
        if let s = MemoryText.followup(memory.followup) { parts.append(s) }
        return parts.joined(separator: ", ")
    }
}

private struct StatusLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) { configuration.icon; configuration.title }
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
