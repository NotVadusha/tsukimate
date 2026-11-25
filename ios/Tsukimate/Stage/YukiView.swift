import SwiftUI

/// Draws the current pose plus its face overlays and contact shadow. One replaceable view (a Rive view later).
struct YukiView: View {
    let model: StageModel
    let layout: StageLayout
    let sheetTop: CGFloat
    var room: RoomTime = .night
    private let art = StageArt.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let pose = model.shownPose
        ZStack(alignment: .topLeading) {
            if pose.isLedge {
                ledge(pose)
            } else {
                shadow(for: pose)
                standing(pose)
            }
        }
        .frame(width: layout.size.width, height: layout.size.height, alignment: .topLeading)
        .animation(reduceMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.35, dampingFraction: 0.6), value: pose)
        .accessibilityElement()
        .accessibilityLabel("Yuki, \(pose.rawValue)")
    }

    /// Contact shadow, two layers tinted to the rug and multiplied (not a black blob):
    /// a soft ambient pool pushed slightly right (lamp is on the left), and a tight dark contact under the feet.
    private func shadow(for pose: Pose) -> some View {
        let k = layout.size.height / 852 * depth
        let sitting = pose == .write || pose == .calm || pose == .asleep
        let airborne = pose == .happy
        let w = layout.shadowWidth * depth * (sitting ? 1.5 : airborne ? 0.62 : 0.9)
        let tint = Color(red: 0.22, green: 0.10, blue: 0.30)
        let day = room == .day
        return ZStack {
            // ambient pool: night lamp is left → push right; day light comes from the window behind → toward the viewer
            Ellipse().fill(tint.opacity(airborne ? 0.2 : day ? 0.28 : 0.38))
                .frame(width: w, height: (sitting ? 30 : day ? 24 : 20) * k)
                .blur(radius: 7 * k)
                .offset(x: day ? 0 : 10 * k, y: day ? 5 * k : 2 * k)
            if !airborne {
                if sitting {
                    Ellipse().fill(tint.opacity(0.6)).frame(width: w * 0.78, height: 12 * k).blur(radius: 2.5 * k)
                } else {
                    // one tight contact under each sole, not a smear between the feet
                    HStack(spacing: w * 0.04) {
                        Ellipse().fill(tint.opacity(0.62)).frame(width: w * 0.24, height: 6 * k)
                        Ellipse().fill(tint.opacity(0.62)).frame(width: w * 0.24, height: 6 * k)
                    }
                    .blur(radius: 1.8 * k)
                }
            }
        }
        .blendMode(.multiply)
        .position(x: layout.size.width / 2, y: floorY - 2 * k)
        .animation(.easeOut(duration: 0.25), value: pose)
    }

    /// Where her feet go: the rug normally; further back on the floor when the sheet rises over the rug.
    private var floorY: CGFloat { min(layout.floorY, sheetTop - 14 * layout.size.height / 852) }
    /// Depth scale: further back = a little smaller (floor line of the room art is at ~486/852).
    private var depth: CGFloat {
        let k = layout.size.height / 852
        let t = (floorY - 486 * k) / ((592 - 486) * k)
        return 0.78 + 0.22 * min(max(t, 0), 1)
    }

    private func standing(_ pose: Pose) -> some View {
        let w = layout.poseWidth * depth, h = layout.poseHeight * depth
        let top = floorY - h * art.floorFraction(pose)
        return ZStack(alignment: .topLeading) {
            Image("pose-\(pose.rawValue)").resizable().interpolation(.high)
            if room == .night {
                // warm lamp light from the left, only on her pixels
                LinearGradient(colors: [Color(red: 1, green: 0.75, blue: 0.45).opacity(0.22), .clear], startPoint: .leading, endPoint: .center)
                    .blendMode(.softLight)
                    .mask(Image("pose-\(pose.rawValue)").resizable())
            }
            overlays(for: pose, size: CGSize(width: w, height: h))
        }
        .frame(width: w, height: h)
        .breathing(enabled: !reduceMotion && pose != .happy)
        .id(pose) // fresh view per pose → crossfade + squash transition
        .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.96, anchor: .bottom)), removal: .opacity))
        .position(x: layout.size.width / 2, y: top + h / 2)
    }

    @ViewBuilder
    private func overlays(for pose: Pose, size: CGSize) -> some View {
        let set = art.overlays[pose] ?? [:]
        if model.blinking, let o = set["blink"] { patch(o, in: size) }
        if pose == .talk {
            if model.mouthFrame == 0, let o = set["mouth-closed"] { patch(o, in: size) }
            if model.mouthFrame == 1, let o = set["mouth-half"] { patch(o, in: size) }
            // frame 2 = the open mouth already in the pose art
        }
    }

    private func patch(_ o: Overlay, in size: CGSize) -> some View {
        Image(o.name).resizable()
            .frame(width: o.rect.width * size.width, height: o.rect.height * size.height)
            .offset(x: o.rect.minX * size.width, y: o.rect.minY * size.height)
    }

    private func ledge(_ pose: Pose) -> some View {
        let s = layout.ledgeSize
        let top = layout.ledgeTop(edgeFraction: art.edge[pose] ?? 0.73, sheetTop: sheetTop)
        return Image("pose-\(pose.rawValue)").resizable()
            .frame(width: s, height: s)
            .id(pose)
            .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .bottom)).animation(.easeOut(duration: 0.28)))
            .position(x: layout.size.width / 2, y: top + s / 2)
    }
}

private struct Breathing: ViewModifier {
    let enabled: Bool
    func body(content: Content) -> some View {
        if enabled {
            content.phaseAnimator([1.0, 1.012]) { view, s in
                view.scaleEffect(x: 1, y: s, anchor: .bottom)
            } animation: { _ in .easeInOut(duration: 1.75) }
        } else {
            content
        }
    }
}

private extension View {
    func breathing(enabled: Bool) -> some View { modifier(Breathing(enabled: enabled)) }
}
