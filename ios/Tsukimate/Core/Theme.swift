import SwiftUI

/// Tsukimate design tokens. Dark-first night palette taken from Yuki's bible (`design/character/yuki.md`).
enum Theme {
    // Palette
    static let night = Color(red: 0.09, green: 0.08, blue: 0.18)        // #17142E app background
    static let nightRaised = Color(red: 0.13, green: 0.12, blue: 0.25)  // cards, rows
    static let nightLine = Color.white.opacity(0.10)
    static let indigo = Color(red: 0.17, green: 0.16, blue: 0.42)       // #2c2a6a
    static let violet = Color(red: 0.42, green: 0.38, blue: 0.89)       // accent, user bubbles
    static let lilac = Color(red: 0.78, green: 0.76, blue: 1.0)         // accent text on dark
    static let moon = Color(red: 0.96, green: 0.77, blue: 0.26)         // #f5c542 primary action
    static let ink = Color(red: 0.11, green: 0.11, blue: 0.22)          // text on moon
    static let paper = Color(red: 1.0, green: 0.97, blue: 0.86)         // memory note
    static let danger = Color(red: 1.0, green: 0.45, blue: 0.45)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let textTertiary = Color.white.opacity(0.45)

    // Metrics
    static let gutter: CGFloat = 20
    static let cardRadius: CGFloat = 22
    static let buttonHeight: CGFloat = 54

    // Type: SF Pro Rounded for headings (matches the landing's rounded wordmark), SF Pro for body.
    static func display(_ size: CGFloat = 34) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static let title = Font.system(.title2, design: .rounded, weight: .bold)
    static let headline = Font.system(.headline, design: .rounded, weight: .semibold)
}

/// Night background with a soft moonlight glow, used by every non-stage screen.
struct NightBackground: View {
    var body: some View {
        ZStack {
            Theme.night
            RadialGradient(colors: [Theme.violet.opacity(0.28), .clear], center: .init(x: 0.85, y: 0.0), startRadius: 0, endRadius: 420)
            RadialGradient(colors: [Theme.indigo.opacity(0.55), .clear], center: .init(x: 0.0, y: 1.0), startRadius: 0, endRadius: 520)
        }
        .ignoresSafeArea()
    }
}

// MARK: Buttons

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.ink)
            .background(Theme.moon, in: .capsule)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(.white)
            .glassEffect(.regular.interactive(), in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct TextLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.lilac)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
    }
}

/// The one "Call" button for crisis help (C5 card, H1 Help now). Violet reads on both the off-white card and the night background.
/// Exception: the emergency-services number keeps `Theme.danger`.
struct CrisisCallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(.white)
            .background(Theme.violet, in: .capsule)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

extension ButtonStyle where Self == CrisisCallButtonStyle { static var crisisCall: CrisisCallButtonStyle { .init() } }

extension ButtonStyle where Self == PrimaryButtonStyle { static var primary: PrimaryButtonStyle { .init() } }
extension ButtonStyle where Self == SecondaryButtonStyle { static var secondary: SecondaryButtonStyle { .init() } }
extension ButtonStyle where Self == TextLinkStyle { static var textLink: TextLinkStyle { .init() } }

// MARK: Surfaces

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.nightLine))
    }
}

/// Small rounded label, e.g. the AI badge.
struct Pill: View {
    let text: String
    var tint: Color = .white.opacity(0.18)
    var body: some View {
        Text(text).font(.caption2.weight(.bold)).padding(.horizontal, 7).padding(.vertical, 3)
            .background(tint, in: .rect(cornerRadius: 6))
    }
}

/// Full-screen scaffold for onboarding/gate style pages: art or icon on top, text, actions pinned to the bottom.
struct PageScaffold<Top: View, Body: View, Actions: View>: View {
    @ViewBuilder var top: Top
    @ViewBuilder var content: Body
    @ViewBuilder var actions: Actions
    var body: some View {
        ZStack {
            NightBackground()
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        top.frame(maxWidth: .infinity)
                        content
                    }
                    .padding(.horizontal, Theme.gutter)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
                VStack(spacing: 10) { actions }
                    .padding(.horizontal, Theme.gutter)
                    .padding(.bottom, 12)
            }
        }
        .foregroundStyle(Theme.textPrimary)
    }
}

/// Round icon badge used at the top of gates and explainers.
struct IconBadge: View {
    let systemName: String
    var tint: Color = Theme.lilac
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 30, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: 72, height: 72)
            .background(tint.opacity(0.14), in: .circle)
            .overlay(Circle().strokeBorder(tint.opacity(0.25)))
    }
}
