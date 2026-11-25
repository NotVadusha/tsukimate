import SwiftUI

/// M2 Edit memory: text, date and time for plans, source line, Save and Forget (spec §5).
struct MemoryEditView: View {
    let memory: Memory
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var date: Date
    @State private var saving = false
    @State private var confirmingForget: Bool
    @State private var confirmingDiscard = false

    init(memory: Memory, draftDate: Date? = nil, confirmingForget: Bool = false) {
        self.memory = memory
        _text = State(initialValue: memory.text)
        _date = State(initialValue: draftDate ?? memory.planDate ?? .now)
        _confirmingForget = State(initialValue: confirmingForget)
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var dateChanged: Bool { memory.planDate.map { $0 != date } ?? false }
    private var changed: Bool { trimmed != memory.text || dateChanged }

    var body: some View {
        List {
            Section {
                TextField("What Yuki remembers", text: $text, axis: .vertical)
                    .lineLimit(1...6)
                    .frame(minHeight: 44)
                    .accessibilityLabel("Memory text")
            } header: {
                Text("What Yuki remembers")
            } footer: {
                Text(memory.source)
            }
            .nightRow()

            if memory.planDate != nil {
                Section {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .frame(minHeight: 44)
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                        .frame(minHeight: 44)
                } header: {
                    Text("When")
                } footer: {
                    followupFooter
                }
                .nightRow()
            }

            Section {
                Button(role: .destructive) { confirmingForget = true } label: {
                    Text("Forget").frame(maxWidth: .infinity, minHeight: 44)
                }
                .foregroundStyle(Theme.danger)
                .confirmationDialog("Forget “\(memory.text)”?", isPresented: $confirmingForget, titleVisibility: .visible) {
                    Button("Forget", role: .destructive) {
                        app.memories.removeAll { $0.id == memory.id }
                        dismiss()
                    }
                } message: {
                    Text(MemoryText.forgetMessage(memory))
                }
            } footer: {
                Text("Forgetting removes it from everything Yuki says from now on.")
            }
            .nightRow()
        }
        .nightList()
        .navigationTitle(memory.planDate == nil ? "Memory" : "Plan")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(changed)
        .interactiveDismissDisabled(changed)
        .toolbar {
            if changed {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { confirmingDiscard = true }
                        .confirmationDialog("Discard changes?", isPresented: $confirmingDiscard, titleVisibility: .visible) {
                            Button("Discard", role: .destructive) { dismiss() }
                            Button("Keep editing", role: .cancel) {}
                        }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                if saving { ProgressView().accessibilityLabel("Saving") }
                else { Button("Save") { Task { await save() } }.disabled(!changed || trimmed.isEmpty) }
            }
        }
    }

    /// Shows when Yuki follows up, and the new time as soon as the date moves.
    @ViewBuilder private var followupFooter: some View {
        if case .scheduled = memory.followup {
            let new = MemoryText.followupTime(after: date)
            Label {
                Text(dateChanged ? "New follow-up: Yuki will message \(MemoryText.when(new))" : MemoryText.followup(memory.followup) ?? "")
            } icon: { Image(systemName: "bell.fill") }
            .font(.footnote.weight(.medium))
            .foregroundStyle(dateChanged ? Theme.moon : Theme.lilac)
            .padding(.top, 4)
        } else if let status = MemoryText.followup(memory.followup) {
            Text(status)
        }
    }

    private func save() async {
        saving = true
        // shortcut: fake save that always succeeds; the real call keeps the input and shows "Couldn't save · Retry" on failure.
        try? await Task.sleep(for: .milliseconds(700))
        if let i = app.memories.firstIndex(where: { $0.id == memory.id }) {
            app.memories[i].text = trimmed
            if case .plan(_, let f) = memory.kind {
                let followup: Memory.FollowupStatus = if case .scheduled = f { .scheduled(MemoryText.followupTime(after: date)) } else { f }
                app.memories[i].kind = .plan(date: date, followup: followup)
            }
        }
        saving = false
        dismiss()
    }
}
