import SwiftUI

/// C1 Home: Yuki on stage + the always-open thread sheet (`design/stage-v1.md`).
struct HomeView: View {
    @State var model: StageModel
    @Environment(Router.self) private var router
    @Environment(AppState.self) private var app
    @State private var drag: CGFloat = 0
    @State private var keyboard: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let full = CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom)
            let layout = StageLayout(size: full)
            let rest = layout.sheetTop(model.detent)
            let peekHeight = full.height - layout.sheetTop(.peek)
            // keyboard up: keep the peek-sized sheet above the keyboard; she leans on its edge
            let sheetBottom = full.height - keyboard
            let sheetTop = keyboard > 0
                ? min(rest, sheetBottom - peekHeight + geo.safeAreaInsets.bottom)
                : min(max(rest + drag, layout.sheetTop(.medium)), layout.sheetTop(.peek))

            ZStack(alignment: .topLeading) {
                room(layout)
                YukiView(model: model, layout: layout, sheetTop: sheetTop).allowsHitTesting(false)
                if let note = model.note { memoryNote(note, layout: layout) }
                topBar.padding(.top, geo.safeAreaInsets.top + 4).padding(.horizontal, 16)
                sheet(layout: layout, top: sheetTop, bottom: sheetBottom, bottomInset: keyboard > 0 ? 0 : geo.safeAreaInsets.bottom)
            }
            .frame(width: full.width, height: full.height)
            .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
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
            Color(red: 0.42, green: 0.29, blue: 0.47)
            Image("room-night").resizable().scaledToFill()
                .frame(height: layout.size.height)
                .offset(y: layout.roomOffsetY)
            LinearGradient(colors: [Color.black.opacity(0.35), .clear], startPoint: .top, endPoint: .center)
                .frame(height: 160)
        }
        .frame(width: layout.size.width, height: layout.size.height)
        .clipped()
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
                    .background(.white.opacity(0.22), in: .rect(cornerRadius: 6))
                    .accessibilityLabel("A I companion")
            }
            .padding(.horizontal, 16).frame(height: 44)
            .glassEffect(.regular, in: .capsule)
            Spacer()
            Button { router.open(.yuki) } label: { Image(systemName: "info.circle").frame(width: 44, height: 44) }
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("About Yuki")
        }
        .foregroundStyle(.white)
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
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(model.messages) { m in bubble(m).id(m.id) }
                        if model.pose == .think { TypingDots().frame(maxWidth: .infinity, alignment: .leading) }
                    }
                    .padding(.horizontal, 12)
                }
                .defaultScrollAnchor(.bottom)
                .onChange(of: model.messages.count) { _, _ in withAnimation { proxy.scrollTo(model.messages.last?.id, anchor: .bottom) } }
            }
            composer.padding(.horizontal, 12).padding(.bottom, max(bottomInset, 12))
        }
        .frame(width: layout.size.width - 16, height: bottom - top - 8)
        // bottom corners follow the screen's corner radius (concentric with the device), never less than 34 pt
        .background {
            let shape = ConcentricRectangle(corners: .concentric(minimum: 34), isUniform: false)
            ZStack { shape.fill(.ultraThinMaterial); shape.fill(Color(red: 0.09, green: 0.08, blue: 0.18).opacity(0.9)) }
        }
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

    private func bubble(_ m: Message) -> some View {
        VStack(alignment: m.role == .user ? .trailing : .leading, spacing: 6) {
            Text(model.visibleText(of: m))
                .font(.callout)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(m.role == .user ? Color(red: 0.42, green: 0.38, blue: 0.89) : Color.white.opacity(0.1), in: .rect(cornerRadius: 18))
                .foregroundStyle(.white)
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
                        .background(Color(red: 0.96, green: 0.77, blue: 0.26), in: .circle)
                        .foregroundStyle(Color(red: 0.11, green: 0.11, blue: 0.22))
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
