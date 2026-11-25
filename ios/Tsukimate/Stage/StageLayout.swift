import CoreGraphics

/// Stage geometry, from the approved mock-up (`design/stage-v1.md` §5, 393×852 reference).
/// Everything scales with screen height so the feet stay on the painted rug on any iPhone.
struct StageLayout: Equatable {
    let size: CGSize
    private static let ref: CGFloat = 852

    private var k: CGFloat { size.height / Self.ref }
    /// Room art (1445×2556) is height-fit and shifted up so the floor and rug sit above the sheet.
    var roomOffsetY: CGFloat { -140 * k }
    var floorY: CGFloat { 592 * k }
    var poseHeight: CGFloat { 440 * k }
    var poseWidth: CGFloat { poseHeight * 2 / 3 }
    var ledgeSize: CGFloat { 290 * k }
    var shadowWidth: CGFloat { 160 * k }

    /// Extra rise of the peek sheet while quick-reply chips are shown (she leans on the edge).
    var chipsRise: CGFloat { 96 * k }

    func sheetTop(_ detent: SheetDetent) -> CGFloat {
        switch detent {
        case .peek: 628 * k
        case .medium: 376 * k
        }
    }

    /// Top of a standing/sitting pose image so its floor fraction lands on `floorY`.
    func poseTop(floorFraction f: CGFloat) -> CGFloat { floorY - poseHeight * f }

    /// Top of a ledge pose image so its edge line lands on the sheet's top edge.
    func ledgeTop(edgeFraction f: CGFloat, sheetTop: CGFloat) -> CGFloat { sheetTop - ledgeSize * f }
}
