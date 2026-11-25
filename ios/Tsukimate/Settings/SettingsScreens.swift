import SwiftUI

// MARK: S3 Notifications

/// S3: follow-ups on/off, quiet hours, iOS permission state (spec §6).
struct NotificationsView: View {
    @Environment(AppState.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var app = app
        List {
            permissionSection

            Section {
                Toggle(isOn: $app.followupsOn) {
                    Label { Text("Follow-ups for your plans") } icon: { IconTile(systemName: "bell.badge.fill", tint: RowTint.red) }
                }
                .tint(Theme.violet)
                .frame(minHeight: 44)
            } footer: {
                Text(blocked ? "Allow notifications in iOS first." : "Yuki messages you after plans you tell her about. At most 2 a day.")
            }
            .nightRow()
            .disabled(blocked)
            .opacity(blocked ? 0.5 : 1)

            Section {
                DatePicker(selection: hour($app.quietStart), displayedComponents: .hourAndMinute) {
                    Label { Text("Starts") } icon: { IconTile(systemName: "moon.zzz.fill", tint: RowTint.violet) }
                }
                .frame(minHeight: 44)
                DatePicker(selection: hour($app.quietEnd), displayedComponents: .hourAndMinute) {
                    Label { Text("Ends") } icon: { IconTile(systemName: "sunrise.fill", tint: RowTint.moon) }
                }
                .frame(minHeight: 44)
            } header: {
                Text("Quiet hours")
            } footer: {
                Text("Yuki never messages between \(time(app.quietStart)) and \(time(app.quietEnd)).")
            }
            .nightRow()
            .disabled(blocked || !app.followupsOn)
            .opacity(blocked ? 0.5 : 1)
        }
        .nightList()
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        // shortcut: permission is fake state; the real build re-reads UNUserNotificationCenter settings here.
        .onChange(of: scenePhase) { _, phase in if phase == .active { _ = app.notificationPermission } }
    }

    @ViewBuilder private var permissionSection: some View {
        switch app.notificationPermission {
        case .allowed:
            Section {
                SettingsRow(title: "iOS notifications", icon: "checkmark.circle.fill", tint: RowTint.teal, value: "Allowed")
                    .accessibilityElement(children: .combine)
            }
            .nightRow()
        case .notDetermined:
            Section {
                Button { app.notificationPermission = .allowed } label: {
                    SettingsRow(title: "Turn on notifications", icon: "bell.fill", tint: RowTint.violet)
                }
            } footer: {
                Text("Follow-ups arrive as notifications. iOS asks you once.")
            }
            .nightRow()
        case .denied:
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Label {
                        Text("Notifications are off in iOS").font(Theme.headline)
                    } icon: { IconTile(systemName: "bell.slash.fill", tint: RowTint.red) }
                    Text("Follow-ups won't arrive until you allow notifications for Tsukimate in iOS Settings.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                    Link("Open iOS Settings", destination: Links.iosSettings)
                        .buttonStyle(.primary)
                        .padding(.top, 4)
                }
                .padding(.vertical, 8)
            }
            .listRowBackground(Theme.danger.opacity(0.14))
        }
    }

    /// iOS blocks delivery: keep the stored values, but nothing here can take effect.
    private var blocked: Bool { app.notificationPermission == .denied }

    private func hour(_ c: Binding<DateComponents>) -> Binding<Date> {
        Binding(
            get: { Calendar.current.date(from: DateComponents(hour: c.wrappedValue.hour, minute: c.wrappedValue.minute)) ?? .now },
            set: { c.wrappedValue = Calendar.current.dateComponents([.hour, .minute], from: $0) })
    }

    private func time(_ c: DateComponents) -> String {
        (Calendar.current.date(from: DateComponents(hour: c.hour, minute: c.minute)) ?? .now)
            .formatted(.dateTime.hour(.twoDigits(amPM: .abbreviated)).minute(.twoDigits))
    }
}

// MARK: S4 Privacy & data

/// S4: consents, data request, and the two delete pages (spec §6).
struct PrivacyView: View {
    @Environment(AppState.self) private var app
    @State private var confirmAIOff = false
    @State private var confirmSensitiveOff = false
    @State private var goDeleteAccount = false

