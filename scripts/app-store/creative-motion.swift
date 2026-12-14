// App Store creative assets (product page header / search results / universal) without app screens:
// cards, receipts, coins and December calendar pages drift upward while Apple's safe area shows
// salary → spending → refund. The animation loops seamlessly.
// Usage:
//   creative-motion <width> <height> <safeX> <safeY> <safeW> <safeH> --still <phase 0..1> <output.png>
//   creative-motion <width> <height> <safeX> <safeY> <safeW> <safeH> --video <seconds> <fps> | ffmpeg -f rawvideo -pix_fmt bgra ...
// Safe areas (top-left origin): https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications/
import AppKit

let a = CommandLine.arguments
guard a.count >= 9 else {
    FileHandle.standardError.write("usage: creative-motion <w> <h> <safeX> <safeY> <safeW> <safeH> --still <phase> <out.png> | --video <seconds> <fps>\n".data(using: .utf8)!)
    exit(1)
}
let n = a[1...6].compactMap { Double($0) }
let (W, H) = (CGFloat(n[0]), CGFloat(n[1]))
let safe = NSRect(x: n[2], y: n[1] - n[3] - n[5], width: n[4], height: n[5])
let unit = min(safe.width / 1646, safe.height / 661)

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: r, green: g, blue: b, alpha: a) }
let ink = rgb(0.07, 0.08, 0.12)
let gray = rgb(0.45, 0.48, 0.56)
let accent = rgb(0.19, 0.42, 0.96)
let refund = rgb(0.10, 0.65, 0.42)
let palette = [accent, rgb(0.45, 0.36, 0.95), rgb(0.12, 0.70, 0.78), rgb(0.98, 0.55, 0.25)]

struct Floater { var kind: Int; var x, y0, size, spin, tilt, alpha: CGFloat; var laps: Int; var color: NSColor }
var seed: UInt64 = 7
func rnd() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 33) / CGFloat(1 << 31) }
let canvas = H / 1646
let floaters: [Floater] = (0..<Int(24 * W / 3840)).map { i in
    Floater(kind: i % 4, x: rnd() * W, y0: rnd(), size: (80 + rnd() * 100) * canvas * 1.6,
            spin: rnd() * .pi * 2, tilt: (rnd() - 0.5) * 50, alpha: 0.25 + rnd() * 0.35,
            laps: 1 + Int(rnd() * 2), color: palette[Int(rnd() * 4) % 4])
}

func text(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor) -> NSAttributedString {
    NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color])
}
func won(_ v: Double) -> String {
    let f = NumberFormatter(); f.numberStyle = .decimal
    return f.string(from: NSNumber(value: Int(v)))! + "원"
}
func man(_ v: CGFloat) -> String { won(Double(v).rounded()).replacingOccurrences(of: "원", with: "만원") }
func smooth(_ t: CGFloat) -> CGFloat { let c = min(max(t, 0), 1); return c * c * (3 - 2 * c) }

