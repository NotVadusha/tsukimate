import SwiftUI

/// O1 Welcome: Yuki in her room, wordmark, promise, AI notice. Restore lives here too.
struct WelcomeView: View {
    var onStart: () -> Void
    var onRestore: () -> RestoreResult
    @State var restoreResult: RestoreResult?
    @State private var showHelp = false

    var body: some View {
        ViewThatFits(in: .vertical) {
            panel
            ScrollView { panel }.scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .background { GeometryReader { art($0.size) }.ignoresSafeArea() }
        .background(Theme.night)
        .foregroundStyle(Theme.textPrimary)
        .sheet(item: $restoreResult) { RestoreResultSheet(result: $0) }
        .sheet(isPresented: $showHelp) { NavigationStack { CrisisResourcesView() } }
    }

    private func art(_ size: CGSize) -> some View {
        ZStack(alignment: .top) {
            Image("room-night").resizable().scaledToFill()
                .frame(width: size.width, height: size.height + 24)
                .offset(y: -24) // hides the dark ceiling strip at the top of the art
            // cropped at mid-thigh on purpose: the cut sits under the solid band
            Image("pose-wave").resizable().scaledToFit()
                .frame(height: size.height * 0.72)
                .padding(.top, size.height * 0.1)
            LinearGradient(stops: [.init(color: .clear, location: 0.46),
                                   .init(color: Theme.night.opacity(0.9), location: 0.55),
                                   .init(color: Theme.night, location: 0.6)],
                           startPoint: .top, endPoint: .bottom)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .accessibilityHidden(true)
    }

    private var panel: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Tsukimate")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                Text("An AI companion who remembers your week.")
                    .font(.system(.title3, design: .rounded, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .padding(.bottom, 24)

            Button("Get started", action: onStart).buttonStyle(.primary)
            Button("I already have Premium") { restoreResult = onRestore() }
                .buttonStyle(.textLink)
                .padding(.top, 4)

            Text("Tsukimate is an AI, not a person. Companion chatbots may not be suitable for some minors.")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Button { showHelp = true } label: { Label("Need help now?", systemImage: "heart.text.square") }
                .buttonStyle(.textLink)
                .accessibilityHint("Opens crisis resources")
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }
}

extension RestoreResult: Identifiable { var id: Self { self } }

/// Result of "I already have Premium". States plainly what does not carry over.
struct RestoreResultSheet: View {
    let result: RestoreResult
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            IconBadge(systemName: result == .restored ? "checkmark.seal.fill" : "magnifyingglass",
                      tint: Theme.lilac)
                .frame(maxWidth: .infinity)
            Text(result == .restored ? "Premium restored" : "No Premium found")
                .font(Theme.title)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            if result == .restored {
                InfoRow(icon: "person.crop.circle.badge.checkmark", text: "Your Premium is now linked to Tsukimate on this phone.")
                InfoRow(icon: "bubble.left.and.text.bubble.right", text: "Chats and memories from another phone are not transferred. Yuki will get to know you again here.")
            } else {
                InfoRow(icon: "apple.logo", text: "We couldn't find Premium for this Apple Account. Check that you're signed in with the account you used to buy it.")
            }
            Button(result == .restored ? "Continue" : "OK") { dismiss() }
                .buttonStyle(.primary)
                .padding(.top, 8)
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.top, 28)
        .padding(.bottom, 8)
        .foregroundStyle(Theme.textPrimary)
        .fittedSheet()
    }
}

/// Icon + text line used in explainers.
struct InfoRow: View {
    let icon: String
    let text: LocalizedStringKey
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.lilac)
                .frame(width: 28)
                .accessibilityHidden(true)
            Text(text)
                .font(.body)
                .foregroundStyle(Theme.textPrimary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

extension View {
    /// Sheet whose height follows its content (falls back to large at big text sizes).
    func fittedSheet() -> some View { modifier(FittedSheet()) }
}

private struct FittedSheet: ViewModifier {
    @State private var height: CGFloat = 400
    func body(content: Content) -> some View {
        content
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .frame(maxHeight: .infinity, alignment: .top)
            .presentationDetents([.height(height), .large])
            .presentationBackground(Theme.night)
            .presentationDragIndicator(.visible)
    }
}
