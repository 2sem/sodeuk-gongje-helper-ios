// App Store creative assets (product page header / search results / universal) without app screens:
// cards, receipts, coins and December calendar pages drift upward while a chart in Apple's safe area shows spending crossing the
// deduction threshold and the refund growing. The animation loops seamlessly.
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

// Refund vs spending: nothing until the threshold, then linear up to the cap.
let (t1, t2) = (CGFloat(0.32), CGFloat(0.78))
func curve(_ x: CGFloat) -> CGFloat { min(max((x - t1) / (t2 - t1), 0), 1) }

func drawChart(phase: CGFloat) {
    let card = safe.insetBy(dx: 20 * unit, dy: 20 * unit)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.14)
    shadow.shadowBlurRadius = 60 * unit
    shadow.shadowOffset = NSSize(width: 0, height: -16 * unit)
    NSGraphicsContext.saveGraphicsState(); shadow.set()
    NSColor.white.setFill()
    NSBezierPath(roundedRect: card, xRadius: 56 * unit, yRadius: 56 * unit).fill()
    NSGraphicsContext.restoreGraphicsState()

    // spending runs up over the first 70% of the loop, holds, then rewinds to 0 so the loop is seamless
    let q = smooth(phase / 0.7) * (1 - smooth((phase - 0.86) / 0.14))
    let pad = 64 * unit
    let label = text("돌려받는 돈", 46 * unit, .semibold, gray)
    let amount = text("+" + won((Double(curve(q) * 577_500) / 100).rounded() * 100), 104 * unit, .heavy, refund)
    let top = card.maxY - pad
    label.draw(at: NSPoint(x: card.minX + pad, y: top - label.size().height))
    amount.draw(at: NSPoint(x: card.minX + pad, y: top - label.size().height - amount.size().height))
    let spentLabel = text("더 쓴 돈", 46 * unit, .semibold, gray)
    spentLabel.draw(at: NSPoint(x: card.maxX - pad - spentLabel.size().width, y: top - spentLabel.size().height))
    let spent = text(won((Double(q * 30_000_000) / 10_000).rounded() * 10_000), 70 * unit, .bold, ink)
    spent.draw(at: NSPoint(x: card.maxX - pad - spent.size().width, y: top - spentLabel.size().height - spent.size().height - 14 * unit))

    let tickH = text("최대", 34 * unit, .semibold, gray).size().height
    let plotBottom = card.minY + pad * 0.7 + tickH + 12 * unit
    let plotTop = top - label.size().height - amount.size().height - 40 * unit
    let plot = NSRect(x: card.minX + pad, y: plotBottom, width: card.width - pad * 2, height: plotTop - plotBottom)
    func pt(_ x: CGFloat) -> NSPoint { NSPoint(x: plot.minX + x * plot.width, y: plot.minY + curve(x) * plot.height) }

    gray.withAlphaComponent(0.25).setStroke()
    let axis = NSBezierPath(); axis.lineWidth = 4 * unit
    axis.move(to: NSPoint(x: plot.minX, y: plot.minY)); axis.line(to: NSPoint(x: plot.maxX, y: plot.minY)); axis.stroke()
    for (x, s) in [(t1, "혜택 시작"), (t2, "최대")] {
        let dash = NSBezierPath(); dash.lineWidth = 3 * unit
        dash.setLineDash([14 * unit, 12 * unit], count: 2, phase: 0)
        dash.move(to: NSPoint(x: plot.minX + x * plot.width, y: plot.minY))
        dash.line(to: NSPoint(x: plot.minX + x * plot.width, y: plot.maxY)); dash.stroke()
        let l = text(s, 34 * unit, .semibold, gray)
        l.draw(at: NSPoint(x: plot.minX + x * plot.width - l.size().width / 2, y: plot.minY - 12 * unit - l.size().height))
    }

    let steps = 120
    let full = NSBezierPath(); full.lineWidth = 10 * unit; full.lineCapStyle = .round; full.lineJoinStyle = .round
    full.move(to: pt(0)); for i in 1...steps { full.line(to: pt(CGFloat(i) / CGFloat(steps))) }
    gray.withAlphaComponent(0.18).setStroke(); full.stroke()

    guard q > 0.001 else { return }
    let done = NSBezierPath(); done.lineWidth = 12 * unit; done.lineCapStyle = .round; done.lineJoinStyle = .round
    let area = NSBezierPath(); area.move(to: NSPoint(x: plot.minX, y: plot.minY))
    let k = max(1, Int(CGFloat(steps) * q))
    for i in 0...k {
        let p = pt(q * CGFloat(i) / CGFloat(k))
        if i == 0 { done.move(to: p) } else { done.line(to: p) }
        area.line(to: p)
    }
    area.line(to: NSPoint(x: pt(q).x, y: plot.minY)); area.close()
    NSGradient(starting: refund.withAlphaComponent(0.28), ending: refund.withAlphaComponent(0.02))!.draw(in: area, angle: -90)
    accent.setStroke(); done.stroke()
    let dot = pt(q), r = 22 * unit
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: dot.x - r * 1.5, y: dot.y - r * 1.5, width: r * 3, height: r * 3)).fill()
    accent.setFill()
    NSBezierPath(ovalIn: NSRect(x: dot.x - r, y: dot.y - r, width: r * 2, height: r * 2)).fill()
}

let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: Int(W) * 4, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
let background = NSGradient(starting: rgb(0.95, 0.97, 1), ending: rgb(0.84, 0.89, 1))!
func render(_ phase: CGFloat) {
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    background.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
    for f in floaters { drawFloater(f, phase: phase) }
    drawChart(phase: phase)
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
