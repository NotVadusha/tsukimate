import SwiftUI

@MainActor enum MemoryCatalog {
    static var entries: [ScreenEntry] {
        [
            ScreenEntry("M1", "Memory") { _ in NavigationStack { MemoryView() } },
            ScreenEntry("M1-statuses", "Memory, every follow-up status") { app in
                app.memories = [
                    Memory(text: "Final interview at Northwind", kind: .plan(date: Fixtures.day(2), followup: .scheduled(Fixtures.day(2, hour: 19))), source: "From your chat, Mon 23"),
                    Memory(text: "Mia's birthday dinner", kind: .plan(date: Fixtures.day(5, hour: 20), followup: .notificationsOff), source: "From your chat, Sun 22"),
                    Memory(text: "Half marathon", kind: .plan(date: Fixtures.day(7, hour: 8), followup: .needsPremium), source: "From your chat, Sun 22"),
                    Memory(text: "Dentist", kind: .plan(date: Fixtures.day(9, hour: 9), followup: .followupsOff), source: "From your chat, Sat 21"),
                ]
                return NavigationStack { MemoryView() }
            },
            ScreenEntry("M1-empty", "Memory, empty") { app in
                app.memories = []
                return NavigationStack { MemoryView() }
            },
            ScreenEntry("M1-loading", "Memory, loading") { _ in NavigationStack { MemoryView(phase: .loading) } },
            ScreenEntry("M1-failed", "Memory, load failed") { _ in NavigationStack { MemoryView(phase: .failed) } },
            ScreenEntry("M1-basic", "Memory, Basic mode") { app in
                app.mode = .basic(.sensitiveOff)
                app.memories = [
                    Memory(text: "Interview on Thursday", kind: .plan(date: Fixtures.day(2), followup: .none), source: "From your chat, today"),
                    Memory(text: "Your name is Alex", kind: .person, source: "From your chat, today"),
                ]
                return NavigationStack { MemoryView() }
            },
            ScreenEntry("M2", "Edit memory, date moved") { app in
                NavigationStack { MemoryEditView(memory: app.memories[0], draftDate: Fixtures.day(3, hour: 11)) }
            },
            ScreenEntry("M2-forget", "Edit memory, forget confirm") { app in
                NavigationStack { MemoryEditView(memory: app.memories[0], confirmingForget: true) }
            },
        ]
    }
}
