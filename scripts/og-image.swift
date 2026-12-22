// Share image (Open Graph, 1200x630): icon, name and tagline on the app's dark gradient, with the
// Reading screenshot in a phone frame on the right.
// Usage: swift scripts/og-image.swift <icon.png> <reading-screenshot.png> <out.png>
import AppKit

let a = CommandLine.arguments
let icon = NSImage(contentsOfFile: a[1])!, shot = NSImage(contentsOfFile: a[2])!
let W = 1200, H = 630
func hex(_ v: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
}
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGradient(starting: hex(0x2C2C54), ending: hex(0x0E0E1F))!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -60)

// Left: icon, name, tagline, call to action.
let iconRect = NSRect(x: 80, y: 370, width: 150, height: 150)
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: iconRect, xRadius: 34, yRadius: 34).addClip()
icon.draw(in: iconRect)
NSGraphicsContext.restoreGraphicsState()
func text(_ s: String, size: CGFloat, weight: NSFont.Weight, alpha: CGFloat, at y: CGFloat) {
    NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                               .foregroundColor: NSColor.white.withAlphaComponent(alpha)])
        .draw(at: NSPoint(x: 80, y: y))
}
text("Drum Rhythm Trainer", size: 60, weight: .heavy, alpha: 1, at: 270)
text("Read, play & master rhythm", size: 34, weight: .medium, alpha: 0.85, at: 220)
text("Reading · Sticking · Ear training · Speed · Fills", size: 24, weight: .regular, alpha: 0.65, at: 160)
text("On the App Store for iPhone", size: 24, weight: .semibold, alpha: 0.9, at: 90)

// Right: the top of the Reading screenshot (caption + phone) in a rounded card, bleeding off the bottom.
let cardW: CGFloat = 330, cardH = cardW * shot.size.height / shot.size.width
let card = NSRect(x: CGFloat(W) - cardW - 70, y: CGFloat(H) - 40 - cardH, width: cardW, height: cardH)
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.5)
shadow.shadowBlurRadius = 40
shadow.shadowOffset = NSSize(width: 0, height: -12)
shadow.set()
NSColor.black.setFill()
NSBezierPath(roundedRect: card, xRadius: 28, yRadius: 28).fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: card, xRadius: 28, yRadius: 28).addClip()
shot.draw(in: card)
NSGraphicsContext.restoreGraphicsState()

let cg = rep.cgImage!
let opaque = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
opaque.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
try! NSBitmapImageRep(cgImage: opaque.makeImage()!).representation(using: .png, properties: [:])!
    .write(to: URL(fileURLWithPath: a[3]))
