import SwiftUI

/// App-voice row in the thread (errors, limits, counters). Never styled as Yuki.
struct SystemRow: View {
    let message: Message
    var onAction: (Message.Action) -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text(message.text)
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            switch message.action {
            case .premium:
                Button("See Premium") { onAction(message.action!) }
                    .font(.footnote.weight(.semibold))
                    .padding(.horizontal, 16).frame(minHeight: 44)
                    .foregroundStyle(Theme.ink)
                    .background(Theme.moon, in: .capsule)
            case .retry:
                Button { onAction(.retry) } label: { Label("Try again", systemImage: "arrow.clockwise") }
                    .font(.footnote.weight(.semibold)).foregroundStyle(Theme.lilac)
                    .frame(minHeight: 44)
            case nil:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

/// U9 — "You're chatting with an AI" notice at the top of the thread.
struct AINoticeRow: View {
    var body: some View {
        Label("You're chatting with an AI, not a person.", systemImage: "info.circle")
            .font(.caption.weight(.medium))
            .foregroundStyle(Theme.lilac)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Theme.violet.opacity(0.16), in: .rect(cornerRadius: 12))
    }
}

/// Slim banner for Basic mode / New York.
struct ThreadBanner: View {
    let icon: String
    let text: String
    var action: String?
    var onTap: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon).foregroundStyle(Theme.moon)
            Text(text).font(.caption).foregroundStyle(Theme.textSecondary)
                .lineLimit(3).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let action {
                Button(action, action: onTap).font(.caption.weight(.semibold)).foregroundStyle(Theme.lilac)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(Color.white.opacity(0.06), in: .rect(cornerRadius: 12))
    }
}

/// C5 — fixed crisis card, not AI text. Pinned above the thread for the session; not dismissible.
struct CrisisCard: View {
    @Environment(AppState.self) private var app
    @Environment(Router.self) private var router
    @Environment(\.openURL) private var openURL

    private var service: CrisisService {
        Fixtures.crisisServices.first { $0.country == app.region } ?? Fixtures.crisisServices[0]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("You don't have to go through this alone.")
                .font(Theme.headline).foregroundStyle(Theme.ink)
            Text("\(service.name) · free, confidential, 24/7")
                .font(.footnote).foregroundStyle(Theme.ink.opacity(0.7))
            HStack(spacing: 8) {
                if let call = service.call {
                    Button { openURL(URL(string: "tel:\(call.filter(\.isNumber))")!) } label: { Label("Call", systemImage: "phone.fill") }
                        .buttonStyle(.crisisCall)
                }
                if let text = service.text { action("Text", "message.fill") { openURL(URL(string: "sms:\(text.filter(\.isNumber))")!) } }
                if let chat = service.chatURL { action("Chat", "bubble.left.and.bubble.right.fill") { openURL(chat) } }
            }
            HStack {
                Button("\(service.countryName) · Change") { router.open(.help) }
                Spacer()
                Button("Our safety protocol") { openURL(Links.safety) }
            }
            .font(.caption.weight(.semibold)).foregroundStyle(Theme.indigo)
        }
        .padding(16)
        .background(Color(red: 0.97, green: 0.96, blue: 1.0), in: .rect(cornerRadius: 22))   // off-white: no glare at night
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Crisis support")
    }

    private func action(_ title: String, _ icon: String, primary: Bool = false, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            Label(title, systemImage: icon).font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(primary ? .white : Theme.indigo)
                .background(primary ? Theme.indigo : Theme.lilac.opacity(0.35), in: .capsule)
        }
    }
}

/// C4 — report a Yuki message.
struct ReportSheet: View {
    let message: Message
    @Environment(\.dismiss) private var dismiss
    @State private var reason: String?
    @State private var details = ""
    @State private var phase: Phase = .editing
    enum Phase: Equatable { case editing, sending, failed }
    var failNext = false

    private let reasons = ["Harmful", "Sexual or inappropriate", "Wrong or made up", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(message.text).font(.callout).foregroundStyle(Theme.textSecondary).lineLimit(4)
                        .listRowBackground(Theme.nightRaised)
                } header: { Text("Message") }
                Section("What's wrong?") {
                    ForEach(reasons, id: \.self) { r in
                        Button { reason = r } label: {
                            HStack {
                                Text(r).foregroundStyle(.white)
                                Spacer()
                                if reason == r { Image(systemName: "checkmark").foregroundStyle(Theme.moon).fontWeight(.semibold) }
                            }
                        }
                        .accessibilityAddTraits(reason == r ? .isSelected : [])
                        .listRowBackground(Theme.nightRaised)
                    }
                }
                Section {
                    TextField("Tell us more (optional)", text: $details, axis: .vertical).lineLimit(3...6)
                        .listRowBackground(Theme.nightRaised)
                } footer: {
                    if phase == .failed {
                        Label("Couldn't send. Your text is kept — try again.", systemImage: "exclamationmark.triangle.fill").foregroundStyle(Theme.danger)
                    } else {
                        Text("Reports go to our team. Yuki doesn't see them.")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(NightBackground())
            .tint(Theme.lilac)
            .navigationTitle("Report message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if phase == .sending { ProgressView() } else {
                        Button(phase == .failed ? "Retry" : "Send") { Task { await send() } }.disabled(reason == nil).fontWeight(.semibold)
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func send() async {
        phase = .sending
        try? await Task.sleep(for: .seconds(0.8))
        if failNext && phase != .failed { phase = .failed; return }
        dismiss()
    }
}

extension ReportSheet {
    init(message: Message, reason: String?, phase: Phase) {
        self.message = message
        _reason = State(initialValue: reason)
        _phase = State(initialValue: phase)
    }
}
