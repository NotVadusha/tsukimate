import SwiftUI

/// C2 — about Yuki: portrait, personality, mode switch (Companion only), AI disclaimer, links.
struct YukiSheet: View {
    @Environment(AppState.self) private var app
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var app = app
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    portrait
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text("Yuki").font(Theme.display(30))
                            Pill(text: "AI").accessibilityLabel("A I companion")
                        }
                        Text("Calm, a little teasing, and very good at noticing small things. She writes them down and asks about them later.")
                            .font(.body).foregroundStyle(Theme.textSecondary)
                    }

                    if !app.isBasic {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("How Yuki talks to you").font(Theme.headline)
                            Picker("Mode", selection: $app.romance) {
                                ForEach(AppState.RomanceMode.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.segmented)
                            .onAppear { UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(Theme.violet) }
                            Text("Takes effect from her next reply. Always safe for work.")
                                .font(.footnote).foregroundStyle(Theme.textTertiary)
                        }
                    }

                    Label("Yuki is an AI and can be wrong.", systemImage: "sparkles")
                        .font(.subheadline).foregroundStyle(Theme.lilac)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.violet.opacity(0.14), in: .rect(cornerRadius: 16))

                    VStack(spacing: 0) {
                        link("Memory", "moon.stars") { open(.memory) }
                        Divider().overlay(Theme.nightLine).padding(.leading, 52)
                        link("Help & safety", "heart.text.square") { open(.help) }
                    }
                    .background(Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
                }
                .padding(.horizontal, Theme.gutter)
                .padding(.bottom, 24)
            }
            .background(NightBackground())
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.fontWeight(.semibold) } }
        }
        .presentationDetents([.large])
        .foregroundStyle(.white)
    }

    private var portrait: some View {
        Image("room-night").resizable().scaledToFill()
            .frame(height: 300).offset(y: -22)
            .frame(height: 260).frame(maxWidth: .infinity).clipped()
            // pose as an overlay so its taller frame never pushes the room down (no dark band on top)
            .overlay(alignment: .bottom) {
                Image("pose-idle").resizable().scaledToFit().frame(height: 300).offset(y: 70)
            }
            .frame(height: 260)
        .clipShape(.rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.nightLine))
        .accessibilityHidden(true)
    }

    private func link(_ title: String, _ icon: String, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 14) {
                Image(systemName: icon).foregroundStyle(Theme.lilac).frame(width: 24)
                Text(title).foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textTertiary)
            }
            .padding(.horizontal, 16).frame(minHeight: 52)
        }
    }

    private func open(_ r: Route) {
        dismiss()
        Task { try? await Task.sleep(for: .milliseconds(350)); router.open(r) }
    }
}
