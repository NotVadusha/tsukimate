import Foundation

/// C1 first run (app-screens.md §3): Yuki asks your name, then about your week; offers chips if no plan comes.
/// shortcut: scripted locally; the real first chat is the normal `/v1/chat` with a first-run prompt.
actor FirstRunReplySource: ReplySource {
    private var step = 0
    private var name = ""
    let basic: Bool
    init(basic: Bool) { self.basic = basic }

    static let opening = "Hi, I'm Yuki. What should I call you?"
    static let weekChips = ["Work or school", "Seeing someone", "Nothing big this week"]

    func reply(to text: String) async throws -> Reply {
        try await Task.sleep(for: .seconds(1.2))
        defer { step += 1 }
        switch step {
        case 0:
            name = text.split(separator: " ").first.map(String.init) ?? text
            return Reply(text: "Nice to meet you, \(name). So — what does your week look like?", expression: "happy", chips: Self.weekChips)
        default:
            let t = text.lowercased()
            if t.contains("nothing big") {
                if basic { return Reply(text: "Quiet weeks are good too. Tell me something small, then.") }
                return Reply(text: "Quiet weeks are good too. Want me to ask tomorrow evening how today went?", chips: ["Yes, ask me", "No thanks"])
            }
            if t.hasPrefix("yes") && !basic {
                return Reply(text: "Deal. Tomorrow evening, then.", expression: "happy", memorySaved: "Check in tomorrow evening", followupSaved: true)
            }
            if t.contains("work") || t.contains("school") {
                return Reply(text: "Anything big coming up? A deadline, an exam, an interview?")
            }
            if t.contains("seeing someone") {
                return Reply(text: "Ooh. Tell me everything — when are you seeing them next?", expression: "happy")
            }
            return try await FakeReplySource().reply(to: text)
        }
    }
}
