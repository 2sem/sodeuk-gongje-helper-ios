// Puts a headline above a simulator capture for the App Store (1320×2868, 6.9" iPhone).
// Usage: swift frame-screenshot.swift <capture.png> <output.png> <title> <subtitle>
// Use "\n" in the title for a line break.
import AppKit

let args = CommandLine.arguments
guard args.count == 5 else {
    FileHandle.standardError.write("usage: frame-screenshot <capture> <output> <title> <subtitle>\n".data(using: .utf8)!)
    exit(1)
}
let (inputPath, outputPath, title, subtitle) = (args[1], args[2], args[3].replacingOccurrences(of: "\\n", with: "\n"), args[4])

let width = 1320, height = 2868
let background = NSColor(srgbRed: 0.93, green: 0.95, blue: 1.0, alpha: 1)
let accent = NSColor(srgbRed: 0.19, green: 0.42, blue: 0.96, alpha: 1)
let ink = NSColor(srgbRed: 0.07, green: 0.08, blue: 0.12, alpha: 1)

guard let capture = NSImage(contentsOfFile: inputPath),
      let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
                                 bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                 colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
else { fatalError("cannot read \(inputPath)") }
rep.size = NSSize(width: width, height: height)

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
background.setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

func draw(_ text: String, font: NSFont, color: NSColor, top: CGFloat, lineHeight: CGFloat) -> CGFloat {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    style.minimumLineHeight = lineHeight
    style.maximumLineHeight = lineHeight
    let attributed = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
    let box = attributed.boundingRect(with: NSSize(width: CGFloat(width) - 160, height: 1000), options: [.usesLineFragmentOrigin])
    let rect = NSRect(x: 80, y: CGFloat(height) - top - box.height, width: CGFloat(width) - 160, height: box.height)
    attributed.draw(with: rect, options: [.usesLineFragmentOrigin])
    return top + box.height
}

let subtitleBottom = draw(subtitle, font: .systemFont(ofSize: 52, weight: .semibold), color: accent, top: 190, lineHeight: 64)
let titleBottom = draw(title, font: .systemFont(ofSize: 104, weight: .heavy), color: ink, top: subtitleBottom + 28, lineHeight: 128)

// Phone: the capture scaled down inside a dark bezel, running off the bottom edge.
let phoneWidth: CGFloat = 1040
let bezel: CGFloat = 26
let screenWidth = phoneWidth - bezel * 2
let screenHeight = screenWidth * capture.size.height / capture.size.width
let phoneTop = titleBottom + 110
let phoneRect = NSRect(x: (CGFloat(width) - phoneWidth) / 2, y: CGFloat(height) - phoneTop - (screenHeight + bezel * 2),
                       width: phoneWidth, height: screenHeight + bezel * 2)

let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.18)
shadow.shadowBlurRadius = 60
shadow.shadowOffset = NSSize(width: 0, height: -20)
NSGraphicsContext.saveGraphicsState()
shadow.set()
ink.setFill()
NSBezierPath(roundedRect: phoneRect, xRadius: 150, yRadius: 150).fill()
NSGraphicsContext.restoreGraphicsState()

let screenRect = phoneRect.insetBy(dx: bezel, dy: bezel)
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: screenRect, xRadius: 124, yRadius: 124).addClip()
capture.draw(in: screenRect)
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("encode failed") }
try png.write(to: URL(fileURLWithPath: outputPath))
