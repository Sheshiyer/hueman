import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Hueman Bar day-arc app icon — matches Icon/AppIcon.icon front/back + brand mark.
// Palette: Dark Blue #102542, track #2A3F55, Desert Sand #F87060, paper #F5E6DC.
// SVG coords (top-left) are flipped into CG (bottom-left).

private let canvas: CGFloat = 1024

private func srgb(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255
    let g = CGFloat((hex >> 8) & 0xFF) / 255
    let b = CGFloat(hex & 0xFF) / 255
    return CGColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

private func flipY(_ y: CGFloat) -> CGFloat { canvas - y }

func renderIcon(size: Int) -> CGImage {
    let scale = CGFloat(size) / canvas
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("Could not create CGContext")
    }

    ctx.scaleBy(x: scale, y: scale)

    let rect = CGRect(x: 0, y: 0, width: canvas, height: canvas)
    let insetRect = rect.insetBy(dx: 76, dy: 76)
    let squirclePath = CGPath(roundedRect: insetRect, cornerWidth: 196, cornerHeight: 196, transform: nil)

    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()

    ctx.setFillColor(srgb(0x102542))
    ctx.fill(rect)

    // Phase strip from back.svg (SVG y=720, h=64) → CG bottom at flipY(784).
    let stripH: CGFloat = 64
    let stripCGY = flipY(720 + stripH)
    func stripSegment(x: CGFloat, w: CGFloat, fill: UInt32, alpha: CGFloat = 0.95) {
        ctx.setFillColor(srgb(fill, alpha: alpha))
        ctx.addPath(CGPath(
            roundedRect: CGRect(x: x, y: stripCGY, width: w, height: stripH),
            cornerWidth: 32, cornerHeight: 32, transform: nil
        ))
        ctx.fillPath()
    }
    stripSegment(x: 160, w: 704, fill: 0x0D1E35, alpha: 0.9)
    stripSegment(x: 160, w: 240, fill: 0x2A3F55, alpha: 0.85)
    stripSegment(x: 380, w: 260, fill: 0xF87060)
    stripSegment(x: 620, w: 244, fill: 0x1A3348, alpha: 0.9)

    // Cool track — SVG: M192 704 C320 320, 704 320, 832 704
    ctx.setStrokeColor(srgb(0x2A3F55))
    ctx.setLineWidth(72)
    ctx.setLineCap(.round)
    ctx.beginPath()
    ctx.move(to: CGPoint(x: 192, y: flipY(704)))
    ctx.addCurve(
        to: CGPoint(x: 832, y: flipY(704)),
        control1: CGPoint(x: 320, y: flipY(320)),
        control2: CGPoint(x: 704, y: flipY(320))
    )
    ctx.strokePath()

    // Active Wind-down — SVG: M416 384 C512 320, 640 352, 736 480
    ctx.setStrokeColor(srgb(0xF87060))
    ctx.setLineWidth(72)
    ctx.setLineCap(.round)
    ctx.beginPath()
    ctx.move(to: CGPoint(x: 416, y: flipY(384)))
    ctx.addCurve(
        to: CGPoint(x: 736, y: flipY(480)),
        control1: CGPoint(x: 512, y: flipY(320)),
        control2: CGPoint(x: 640, y: flipY(352))
    )
    ctx.strokePath()

    func dot(svgX: CGFloat, svgY: CGFloat, r: CGFloat, fill: UInt32) {
        let y = flipY(svgY)
        ctx.setFillColor(srgb(fill))
        ctx.fillEllipse(in: CGRect(x: svgX - r, y: y - r, width: r * 2, height: r * 2))
    }
    dot(svgX: 224, svgY: 672, r: 36, fill: 0xF5E6DC)
    dot(svgX: 512, svgY: 368, r: 44, fill: 0xF87060)
    dot(svgX: 800, svgY: 672, r: 36, fill: 0xF5E6DC)

    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.setStrokeColor(srgb(0x2A3F55, alpha: 0.55))
    ctx.setLineWidth(10)
    ctx.strokePath()
    ctx.restoreGState()

    guard let cgImage = ctx.makeImage() else {
        fatalError("Failed to make CGImage")
    }
    return cgImage
}

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let previewURL = URL(fileURLWithPath: "\(outDir)/AppIcon-preview.png")
let icnsURL = URL(fileURLWithPath: "\(outDir)/AppIcon.icns")

let img1024 = renderIcon(size: 1024)
let rep = NSBitmapImageRep(cgImage: img1024)
if let png = rep.representation(using: .png, properties: [:]) {
    try png.write(to: previewURL)
}

let sizes = [16, 32, 64, 128, 256, 512, 1024]
guard let dest = CGImageDestinationCreateWithURL(icnsURL as CFURL, "com.apple.icns" as CFString, sizes.count, nil) else {
    fatalError("Could not create ICNS destination")
}
for sz in sizes {
    let cg = renderIcon(size: sz)
    CGImageDestinationAddImage(dest, cg, nil)
}
guard CGImageDestinationFinalize(dest) else {
    fatalError("Failed to finalize ICNS")
}
print("Generated \(icnsURL.path) and \(previewURL.path)")
