import Foundation
import CoreGraphics

/// Pre-made poses. Code swaps them on app events; nothing is generated at runtime.
enum Pose: String, CaseIterable, Sendable {
    case idle, listen, think, talk, happy, write, asleep, calm, wave
    /// Ledge poses: drawn empty below one line that is pinned to the thread sheet's top edge.
    case lean, climb

    var isLedge: Bool { self == .lean || self == .climb }
}

/// Face overlay drawn over a pose (blink, mouth shapes).
struct Overlay: Sendable, Equatable {
    let name: String
    /// Rect as a fraction of the pose image.
    let rect: CGRect
}

/// Layout data that ships with the art (`poses.json`, `overlays.json`).
struct StageArt: Sendable {
    /// Fraction of image height where feet/seat touch the floor.
    let floor: [Pose: CGFloat]
    /// Fraction of image height where the sheet edge goes (ledge poses).
    let edge: [Pose: CGFloat]
    /// Overlays by pose, e.g. `.talk: ["blink": …, "mouth-closed": …]`.
    let overlays: [Pose: [String: Overlay]]

    static let shared: StageArt = {
        do { return try StageArt(bundle: .main) } catch { fatalError("Stage art metadata missing: \(error)") }
    }()

    init(floor: [Pose: CGFloat], edge: [Pose: CGFloat], overlays: [Pose: [String: Overlay]]) {
        self.floor = floor; self.edge = edge; self.overlays = overlays
    }

    init(bundle: Bundle) throws {
        try self.init(
            posesJSON: Data(contentsOf: bundle.url(forResource: "poses", withExtension: "json")!),
            overlaysJSON: Data(contentsOf: bundle.url(forResource: "overlays", withExtension: "json")!)
        )
    }

    init(posesJSON: Data, overlaysJSON: Data) throws {
        let poses = try JSONSerialization.jsonObject(with: posesJSON) as? [String: Any] ?? [:]
        var floor: [Pose: CGFloat] = [:], edge: [Pose: CGFloat] = [:]
        for (key, value) in poses {
            guard let pose = Pose(rawValue: key), let dict = value as? [String: Any] else { continue }
            if let f = dict["floor"] as? Double { floor[pose] = f }
            if let e = dict["edge"] as? Double { edge[pose] = e }
        }
        let ovs = try JSONSerialization.jsonObject(with: overlaysJSON) as? [String: Any] ?? [:]
        var overlays: [Pose: [String: Overlay]] = [:]
        for (name, value) in ovs {
            guard let d = value as? [String: Any], let poseName = d["pose"] as? String, let pose = Pose(rawValue: poseName),
                  let x = d["x"] as? Double, let y = d["y"] as? Double, let w = d["w"] as? Double, let h = d["h"] as? Double
            else { continue }
            let kind = String(name.dropFirst(poseName.count + 1)) // "talk-mouth-half" -> "mouth-half"
            overlays[pose, default: [:]][kind] = Overlay(name: "ov-\(name)", rect: CGRect(x: x, y: y, width: w, height: h))
        }
        self.init(floor: floor, edge: edge, overlays: overlays)
    }

    func floorFraction(_ pose: Pose) -> CGFloat { floor[pose] ?? 0.98 }
}
