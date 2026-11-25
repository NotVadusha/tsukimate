// Usage: frame-empty.swift <out.png>: the iPhone 17 Simulator chrome with a transparent screen.
import AppKit
let C = "/Library/Developer/DeviceKit/Chrome/phone11.devicechrome/Contents/Resources/"
let maskPath = "/Library/Developer/CoreSimulator/Profiles/DeviceTypes/iPhone 17.simdevicetype/Contents/Resources/4E5532ED-1470-47D1-BDF4-7AA90C26957A.pdf"
let k: CGFloat = 3, pad: CGFloat = 9, border: CGFloat = 17
let W: CGFloat = 436 + pad*2, H: CGFloat = 908
func img(_ n: String) -> NSImage { NSImage(contentsOfFile: C + n + ".pdf")! }
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W*k), pixelsHigh: Int(H*k), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
let ctx = NSGraphicsContext(bitmapImageRep: rep)!; NSGraphicsContext.current = ctx
let cg = ctx.cgContext; cg.scaleBy(x: k, y: k); cg.translateBy(x: 0, y: H); cg.scaleBy(x: 1, y: -1) // top-left origin
ctx.cgContext.interpolationQuality = .high
func draw(_ i: NSImage, _ r: CGRect) { i.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil) }
NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
// side buttons sit under the frame
for (n, x, y) in [("Mute BTN", 8.0, 160.0), ("Vol BTN", 8.0, 221.0), ("Vol BTN", 8.0, 300.0)] { let i = img(n); draw(i, CGRect(x: x, y: y, width: i.size.width, height: i.size.height)) }
let p = img("X_Power BTN"); draw(p, CGRect(x: W - 8 - p.size.width, y: 262, width: p.size.width, height: p.size.height))
draw(img("PhoneComposite"), CGRect(x: pad, y: 0, width: 436, height: 908))
// screen, clipped by the device's framebuffer mask
let screen = CGRect(x: pad + border, y: border, width: 402, height: 874)
let mask = NSImage(contentsOfFile: maskPath)!.cgImage(forProposedRect: nil, context: nil, hints: nil)!

cg.saveGState(); cg.translateBy(x: screen.minX, y: screen.maxY); cg.scaleBy(x: 1, y: -1)
let local = CGRect(origin: .zero, size: screen.size)
cg.clip(to: local, mask: mask); cg.clear(local); cg.restoreGState()
// Dynamic Island: the Simulator's sensor-bar PDF is empty, so draw it at the device size (126x37 pt, 11 pt from the top)
cg.setFillColor(NSColor.black.cgColor)
cg.addPath(CGPath(roundedRect: CGRect(x: screen.midX - 63, y: screen.minY + 11, width: 126, height: 37), cornerWidth: 18.5, cornerHeight: 18.5, transform: nil)); cg.fillPath()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
