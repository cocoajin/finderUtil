#!/usr/bin/swift

import AppKit

let outputDirectory = CommandLine.arguments.dropFirst().first
    ?? "FinderUtil/Assets.xcassets/AppIcon.appiconset"
let sizes = [16, 32, 64, 128, 256, 512, 1024]

for size in sizes {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 32
    ) else {
        fatalError("Unable to create bitmap")
    }

    bitmap.size = NSSize(width: size, height: size)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

    let canvas = NSRect(x: 0, y: 0, width: size, height: size)
    NSColor.clear.setFill()
    canvas.fill(using: .copy)

    let scale = CGFloat(size) / 1024
    let tileRect = NSRect(x: 72 * scale, y: 72 * scale, width: 880 * scale, height: 880 * scale)
    let tile = NSBezierPath(roundedRect: tileRect, xRadius: 205 * scale, yRadius: 205 * scale)

    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.38)
    shadow.shadowBlurRadius = 38 * scale
    shadow.shadowOffset = NSSize(width: 0, height: -18 * scale)
    shadow.set()

    let background = NSGradient(colors: [
        NSColor(calibratedRed: 0.16, green: 0.18, blue: 0.22, alpha: 1),
        NSColor(calibratedRed: 0.035, green: 0.045, blue: 0.065, alpha: 1)
    ])!
    background.draw(in: tile, angle: -90)

    NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 0)
    NSColor.white.withAlphaComponent(0.13).setStroke()
    tile.lineWidth = max(1, 7 * scale)
    tile.stroke()

    if let context = NSGraphicsContext.current?.cgContext {
        context.setStrokeColor(NSColor.white.cgColor)
        context.setLineWidth(max(2, 62 * scale))
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.beginPath()
        context.move(to: CGPoint(x: 292 * scale, y: 352 * scale))
        context.addLine(to: CGPoint(x: 444 * scale, y: 512 * scale))
        context.addLine(to: CGPoint(x: 292 * scale, y: 672 * scale))
        context.strokePath()

        context.beginPath()
        context.move(to: CGPoint(x: 506 * scale, y: 352 * scale))
        context.addLine(to: CGPoint(x: 742 * scale, y: 352 * scale))
        context.strokePath()
    }

    NSGraphicsContext.restoreGraphicsState()

    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        fatalError("Unable to encode PNG")
    }
    let outputURL = URL(fileURLWithPath: outputDirectory, isDirectory: true)
        .appendingPathComponent("icon_\(size).png")
    try png.write(to: outputURL)
}