func drawFloater(_ f: Floater, phase: CGFloat) {
    let span = H + f.size * 2
    let y = (f.y0 + phase * CGFloat(f.laps)).truncatingRemainder(dividingBy: 1) * span - f.size
    let x = f.x + sin(phase * .pi * 2 + f.spin) * 40 * canvas
    let angle = f.tilt + sin(phase * .pi * 2 * CGFloat(f.laps) + f.spin) * 10
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform(); t.translateX(by: x, yBy: y); t.rotate(byDegrees: angle); t.concat()
    let s = f.size
    switch f.kind {
    case 0: // card
        let r = NSRect(x: -s * 0.8, y: -s / 2, width: s * 1.6, height: s)
        f.color.withAlphaComponent(f.alpha).setFill()
        NSBezierPath(roundedRect: r, xRadius: s * 0.12, yRadius: s * 0.12).fill()
        NSColor.white.withAlphaComponent(0.55 * f.alpha).setFill()
        NSBezierPath(roundedRect: NSRect(x: -s * 0.62, y: s * 0.02, width: s * 0.28, height: s * 0.2), xRadius: s * 0.04, yRadius: s * 0.04).fill()
        NSBezierPath(rect: NSRect(x: -s * 0.62, y: -s * 0.3, width: s * 0.9, height: s * 0.07)).fill()
    case 1: // coin
        refund.withAlphaComponent(f.alpha).setFill()
        NSBezierPath(ovalIn: NSRect(x: -s / 2, y: -s / 2, width: s, height: s)).fill()
        let w = text("₩", s * 0.55, .heavy, NSColor.white.withAlphaComponent(min(1, f.alpha + 0.3)))
        w.draw(at: NSPoint(x: -w.size().width / 2, y: -w.size().height / 2))
    case 3: // December calendar page: year-end is the last chance to spend for the deduction
        let r = NSRect(x: -s * 0.45, y: -s * 0.5, width: s * 0.9, height: s)
        let page = NSBezierPath(roundedRect: r, xRadius: s * 0.1, yRadius: s * 0.1)
        NSGraphicsContext.saveGraphicsState()
        page.addClip()
        NSColor.white.withAlphaComponent(min(1, f.alpha + 0.35)).setFill(); r.fill()
        rgb(0.95, 0.33, 0.30, min(1, f.alpha + 0.3)).setFill()
        NSRect(x: r.minX, y: r.maxY - s * 0.26, width: r.width, height: s * 0.26).fill()
        NSGraphicsContext.restoreGraphicsState()
        let dec = text("DEC", s * 0.15, .heavy, NSColor.white)
        dec.draw(at: NSPoint(x: -dec.size().width / 2, y: r.maxY - s * 0.13 - dec.size().height / 2))
        let day = text("12", s * 0.5, .heavy, ink.withAlphaComponent(min(1, f.alpha + 0.35)))
        day.draw(at: NSPoint(x: -day.size().width / 2, y: r.minY + (s * 0.74 - day.size().height) / 2))
    default: // receipt
        let r = NSRect(x: -s * 0.38, y: -s * 0.55, width: s * 0.76, height: s * 1.1)
        NSColor.white.withAlphaComponent(f.alpha + 0.2).setFill()
        NSBezierPath(roundedRect: r, xRadius: s * 0.05, yRadius: s * 0.05).fill()
        f.color.withAlphaComponent(f.alpha * 0.8).setFill()
        for i in 0..<4 { NSBezierPath(rect: NSRect(x: -s * 0.26, y: s * (0.32 - CGFloat(i) * 0.2), width: s * (i == 3 ? 0.3 : 0.52), height: s * 0.06)).fill() }
    }
    NSGraphicsContext.restoreGraphicsState()
}

// The app in one line: salary → spending → refund. The three cards light up in turn, hold, then all
// values rewind to 0 together so the last frame flows into the first.
let violet = rgb(0.45, 0.36, 0.95)
func fit(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor, width: CGFloat) -> NSAttributedString {
    let t = text(s, size, weight, color)
    return t.size().width <= width ? t : text(s, size * width / t.size().width, weight, color)
}
func roundedBar(_ r: NSRect, _ color: NSColor) {
    color.setFill(); NSBezierPath(roundedRect: r, xRadius: r.height / 2, yRadius: r.height / 2).fill()
}
func coin(at c: NSPoint, size: CGFloat, alpha: CGFloat) {
    refund.withAlphaComponent(alpha).setFill()
    NSBezierPath(ovalIn: NSRect(x: c.x - size / 2, y: c.y - size / 2, width: size, height: size)).fill()
    let w = text("₩", size * 0.55, .heavy, NSColor.white.withAlphaComponent(alpha))
    w.draw(at: NSPoint(x: c.x - w.size().width / 2, y: c.y - w.size().height / 2))
}

