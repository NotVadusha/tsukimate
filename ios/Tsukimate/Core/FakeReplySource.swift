import Foundation

/// Local stand-in for `/v1/chat` until the worker exists.
/// shortcut: canned replies only; replace with APIClient when the backend lands.
struct FakeReplySource: ReplySource {
    func reply(to text: String) async throws -> Reply {
        try await Task.sleep(for: .seconds(1.4))
        let t = text.lowercased()
        if t.contains("friday") || t.contains("next week") {
            return Reply(text: "Friday, then. I'm asking you Friday.", expression: "happy", memorySaved: "Reply from Northwind · Fri")
        }
        if t.contains("well") || t.contains("good") || t.contains("great") {
            return Reply(text: "I knew it. Tell me the part where Dana laughed.", expression: "happy")
        }
        return Reply(text: "Mm. Tell me more — what happened first?", expression: "thinking")
    }
}
