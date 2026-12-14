// App Store creative asset (product page header / search results / universal): app icon, name and
// tagline inside Apple's safe area, two tilted phone captures in the side areas.
// Usage: swift creative-asset.swift <icon> <left capture> <right capture> <output> <width> <height> <safeX> <safeY> <safeW> <safeH>
// Safe areas (top-left origin): https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications/
import AppKit

let a = CommandLine.arguments
guard a.count == 11, let icon = NSImage(contentsOfFile: a[1]),
      let left = NSImage(contentsOfFile: a[2]), let right = NSImage(contentsOfFile: a[3]) else {
    FileHandle.standardError.write("usage: creative-asset <icon> <left> <right> <output> <w> <h> <safeX> <safeY> <safeW> <safeH>\n".data(using: .utf8)!)
    exit(1)
}
let n = a[5...].compactMap { Double($0) }
let (W, H) = (n[0], n[1])
let safe = NSRect(x: n[2], y: H - n[3] - n[5], width: n[4], height: n[5])
let unit = min(safe.width / 1646, safe.height / 661)

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let ink = NSColor(srgbRed: 0.07, green: 0.08, blue: 0.12, alpha: 1)
let accent = NSColor(srgbRed: 0.19, green: 0.42, blue: 0.96, alpha: 1)
NSGradient(starting: NSColor(srgbRed: 0.95, green: 0.97, blue: 1, alpha: 1),
           ending: NSColor(srgbRed: 0.84, green: 0.89, blue: 1, alpha: 1))!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)

func phone(_ capture: NSImage, centerX: CGFloat, angle: CGFloat) {
    let sideWidth = safe.minX
    let height = min(H * 0.9, sideWidth * 0.82 * capture.size.height / capture.size.width)
    let width = height * capture.size.width / capture.size.height
    let bezel = width * 0.035
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: centerX, yBy: H * 0.46)
    t.rotate(byDegrees: angle)
    t.concat()
    let body = NSRect(x: -width / 2 - bezel, y: -height / 2 - bezel, width: width + bezel * 2, height: height + bezel * 2)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.22)
    shadow.shadowBlurRadius = width * 0.08
    shadow.shadowOffset = NSSize(width: 0, height: -width * 0.03)
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    ink.setFill()
    NSBezierPath(roundedRect: body, xRadius: width * 0.16, yRadius: width * 0.16).fill()
    NSGraphicsContext.restoreGraphicsState()
    let screen = body.insetBy(dx: bezel, dy: bezel)
    NSBezierPath(roundedRect: screen, xRadius: width * 0.13, yRadius: width * 0.13).addClip()
    capture.draw(in: screen)
    NSGraphicsContext.restoreGraphicsState()
}
phone(left, centerX: safe.minX / 2, angle: 8)
phone(right, centerX: W - safe.minX / 2, angle: -8)

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    return NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                                      .foregroundColor: color, .paragraphStyle: style])
}
let title = text("소득공제도우미", size: 150 * unit, weight: .heavy, color: ink)
let tagline = text("연봉만 넣으면 보이는 연말정산 지출 가이드", size: 60 * unit, weight: .semibold, color: accent)
let iconSize = 220 * unit, gap1 = 44 * unit, gap2 = 26 * unit
let titleH = title.size().height, tagH = tagline.size().height
var y = safe.midY + (iconSize + gap1 + titleH + gap2 + tagH) / 2

y -= iconSize
let iconRect = NSRect(x: safe.midX - iconSize / 2, y: y, width: iconSize, height: iconSize)
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: iconRect, xRadius: iconSize * 0.225, yRadius: iconSize * 0.225).addClip()
icon.draw(in: iconRect)
NSGraphicsContext.restoreGraphicsState()
y -= gap1 + titleH
title.draw(in: NSRect(x: safe.minX, y: y, width: safe.width, height: titleH))
y -= gap2 + tagH
tagline.draw(in: NSRect(x: safe.minX, y: y, width: safe.width, height: tagH))

NSGraphicsContext.current = nil
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[4]))
