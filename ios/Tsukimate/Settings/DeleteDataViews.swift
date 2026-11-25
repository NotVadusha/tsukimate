import SwiftUI

/// Shared page for S6 and S7: what goes, what stays, one red button with a confirm, then deleting / done / failed + Retry.
struct DeletePage: View {
    enum Phase: Equatable { case idle, deleting, done, failed }

    let title: String
    let goes: [(String, String)]        // (symbol, text)
    let stays: [(String, String)]
    var note: AnyView? = nil
    let button: String
    let confirmTitle: String
    let confirmMessage: String
    let doneText: String
    let failedText: String
    var onDone: () -> Void = {}
    @State var phase: Phase = .idle
    @State private var confirming = false

    var body: some View {
        List {
            Section("What goes") { ForEach(goes, id: \.1) { item($0, tint: RowTint.red) } }.nightRow()
            if !stays.isEmpty {
                Section("What stays") { ForEach(stays, id: \.1) { item($0, tint: RowTint.teal) } }.nightRow()
            }
            if let note { Section { note }.nightRow() }

            Section {
                switch phase {
                case .done:
                    Label(doneText, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(RowTint.teal).frame(minHeight: 44)
                case .failed:
                    Label(failedText, systemImage: "exclamationmark.triangle.fill").foregroundStyle(Theme.danger)
                        .padding(.vertical, 6)
                    Button(role: .destructive) { Task { await run() } } label: {
                        Text("Try again").fontWeight(.semibold).frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .foregroundStyle(Theme.danger)
                case .idle, .deleting:
                    Button(role: .destructive) { confirming = true } label: {
                        HStack(spacing: 10) {
                            if phase == .deleting { ProgressView().tint(Theme.danger) }
                            Text(phase == .deleting ? "Deleting…" : button).fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .foregroundStyle(Theme.danger)
                    .disabled(phase == .deleting)
                    .confirmationDialog(confirmTitle, isPresented: $confirming, titleVisibility: .visible) {
                        Button(button, role: .destructive) { Task { await run() } }
                    } message: {
                        Text(confirmMessage)
                    }
                }
            }
            .nightRow()
        }
        .nightList()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .animation(.default, value: phase)
    }

    private func item(_ i: (String, String), tint: Color) -> some View {
        Label { Text(i.1) } icon: { IconTile(systemName: i.0, tint: tint) }.frame(minHeight: 44)
    }

    private func run() async {
        phase = .deleting
        // shortcut: fake server call that always succeeds; failures come from the S7-failed fixture.
        try? await Task.sleep(for: .seconds(1.5))
        phase = .done
        onDone()
    }
}

/// S6 Delete chat history.
struct DeleteChatHistoryView: View {
    @Environment(AppState.self) private var app
    var phase: DeletePage.Phase = .idle

    var body: some View {
        DeletePage(
            title: "Delete chat history",
            goes: [("bubble.left.and.bubble.right.fill", "All messages with Yuki"), ("text.quote", "The summary of your chats")],
            stays: [("moon.stars.fill", "Everything Yuki remembers"), ("sparkles", "Your membership")],
            button: "Delete chat history",
            confirmTitle: "Delete all messages?",
            confirmMessage: "This can't be undone. Your memories stay.",
            doneText: "Chat history deleted.",
            failedText: "Couldn't delete your chat history. Nothing was removed.",
            phase: phase)
    }
}

/// S7 Delete account. Credentials are cleared only after the server confirms.
struct DeleteAccountView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    var phase: DeletePage.Phase = .idle

    var body: some View {
        DeletePage(
            title: "Delete account",
            goes: [("bubble.left.and.bubble.right.fill", "All messages"), ("moon.stars.fill", "Everything Yuki remembers"),
                   ("person.fill", "Your account and settings")],
            stays: [],
            note: AnyView(subscriptionNote),
            button: "Delete account",
            confirmTitle: "Delete your account?",
            confirmMessage: "Everything goes and can't be restored. Your Apple subscription continues until you cancel it.",
            doneText: "Account deleted. Tsukimate will restart.",
            failedText: "Couldn't delete your account. Nothing was removed.",
            onDone: resetApp,
            phase: phase)
    }

    private var subscriptionNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label { Text("Your Apple subscription continues until you cancel it.").font(.subheadline) } icon: {
                IconTile(systemName: "applelogo", tint: RowTint.grey)
            }
            Link("Manage subscription in Apple", destination: Links.manageSubscription)
                .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.lilac)
                .frame(minHeight: 44)
                .padding(.leading, 44)
        }
        .padding(.top, 6)
    }

    private func resetApp() {
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            app.memories = []
            app.onboarded = false
            dismiss()
        }
    }
}