    var body: some View {
        @Bindable var app = app
        List {
            Section {
                Toggle(isOn: Binding(get: { app.aiDataConsent }, set: { if $0 { app.aiDataConsent = true } else { confirmAIOff = true } })) {
                    Label { Text("AI data sharing") } icon: { IconTile(systemName: "cpu.fill", tint: RowTint.blue) }
                }
                .tint(Theme.violet).frame(minHeight: 44)
                .confirmationDialog("Turn off AI data sharing?", isPresented: $confirmAIOff, titleVisibility: .visible) {
                    Button("Turn off", role: .destructive) { app.aiDataConsent = false }
                    Button("Delete my account instead") { goDeleteAccount = true }
                } message: {
                    Text("Yuki can't reply without it, so chat stops. You can delete your account instead.")
                }
            } footer: {
                Text("Your messages and saved memories are sent to Anthropic to generate replies. Stored on our servers (EU company, US processors).")
            }
            .nightRow()

            Section {
                Toggle(isOn: Binding(get: { app.sensitiveTopics }, set: { if $0 { app.sensitiveTopics = true; app.mode = .companion } else { confirmSensitiveOff = true } })) {
                    Label { Text("Sensitive topics") } icon: { IconTile(systemName: "heart.circle.fill", tint: RowTint.pink) }
                }
                .tint(Theme.violet).frame(minHeight: 44)
                .confirmationDialog("Turn off sensitive topics?", isPresented: $confirmSensitiveOff, titleVisibility: .visible) {
                    Button("Turn off and delete memories", role: .destructive) { sensitiveOff(deleteMemories: true) }
                    Button("Turn off, keep memories") { sensitiveOff(deleteMemories: false) }
                } message: {
                    Text("Tsukimate stops saving these topics and switches to Basic mode. You can also delete what Yuki already remembers.")
                }
                Toggle(isOn: $app.usageStats) {
                    Label { Text("Anonymous usage stats") } icon: { IconTile(systemName: "chart.bar.fill", tint: RowTint.teal) }
                }
                .tint(Theme.violet).frame(minHeight: 44)
            } footer: {
                Text("Sensitive topics lets Yuki remember health, relationships and hard days. Usage stats never include your messages.")
            }
            .nightRow()

            Section {
                LinkRow(title: "Request my data", icon: "envelope.open.fill", tint: RowTint.violet, url: Links.dataRequest)
            } footer: {
                Text("We send you a copy of your data by email.")
            }
            .nightRow()

            Section {
                NavigationLink { DeleteChatHistoryView() } label: {
                    SettingsRow(title: "Delete chat history", icon: "bubble.left.and.text.bubble.right.fill", tint: RowTint.red)
                }
                NavigationLink { DeleteAccountView() } label: {
                    Label { Text("Delete account").foregroundStyle(Theme.danger) } icon: { IconTile(systemName: "person.crop.circle.badge.xmark", tint: RowTint.red) }
                        .frame(minHeight: 44)
                }
            }
            .nightRow()
        }
        .nightList()
        .navigationTitle("Privacy & data")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $goDeleteAccount) { DeleteAccountView() }
    }

    private func sensitiveOff(deleteMemories: Bool) {
        app.sensitiveTopics = false
        app.mode = .basic(.sensitiveOff)
        if deleteMemories { app.memories = [] }
    }
}

// MARK: S5 Help & safety

/// S5: crisis resources first, then how Yuki works and support (spec §6).
struct HelpSafetyView: View {
    var body: some View {
        List {
            Section {
                NavigationLink { CrisisResourcesView() } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Help now").font(.body.weight(.semibold))
                            Text("Crisis lines for your country").font(.subheadline).foregroundStyle(Theme.textSecondary)
                        }
                    } icon: { IconTile(systemName: "heart.fill", tint: RowTint.red) }
                    .frame(minHeight: 52)
                }
            } footer: {
                Text("Works offline.")
            }
            .listRowBackground(Theme.danger.opacity(0.14))

            Section {
                NavigationLink { HowYukiWorksView() } label: { SettingsRow(title: "How Yuki works (AI)", icon: "sparkles", tint: RowTint.violet) }
                LinkRow(title: "Our safety protocol", icon: "shield.lefthalf.filled", tint: RowTint.blue, url: Links.safety)
            }
            .nightRow()

            Section {
                LinkRow(title: "Report a problem", icon: "exclamationmark.bubble.fill", tint: RowTint.moon, url: Links.report)
                LinkRow(title: "Contact", icon: "envelope.fill", tint: RowTint.teal, url: Links.contact)
            }
            .nightRow()
        }
        .nightList()
        .navigationTitle("Help & safety")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// AI disclosure page (U9, CA §22604 notice).
struct HowYukiWorksView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                IconBadge(systemName: "sparkles").frame(maxWidth: .infinity)
                ForEach(Self.points, id: \.0) { title, text in
                    Card {
                        Text(title).font(Theme.headline)
                        Text(text).font(.body).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .padding(Theme.gutter)
        }
        .background(NightBackground())
        .foregroundStyle(Theme.textPrimary)
        .navigationTitle("How Yuki works")
        .navigationBarTitleDisplayMode(.inline)
    }

    static let points = [
        ("Yuki is an AI, not a person", "Her replies come from an AI model. She can be wrong, and she is not a doctor, therapist or lawyer."),
        ("What she remembers", "Plans and facts you share show up in Memory. Edit or forget anything there, and Yuki stops using it."),
        ("When things get hard", "If you mention a crisis, Tsukimate shows real crisis lines instead of an AI reply."),
        ("Not for everyone", "Tsukimate is for adults. Companion chatbots may not be suitable for some minors."),
    ]
}
