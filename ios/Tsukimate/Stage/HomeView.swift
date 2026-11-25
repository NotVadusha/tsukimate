import SwiftUI

/// C1 Home: Yuki on stage + the always-open thread sheet (`design/stage-v1.md`).
enum RoomTime { case day, night, quiet }

struct HomeView: View {
    @State var model: StageModel
    var room: RoomTime = .night
    /// AI notice: shown at session start and every 3 h (client timer, mvp-spec U9). Stays until scrolled past.
    var showAINotice = true
    @State private var reporting: Message?
    @State private var notificationAsk = false
    /// Height of the pinned rows (crisis card, banners, AI notice); the peek sheet grows by this much.
    @State private var pinnedHeight: CGFloat = 0
    @Environment(Router.self) private var router
    @Environment(AppState.self) private var app
    @State private var drag: CGFloat = 0
    @State private var keyboard: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let full = CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom)
            let layout = StageLayout(size: full)
            // pinned rows (banner / AI notice / crisis card) must never squeeze the thread: the sheet grows by their height
            let peekRise = (model.chips.isEmpty ? 0 : layout.chipsRise) + pinnedHeight
            let rest = model.detent == .peek ? layout.sheetTop(.peek) - peekRise : layout.sheetTop(model.detent)
            let dimmed = room == .quiet || model.crisisPinned
            let peekHeight = full.height - layout.sheetTop(.peek)
            // keyboard up: keep the peek-sized sheet above the keyboard; she leans on its edge
            let sheetBottom = full.height - keyboard
            let sheetTop = keyboard > 0
                ? min(rest, sheetBottom - peekHeight + geo.safeAreaInsets.bottom)
                : min(max(rest + drag, layout.sheetTop(.medium)), rest + max(0, layout.sheetTop(.peek) - rest))

            ZStack(alignment: .topLeading) {
                room(layout)
                YukiView(model: model, layout: layout, sheetTop: sheetTop, room: room)
                    .colorMultiply(dimmed ? Color(white: 0.62) : .white)
                    .saturation(dimmed ? 0.7 : 1)
                    .allowsHitTesting(false)
                if let note = model.note { memoryNote(note, layout: layout) }
                topBar.padding(.top, geo.safeAreaInsets.top + 4).padding(.horizontal, 16)
                sheet(layout: layout, top: sheetTop, bottom: sheetBottom, bottomInset: keyboard > 0 ? 0 : geo.safeAreaInsets.bottom)
            }
            .frame(width: full.width, height: full.height)
            .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
        .sheet(item: $reporting) { ReportSheet(message: $0) }
        .sheet(isPresented: $notificationAsk) {
            NotificationAskSheet(question: "Want me to message you tomorrow evening?",
                                 times: [FollowupTime(when: "Tomorrow, 7:00 PM", what: "How today went")])
                .presentationDetents([.medium])
        }
        .onChange(of: model.wantsNotificationAsk) { _, want in
            guard want else { return }
            model.wantsNotificationAsk = false
            if app.notificationPermission == .notDetermined { notificationAsk = true }
        }
        .task { await model.onAppear() }
        .task { await blinkLoop() }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { n in
            guard let end = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            let h = max(0, UIScreen.main.bounds.height - end.minY)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { keyboard = h }
            Task { await model.setKeyboard(h > 0) }
        }
    }

    // MARK: Room

    private func room(_ layout: StageLayout) -> some View {
        ZStack(alignment: .top) {
            // below the art (behind the sheet gutters): the floor colour sampled from the art
            (room == .day ? Color(red: 0.79, green: 0.63, blue: 0.56) : Color(red: 0.23, green: 0.16, blue: 0.31))
            Image(room == .day ? "room-day" : "room-night").resizable().scaledToFill()
                .frame(height: layout.size.height)
                .offset(y: layout.roomOffsetY)
            if room == .quiet || model.crisisPinned {
                // quiet hours / hard moment: dim and desaturate the room (stage-v1 §6)
                Color(red: 0.04, green: 0.035, blue: 0.12).opacity(0.45)
            }
            LinearGradient(colors: [room == .day ? Color(red: 0.2, green: 0.12, blue: 0.3).opacity(0.45) : Color.black.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: room == .day ? 130 : 170)
        }
        .frame(width: layout.size.width, height: layout.size.height)
        .clipped()
        .saturation(room == .quiet || model.crisisPinned ? 0.6 : 1)
        .accessibilityHidden(true)
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            Menu {
                Button("Memory", systemImage: "moon.stars") { router.open(.memory) }
                Button("Settings", systemImage: "gearshape") { router.open(.settings) }
                Button("Yuki", systemImage: "person.crop.circle") { router.open(.yuki) }
                Divider()
                Button("Help now", systemImage: "heart.text.square") { router.open(.help) }
            } label: {
                Image(systemName: "line.3.horizontal").frame(width: 44, height: 44)
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Menu")
            Spacer()
            HStack(spacing: 8) {
                Text("Yuki").font(.headline)
                Text("AI").font(.caption2.weight(.bold)).padding(.horizontal, 6).padding(.vertical, 3)
                    .background(room == .day ? Theme.ink.opacity(0.10) : .white.opacity(0.22), in: .rect(cornerRadius: 6))
                    .accessibilityLabel("A I companion")
            }
            .padding(.horizontal, 16).frame(height: 44)
            .glassEffect(.regular, in: .capsule)
            Spacer()
            Button { router.open(.yuki) } label: { Image(systemName: "info.circle").frame(width: 44, height: 44) }
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("About Yuki")
        }
        .foregroundStyle(room == .day ? Theme.ink : .white)
        .environment(\.colorScheme, room == .day ? .light : .dark)
    }

    private func memoryNote(_ text: String, layout: StageLayout) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "moon.fill").foregroundStyle(Color(red: 0.96, green: 0.77, blue: 0.26))
            VStack(alignment: .leading, spacing: 1) {
                Text("Saved to memory").font(.footnote.weight(.semibold)).foregroundStyle(Color(red: 0.6, green: 0.45, blue: 0))
                Text(text).font(.footnote)
            }
        }
        .foregroundStyle(Color(red: 0.31, green: 0.26, blue: 0.06))
        .padding(.horizontal, 13).padding(.vertical, 10)
        .background(Color(red: 1, green: 0.97, blue: 0.86), in: .rect(cornerRadius: 14))
        .rotationEffect(.degrees(-3))
        .shadow(color: .black.opacity(0.3), radius: 10, y: 8)
        .position(x: layout.size.width - 110, y: 200 * layout.size.height / 852)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    // MARK: Thread sheet

    private func sheet(layout: StageLayout, top: CGFloat, bottom: CGFloat, bottomInset: CGFloat) -> some View {
        VStack(spacing: 8) {
            Capsule().fill(.white.opacity(0.35)).frame(width: 36, height: 5)
                .frame(maxWidth: .infinity).frame(height: 28).contentShape(.rect)
                .gesture(sheetDrag)
                .accessibilityLabel("History")
                .accessibilityHint(model.detent == .peek ? "Swipe up for the full conversation" : "Swipe down to close")
                .accessibilityAction { Task { await model.setDetent(model.detent == .peek ? .medium : .peek) } }
            // pinned above the scroll so the peek detent always shows them
            Group {
                if model.crisisPinned { CrisisCard() }
                threadBanners
                if showAINotice && !model.crisisPinned { AINoticeRow() }
            }
            .padding(.horizontal, 12)
            .fixedSize(horizontal: false, vertical: true)
            .layoutPriority(1)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pinnedHeight = $0 }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(model.messages) { m in row(m).id(m.id) }
                        if model.pose == .think { TypingDots().frame(maxWidth: .infinity, alignment: .leading) }
                        if let cap = capRow { cap }
                    }
                    .padding(.horizontal, 12)
                }
                .defaultScrollAnchor(.bottom)
                // fixed 32 pt fade at the top, so a short peek never shows a sliced bubble edge
                .contentMargins(.top, 28, for: .scrollContent)
                .mask {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 32)
                        Rectangle()
                    }
                }
                .onChange(of: model.messages.count) { _, _ in withAnimation { proxy.scrollTo(model.messages.last?.id, anchor: .bottom) } }
            }
            .frame(minHeight: 0)
            if !model.chips.isEmpty { chipRow }
            composer.padding(.horizontal, 12).padding(.bottom, max(bottomInset, 12))
        }
        .frame(width: layout.size.width - 16, height: bottom - top - 8)
        // bottom corners follow the screen's corner radius (concentric with the device), never less than 34 pt
        .background {
            let shape = ConcentricRectangle(corners: .concentric(minimum: 34), isUniform: false)
            ZStack { shape.fill(.ultraThinMaterial); shape.fill(Color(red: 0.09, green: 0.08, blue: 0.18).opacity(0.9)) }
        }
        .clipShape(ConcentricRectangle(corners: .concentric(minimum: 34), isUniform: false))
        .position(x: layout.size.width / 2, y: top + (bottom - top - 8) / 2)
        .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.78), value: model.detent)
    }

    /// Drag only from the grabber zone, so taps in the thread and composer still work.
    private var sheetDrag: some Gesture {
        DragGesture(coordinateSpace: .global)
            .onChanged { drag = $0.translation.height }
            .onEnded { v in
                let target: SheetDetent = v.predictedEndTranslation.height < -60 ? .medium : v.predictedEndTranslation.height > 60 ? .peek : model.detent
                withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.78)) { drag = 0 }
                Task { await model.setDetent(target) }
            }
    }

    @ViewBuilder
    private func row(_ m: Message) -> some View {
        if let day = m.day {
            Text(day).font(.caption.weight(.semibold)).foregroundStyle(Theme.textTertiary).padding(.vertical, 4)
        }
        if m.role == .system { SystemRow(message: m) { handle($0) } } else { bubble(m) }
    }

    private func handle(_ action: Message.Action) {
        switch action {
        case .premium(let c): router.open(.paywall(c))
        case .retry: break // fake: the real app resends the last message
        }
    }

    /// Basic / New York banners live at the top of the thread (app-screens C1).
    @ViewBuilder private var threadBanners: some View {
        if case .basic(let reason) = app.mode {
            ThreadBanner(icon: "moon.zzz", text: reason == .newYork ? "Long-term memory is paused in New York. Your memories are kept." : "Basic mode · Yuki won't remember after this session", action: reason == .newYork ? nil : "Why?") {
                router.open(.basicExplainer)
            }
        }
    }

    /// Daily counter / cap / free-days rows, spoken as the app.
    private var capRow: SystemRow? {
        if app.membership == .freeDaysOver {
            return SystemRow(message: Message(role: .system, text: "Your 14 free days have ended", action: .premium(.freeDaysOver))) { handle($0) }
        }
        let left = app.dailyCap - app.messagesToday
        if left <= 0 {
            return SystemRow(message: Message(role: .system, text: "Daily limit reached · resets at midnight", action: .premium(.dailyLimit))) { handle($0) }
        }
        if app.messagesToday >= 26 { return SystemRow(message: Message(role: .system, text: "\(left) messages left today")) { _ in } }
        return nil
    }

    private func bubble(_ m: Message) -> some View {
        VStack(alignment: m.role == .user ? .trailing : .leading, spacing: 6) {
            if m.isFollowup {
                Label("Follow-up you asked for", systemImage: "bell.fill")
                    .font(.caption2.weight(.semibold)).foregroundStyle(Theme.lilac.opacity(0.85))
                    .padding(.leading, 6)
            }
            HStack(alignment: .bottom, spacing: 4) {
                Text(model.visibleText(of: m))
                    .font(.callout)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(m.role == .user ? Theme.violet : Color.white.opacity(0.1), in: .rect(cornerRadius: 18))
                    .foregroundStyle(.white)
                    .textSelection(.enabled)
                if m.role == .yuki && model.revealing?.id != m.id && m.id == model.messages.last(where: { $0.role == .yuki })?.id {
                    // C3: visible ⋯ on every Yuki message (also long-press via contextMenu)
                    Menu {
                        Button("Copy", systemImage: "doc.on.doc") { UIPasteboard.general.string = m.text }
                        Button("Report", systemImage: "flag") { reporting = m }
                    } label: {
                        Image(systemName: "ellipsis").font(.footnote.weight(.bold)).foregroundStyle(Theme.textSecondary)
                            .frame(width: 44, height: 44).contentShape(.rect)
                    }
                    .accessibilityLabel("Message actions")
                }
            }
            .contextMenu {
                Button("Copy", systemImage: "doc.on.doc") { UIPasteboard.general.string = m.text }
                if m.role == .yuki { Button("Report", systemImage: "flag") { reporting = m } }
            }
            if let note = m.savedNote {
                Label("Saved to memory · \(note)", systemImage: "moon.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(red: 0.78, green: 0.76, blue: 1))
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Color(red: 0.42, green: 0.38, blue: 0.89).opacity(0.22), in: .rect(cornerRadius: 12))
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: m.role == .user ? .trailing : .leading)
    }

    private var chipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.chips, id: \.self) { c in
                    Button(c) { Task { await model.sendChip(c) } }
                        .font(.subheadline.weight(.medium)).foregroundStyle(.white)
                        .padding(.horizontal, 14).frame(minHeight: 36)
                        .glassEffect(.regular.interactive(), in: .capsule)
                }
            }
            .padding(.horizontal, 12)
        }
    }

    private var composer: some View {
        HStack(spacing: 8) {
            Button {} label: { Image(systemName: "plus").frame(width: 40, height: 40) }
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("Add")
            HStack {
                TextField("Message", text: $model.draft)
                    .submitLabel(.send)
                    .onSubmit { Task { await model.send() } }
                Button { Task { await model.send() } } label: {
                    Image(systemName: "arrow.up").font(.subheadline.weight(.bold))
                        .frame(width: 30, height: 30)
                        .background(model.draft.isEmpty ? Color.white.opacity(0.14) : Theme.moon, in: .circle)
                        .foregroundStyle(model.draft.isEmpty ? Theme.textTertiary : Theme.ink)
                        .animation(.easeOut(duration: 0.15), value: model.draft.isEmpty)
                }
                .disabled(model.draft.isEmpty || model.busy)
                .accessibilityLabel("Send")
            }
            .padding(.leading, 16).padding(.trailing, 5).frame(height: 40)
            .glassEffect(.regular, in: .capsule)
        }
        .foregroundStyle(.white)
    }

    private func blinkLoop() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Double.random(in: 2...5)))
            await model.blink()
            if Double.random(in: 0...1) < 0.15 {
                try? await Task.sleep(for: .milliseconds(160))
                await model.blink()
            }
        }
    }
}

private struct TypingDots: View {
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { i in
                Circle().fill(.white.opacity(0.5)).frame(width: 7, height: 7)
                    .phaseAnimator([0.3, 1]) { c, o in c.opacity(o) } animation: { _ in .easeInOut(duration: 0.5).delay(Double(i) * 0.15) }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(Color.white.opacity(0.1), in: .rect(cornerRadius: 18))
        .accessibilityLabel("Yuki is typing")
    }
}
