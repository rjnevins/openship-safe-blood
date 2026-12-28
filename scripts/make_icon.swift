#!/usr/bin/env swift
// Generate OpenShip Safe's macOS AppIcon.icns.
// Usage: swift scripts/make_icon.swift [output.icns]
import AppKit
import CoreGraphics
import Foundation

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "OpenShipSafe.icns"

func color(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    CGColor(
        colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        components: [
            CGFloat((hex >> 16) & 0xFF) / 255.0,
            CGFloat((hex >> 8) & 0xFF) / 255.0,
            CGFloat(hex & 0xFF) / 255.0,
            alpha,
        ]
    )!
}

func drawIcon(size px: Int) -> NSBitmapImageRep {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: s, height: s)

    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!

    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: 1, y: -1)

    let inset = s * (100.0 / 1024.0)
    let box = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let radius = box.width * 0.225
    let squircle = CGPath(roundedRect: box, cornerWidth: radius, cornerHeight: radius, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.018), blur: s * 0.032, color: color(0x000000, alpha: 0.32))
    ctx.addPath(squircle)
    ctx.setFillColor(color(0x0E1222))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    let bgGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0x1C233B), color(0x12172A), color(0x0B0E1A)] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )!
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: box.minX, y: box.minY),
        end: CGPoint(x: box.maxX, y: box.maxY),
        options: []
    )

    let glowGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0x2F8DFF, alpha: 0.34), color(0x2F8DFF, alpha: 0.10), color(0x2F8DFF, alpha: 0.0)] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    let glowCenter = CGPoint(x: box.midX + box.width * 0.04, y: box.midY + box.height * 0.06)
    ctx.drawRadialGradient(
        glowGrad,
        startCenter: glowCenter,
        startRadius: 0,
        endCenter: glowCenter,
        endRadius: box.width * 0.58,
        options: []
    )

    ctx.addPath(squircle)
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.14))
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.strokePath()

    // Shield outline with check mark.
    let shieldW = box.width * 0.56
    let shieldH = box.height * 0.62
    let cx = box.midX
    let top = box.midY - shieldH * 0.55
    let bottom = top + shieldH
    let half = shieldW * 0.5
    let shield = CGMutablePath()
    shield.move(to: CGPoint(x: cx, y: top))
    shield.addLine(to: CGPoint(x: cx + half, y: top + shieldH * 0.16))
    shield.addLine(to: CGPoint(x: cx + half, y: top + shieldH * 0.52))
    shield.addQuadCurve(to: CGPoint(x: cx, y: bottom), control: CGPoint(x: cx + half * 0.72, y: bottom - shieldH * 0.12))
    shield.addQuadCurve(to: CGPoint(x: cx - half, y: top + shieldH * 0.52), control: CGPoint(x: cx - half * 0.72, y: bottom - shieldH * 0.12))
    shield.addLine(to: CGPoint(x: cx - half, y: top + shieldH * 0.16))
    shield.closeSubpath()

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.02), blur: s * 0.045, color: color(0x2F8DFF, alpha: 0.42))
    ctx.addPath(shield)
    ctx.setFillColor(color(0x2F8DFF))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(shield)
    ctx.clip()
    let shieldGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0x7CC4FF), color(0x2F8DFF), color(0x1D5FD0)] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )!
    ctx.drawLinearGradient(
        shieldGrad,
        start: CGPoint(x: cx - half, y: top),
        end: CGPoint(x: cx + half, y: bottom),
        options: []
    )
    ctx.restoreGState()

    // Check mark inside shield.
    let checkW = shieldW * 0.52
    let checkH = shieldH * 0.34
    let checkY = top + shieldH * 0.56
    let check = CGMutablePath()
    check.move(to: CGPoint(x: cx - checkW * 0.36, y: checkY))
    check.addLine(to: CGPoint(x: cx - checkW * 0.08, y: checkY + checkH * 0.42))
    check.addLine(to: CGPoint(x: cx + checkW * 0.48, y: checkY - checkH * 0.42))
    ctx.addPath(check)
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.95))
    ctx.setLineWidth(max(2.0, s * 0.045))
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    ctx.addPath(shield)
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.25))
    ctx.setLineWidth(max(0.75, s * 0.005))
    ctx.strokePath()

    ctx.restoreGState()
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let fm = FileManager.default
let tmpDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("OpenShipSafe-\(ProcessInfo.processInfo.processIdentifier).iconset")
try? fm.removeItem(at: tmpDir)
try fm.createDirectory(at: tmpDir, withIntermediateDirectories: true)

let specs: [(String, Int)] = [16, 32, 128, 256, 512].flatMap { pt in
    [1, 2].map { scale in ("icon_\(pt)x\(pt)\(scale == 2 ? "@" + "2x" : "").png", pt * scale) }
}

for (name, px) in specs {
    let rep = drawIcon(size: px)
    let data = rep.representation(using: .png, properties: [:])!
    try data.write(to: tmpDir.appendingPathComponent(name))
}

let outURL = URL(fileURLWithPath: outPath)
try fm.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", tmpDir.path, "-o", outURL.path]
try proc.run()
proc.waitUntilExit()
guard proc.terminationStatus == 0 else {
    fputs("iconutil failed with status \(proc.terminationStatus)\n", stderr)
    exit(1)
}

try? fm.removeItem(at: tmpDir)
print("wrote \(outURL.path)")