func drawFlow(phase: CGFloat) {
    let rewind = 1 - smooth((phase - 0.88) / 0.12)
    let s1 = smooth((phase - 0.02) / 0.18) * rewind
    let s2 = smooth((phase - 0.27) / 0.20) * rewind
    let s3 = smooth((phase - 0.55) / 0.20) * rewind
    let a1 = smooth((phase - 0.20) / 0.06) * rewind
    let a2 = smooth((phase - 0.48) / 0.06) * rewind

    let arrowW = 120 * unit
    let cardW = (safe.width - 40 * unit - arrowW * 2) / 3
    let cardH = min(safe.height - 60 * unit, cardW * 1.2)
    let y0 = safe.midY - cardH / 2
    let cards = (0..<3).map { NSRect(x: safe.minX + 20 * unit + CGFloat($0) * (cardW + arrowW), y: y0, width: cardW, height: cardH) }
    let pad = 44 * unit

    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.13)
    shadow.shadowBlurRadius = 50 * unit
    shadow.shadowOffset = NSSize(width: 0, height: -14 * unit)
    for c in cards {
        NSGraphicsContext.saveGraphicsState(); shadow.set()
        NSColor.white.setFill(); NSBezierPath(roundedRect: c, xRadius: 48 * unit, yRadius: 48 * unit).fill()
        NSGraphicsContext.restoreGraphicsState()
    }

    for (i, lit) in [a1, a2].enumerated() {
        let x = cards[i].maxX + arrowW / 2, y = safe.midY, w = arrowW * 0.42
        let path = NSBezierPath(); path.lineWidth = 16 * unit; path.lineCapStyle = .round; path.lineJoinStyle = .round
        path.move(to: NSPoint(x: x - w, y: y)); path.line(to: NSPoint(x: x + w, y: y))
        path.move(to: NSPoint(x: x + w * 0.35, y: y + w * 0.6)); path.line(to: NSPoint(x: x + w, y: y)); path.line(to: NSPoint(x: x + w * 0.35, y: y - w * 0.6))
        gray.withAlphaComponent(0.25).blended(withFraction: lit, of: accent)!.setStroke(); path.stroke()
    }

    let steps: [(String, NSColor, CGFloat, String)] = [
        ("연봉", accent, s1, man(s1 * 5_500)),
        ("지출", violet, s2, "+" + man(s2 * 1_770)),
        ("환급", refund, s3, "+" + won((Double(s3 * 577_500) / 100).rounded() * 100)),
    ]
    for (i, (name, color, v, value)) in steps.enumerated() {
        let c = cards[i], on = 0.35 + 0.65 * min(1, v * 4)
        let pill = text(name, 44 * unit, .bold, NSColor.white)
        let pr = NSRect(x: c.minX + pad, y: c.maxY - pad - pill.size().height - 16 * unit,
                        width: pill.size().width + 48 * unit, height: pill.size().height + 16 * unit)
        roundedBar(pr, color.withAlphaComponent(on))
        pill.draw(at: NSPoint(x: pr.minX + 24 * unit, y: pr.minY + 8 * unit))
        let big = fit(value, 96 * unit, .heavy, (i == 2 ? refund : ink).withAlphaComponent(on), width: c.width - pad * 2)
        big.draw(at: NSPoint(x: c.minX + pad, y: c.midY - big.size().height / 2))

        let bar = NSRect(x: c.minX + pad, y: c.minY + pad + 40 * unit, width: c.width - pad * 2, height: 26 * unit)
        roundedBar(bar, gray.withAlphaComponent(0.14))
        if v > 0.001 { roundedBar(NSRect(x: bar.minX, y: bar.minY, width: max(bar.height, bar.width * v), height: bar.height), color) }
        if i == 1 { // deduction threshold on the spending bar
            let tx = bar.minX + bar.width * 0.45
            let tick = NSBezierPath(); tick.lineWidth = 5 * unit
            tick.move(to: NSPoint(x: tx, y: bar.minY - 10 * unit)); tick.line(to: NSPoint(x: tx, y: bar.maxY + 10 * unit))
            ink.withAlphaComponent(0.55).setStroke(); tick.stroke()
            let l = text("혜택 시작", 30 * unit, .semibold, gray)
            l.draw(at: NSPoint(x: tx - l.size().width / 2, y: bar.minY - 14 * unit - l.size().height))
        }
    }

    for j in 0..<5 { // coins pop out of the refund card
        let t = min(max((s3 * 1.3 - CGFloat(j) * 0.12) / 0.6, 0), 1)
        guard t > 0, t < 1 else { continue }
        let x = cards[2].midX + (CGFloat(j) - 2) * cardW * 0.2
        coin(at: NSPoint(x: x, y: cards[2].maxY - 20 * unit + t * 170 * unit), size: 90 * unit, alpha: sin(t * .pi))
    }
}

let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: Int(W) * 4, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
let background = NSGradient(starting: rgb(0.95, 0.97, 1), ending: rgb(0.84, 0.89, 1))!
func render(_ phase: CGFloat) {
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    background.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
    for f in floaters { drawFloater(f, phase: phase) }
    drawFlow(phase: phase)
    NSGraphicsContext.current = nil
}

if a[7] == "--still" {
    render(CGFloat(Double(a[8])!))
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[9]))
} else {
    let frames = Int(Double(a[8])! * Double(a[9])!)
    let out = FileHandle.standardOutput
    for i in 0..<frames {
        autoreleasepool {
            render(CGFloat(i) / CGFloat(frames))
            out.write(Data(bytesNoCopy: ctx.data!, count: Int(W) * Int(H) * 4, deallocator: .none))
        }
    }
}
