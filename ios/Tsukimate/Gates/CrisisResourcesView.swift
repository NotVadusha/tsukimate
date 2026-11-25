import SwiftUI

/// H1 Help now. Bundled list, works offline, reachable from every gate. Plain on purpose: no character art.
struct CrisisResourcesView: View {
    /// Overrides the device region for previews and screenshots.
    var region: String? = nil
    @Environment(AppState.self) private var app
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @State private var picked: String?

    private let services = Fixtures.crisisServices
    private var countries: [(code: String, name: String)] {
        var seen = Set<String>()
        return services.filter { seen.insert($0.country).inserted }.map { ($0.country, $0.countryName) }
    }
    private var country: String {
        if let picked { return picked }
        let wanted = region ?? app.region
        return services.contains { $0.country == wanted } ? wanted : (services.first?.country ?? "US")
    }
    private var shown: [CrisisService] { services.filter { $0.country == country } }

    var body: some View {
        ZStack {
            NightBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("If you're in danger or thinking about hurting yourself, contact one of these services now. They're free and confidential.")
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)

                    countryRow

                    if let emergency = shown.first?.emergency { emergencyCard(emergency) }
                    ForEach(shown) { serviceCard($0) }

                    VStack(alignment: .leading, spacing: 10) {
                        Label("This list is saved on your iPhone, so it works without internet.", systemImage: "arrow.down.circle")
                        Label("Yuki is an AI. She can't contact anyone for you.", systemImage: "info.circle")
                    }
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)

                    Button("How Tsukimate handles safety") { openURL(Legal.safety) }
                        .buttonStyle(.textLink)
                }
                .padding(.horizontal, 16)   // lines up with the system large title
                .padding(.vertical, 12)
            }
        }
        .foregroundStyle(Theme.textPrimary)
        .navigationTitle("Help now")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
        }
    }

    private var countryRow: some View {
        HStack {
            Text("Country").font(.body)
            Spacer()
            Picker("Country", selection: Binding(get: { country }, set: { picked = $0 })) {
                ForEach(countries, id: \.code) { Text($0.name).tag($0.code) }
            }
            .pickerStyle(.menu)
            .tint(Theme.lilac)
            .fixedSize()
        }
        .padding(.horizontal, 18)
        .frame(minHeight: 52)
        .background(Theme.nightRaised, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.nightLine))
    }

    private func emergencyCard(_ number: String) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Emergency services").font(.subheadline).foregroundStyle(Theme.textSecondary)
                Text(number).font(Theme.display(28))
            }
            Spacer()
            Button { call(number) } label: {
                Label("Call", systemImage: "phone.fill").font(.headline)
                    .padding(.horizontal, 22).frame(minHeight: 48)
                    .foregroundStyle(Theme.ink)
                    .background(Theme.danger, in: .capsule)
            }
            .accessibilityLabel("Call emergency services, \(number)")
        }
        .padding(18)
        .background(Theme.nightRaised, in: .rect(cornerRadius: Theme.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.nightLine))
    }

    private func serviceCard(_ s: CrisisService) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 4) {
                Text(s.name).font(Theme.headline).fixedSize(horizontal: false, vertical: true)
                Text(numbers(s)).font(.subheadline).foregroundStyle(Theme.textSecondary)
            }
            .accessibilityElement(children: .combine)
            HStack(spacing: 10) {
                if let n = s.call { action("Call", "phone.fill", label: "Call \(s.name), \(n)") { call(n) } }
                if let n = s.text { action("Text", "message.fill", label: "Text \(s.name), \(n)") { open("sms:", n) } }
                if let url = s.chatURL { action("Chat", "bubble.left.and.bubble.right.fill", label: "Chat online with \(s.name)") { openURL(url) } }
            }
        }
    }

    private func numbers(_ s: CrisisService) -> String {
        [s.call.map { "Call \($0)" }, s.text.map { "Text \($0)" }, s.chatURL.map { _ in "Chat online" }]
            .compactMap { $0 }.joined(separator: " · ")
    }

    private func action(_ title: String, _ icon: String, label: String, _ run: @escaping () -> Void) -> some View {
        // "Call" is the primary action everywhere crisis help appears (same role as the C5 card): a filled capsule.
        Group {
            if title == "Call" {
                Button(action: run) {
                    Label(title, systemImage: icon).font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.ink)
                        .background(Theme.lilac, in: .capsule)
                }
            } else {
                Button(action: run) {
                    Label(title, systemImage: icon).font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .glassEffect(.regular.interactive(), in: .capsule)
                .foregroundStyle(Theme.textPrimary)
            }
        }
        .accessibilityLabel(label)
    }

    private func call(_ number: String) { open("tel:", number) }

    private func open(_ scheme: String, _ number: String) {
        let digits = number.filter { $0.isNumber || $0 == "+" }
        if let url = URL(string: scheme + digits) { openURL(url) }
    }
}
