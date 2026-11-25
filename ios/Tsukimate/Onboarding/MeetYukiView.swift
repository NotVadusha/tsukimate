import SwiftUI

/// O5 Meet Yuki: portrait, personality, mode picker (Companion only), free-days line (Companion only).
struct MeetYukiView: View {
    var onSayHi: () -> Void
    @Environment(AppState.self) private var app

    var body: some View {
        PageScaffold {
            portrait
        } content: {
            Text("A moon-cat girl who keeps a notebook of your week. Curious, warm, a little teasing, and she always asks how it went.")
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if app.isBasic {
                Card {
                    Label("Friend mode", systemImage: "person.2").font(Theme.headline)
                    Text("In Basic mode Yuki is a friend and forgets after each session.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text("How should Yuki be with you?").font(Theme.headline).padding(.top, 4)
                VStack(spacing: 10) {
                    modeOption(.friend, detail: "Warm, curious, on your side.")
                    modeOption(.sweeter, detail: "Affectionate and flirty. Always SFW.")
                }
                Text("You can change this later in Yuki's profile.")
                    .font(.footnote).foregroundStyle(Theme.textTertiary)
            }
        } actions: {
            if !app.isBasic {
                Text("14 free days, then plans from \(Plan.monthly.priceText)/mo. No card now.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Say hi", action: onSayHi).buttonStyle(.primary)
        }
    }

    private var portrait: some View {
        ZStack(alignment: .bottomLeading) {
            Image("room-night").resizable().scaledToFill()
                .frame(height: 260).frame(maxWidth: .infinity)
                .clipped()
            Image("pose-idle").resizable().scaledToFit()
                .frame(height: 520)
                .frame(maxWidth: .infinity, maxHeight: 260, alignment: .top)
                .offset(y: 16)
                .clipped()
            LinearGradient(colors: [.clear, Theme.night.opacity(0.85)], startPoint: .center, endPoint: .bottom)
            HStack(spacing: 8) {
                Text("Yuki").font(.system(.largeTitle, design: .rounded, weight: .bold))
                Pill(text: "AI").accessibilityLabel("A I companion")
            }
            .padding(18)
        }
        .frame(height: 260)
        .clipShape(.rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.nightLine))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Yuki, A I companion. A girl with silver hair, cat ears and a moon hoodie, in her room at night.")
        .accessibilityAddTraits(.isHeader)
    }

    private func modeOption(_ mode: AppState.RomanceMode, detail: LocalizedStringKey) -> some View {
        @Bindable var app = app
        let selected = app.romance == mode
        return Button { app.romance = mode } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(mode == .sweeter ? "Something sweeter" : "Friend").font(.body.weight(.semibold))
                    Text(detail).font(.subheadline).foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 8)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Theme.moon : Theme.textTertiary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(selected ? Theme.violet.opacity(0.22) : Theme.nightRaised, in: .rect(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(selected ? Theme.lilac.opacity(0.6) : Theme.nightLine))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.textPrimary)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
