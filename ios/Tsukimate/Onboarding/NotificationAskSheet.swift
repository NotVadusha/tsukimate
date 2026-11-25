import SwiftUI

/// One follow-up Yuki would send, e.g. "Thu, 7:00 PM" · "After your interview".
struct FollowupTime: Identifiable, Hashable {
    let when: String
    let what: String
    var id: String { when + what }

    init(when: String, what: String) { self.when = when; self.what = what }
    /// Locale-formatted, e.g. "Thu 7:00 PM" (en_US) or "Do., 19:00" (de_DE).
    init(date: Date, what: String) {
        self.init(when: date.formatted(.dateTime.weekday(.abbreviated).hour().minute()), what: what)
    }
}

extension AppState {
    /// Quiet hours in the user's locale, e.g. "10:00 PM–9:00 AM". Word joiners keep the range on one line.
    var quietHoursText: String {
        let style = Date.FormatStyle.dateTime.hour().minute()
        func time(_ c: DateComponents) -> String {
            Calendar.current.date(bySettingHour: c.hour ?? 0, minute: c.minute ?? 0, second: 0, of: .now)?.formatted(style) ?? ""
        }
        return time(quietStart) + "\u{2060}–\u{2060}" + time(quietEnd)
    }
}

/// O6 Notifications ask (sheet). Shown from the chat after the first saved plan or a requested follow-up.
struct NotificationAskSheet: View {
    let question: String                 // "Want me to message you after your interview?"
    let times: [FollowupTime]
    var onDone: () -> Void = {}
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var systemPrompt = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 14) {
                Image("pose-happy").resizable().scaledToFill()
                    .frame(width: 56, height: 56, alignment: .top)
                    .scaleEffect(1.9, anchor: .top)
                    .frame(width: 56, height: 56)
                    .background(Theme.indigo)
                    .clipShape(.circle)
                    .accessibilityHidden(true)
                Text(question)
                    .font(Theme.title)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) {
                ForEach(times) { t in
                    HStack(spacing: 14) {
                        Image(systemName: "bell.fill").foregroundStyle(Theme.moon).frame(width: 28).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.when).font(.body.weight(.semibold))
                            Text(t.what).font(.subheadline).foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .accessibilityElement(children: .combine)
                    if t != times.last { Divider().overlay(Theme.nightLine) }
                }
            }
            .padding(.horizontal, 16)
            .background(Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
            InfoRow(icon: "moon.zzz", text: "No messages during quiet hours, \(app.quietHoursText).")

            if app.notificationPermission == .denied {
                deniedHint
                Button("Done") { finish() }.buttonStyle(.primary)
            } else {
                VStack(spacing: 6) {
                    Button("Yes, message me") { systemPrompt = true }.buttonStyle(.primary)
                    Button("Not now") { finish() }.buttonStyle(.textLink)
                }
            }
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.top, 28)
        .padding(.bottom, 8)
        .foregroundStyle(Theme.textPrimary)
        // shortcut: fake of the iOS permission alert; replace with UNUserNotificationCenter.requestAuthorization.
        .alert("“Tsukimate” Would Like to Send You Notifications", isPresented: $systemPrompt) {
            Button("Don't Allow") { withAnimation { app.notificationPermission = .denied } }
            Button("Allow") { app.notificationPermission = .allowed; finish() }
        } message: {
            Text("Notifications may include alerts, sounds and icon badges. These can be configured in Settings.")
        }
        .fittedSheet()
    }

    private var deniedHint: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "bell.slash").foregroundStyle(Theme.lilac).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Follow-ups won't arrive. You can turn notifications on in Settings.")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                Link("Open Settings", destination: URL(string: UIApplication.openSettingsURLString)!)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.lilac)
                    .frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 16).padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.violet.opacity(0.18), in: .rect(cornerRadius: 16))
        .transition(.opacity)
    }

    private func finish() { onDone(); dismiss() }
}

/// O6 shown over a dimmed Home, for the screen catalog.
struct NotificationAskPreview: View {
    var body: some View {
        RootHome()
            .overlay { Color.black.opacity(0.35).ignoresSafeArea().allowsHitTesting(false) }
            .sheet(isPresented: .constant(true)) {
                NotificationAskSheet(question: "Want me to message you after your interview?", times: [
                    FollowupTime(date: Fixtures.day(1, hour: 20), what: "The evening before, to wish you luck"),
                    FollowupTime(date: Fixtures.day(2, hour: 19), what: "After your interview, to ask how it went"),
                ])
                .interactiveDismissDisabled()
            }
    }
}
