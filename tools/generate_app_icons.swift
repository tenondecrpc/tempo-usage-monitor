#!/usr/bin/env swift
//
// Generates every Tempo app icon and launch logo PNG from one vector
// definition, so the artwork never depends on an external raster source.
//
// Usage (from the repo root):
//   swift tools/generate_app_icons.swift [output-root]
//
// `output-root` defaults to the current directory. Pass another folder to
// preview the files without touching the asset catalogs.
//
// The mark is a 270-degree usage gauge with a needle. Colors mirror the
// tokens in `Shared/ClaudeCodeTheme.swift` (graphite + electric violet).

import AppKit
import SwiftUI

// MARK: - Variants

/// Color treatment of the artwork.
enum Style {
    /// Violet background, white gauge. Default icon on every platform.
    case vivid
    /// Graphite background, violet gauge. iOS dark appearance and launch logo.
    case dark
    /// Grayscale artwork that iOS recolors for the tinted appearance.
    case tinted
}

/// Outer shape of the rendered file.
enum Shape {
    /// Opaque square. iOS and watchOS apply their own mask.
    case fullBleed
    /// Rounded body with transparent margin and drop shadow, per the macOS icon grid.
    case macOS
    /// Gauge only on a transparent canvas, for the launch screen.
    case markOnly
}

// MARK: - Colors

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

struct Palette {
    let backgroundTop: CGColor
    let backgroundBottom: CGColor
    let track: CGColor
    let arcStart: CGColor
    let arcEnd: CGColor
    let needle: CGColor
    let hubDot: CGColor

    static func make(_ style: Style) -> Palette {
        switch style {
        case .vivid:
            Palette(
                backgroundTop: color(0x9166F8),
                backgroundBottom: color(0x5B30D2),
                track: color(0xFFFFFF, alpha: 0.26),
                arcStart: color(0xFFFFFF),
                arcEnd: color(0xFFFFFF),
                needle: color(0xFFFFFF),
                hubDot: color(0x6B3EE2)
            )
        case .dark:
            Palette(
                backgroundTop: color(0x2A2A30),
                backgroundBottom: color(0x151518),
                track: color(0xFFFFFF, alpha: 0.10),
                arcStart: color(0x6C3FE8),
                arcEnd: color(0xB9A2FF),
                needle: color(0xF2F2F5),
                hubDot: color(0x1C1C20)
            )
        case .tinted:
            Palette(
                backgroundTop: color(0x262626),
                backgroundBottom: color(0x0A0A0A),
                track: color(0xFFFFFF, alpha: 0.16),
                arcStart: color(0xB4B4B4),
                arcEnd: color(0xFFFFFF),
                needle: color(0xFFFFFF),
                hubDot: color(0x141414)
            )
        }
    }
}

// MARK: - Drawing (1024-unit design space, y-up)

let designSize: CGFloat = 1024
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

func radians(_ degrees: CGFloat) -> CGFloat { degrees * .pi / 180 }

func drawBackground(_ ctx: CGContext, palette: Palette, in rect: CGRect) {
    let gradient = CGGradient(
        colorsSpace: sRGB,
        colors: [palette.backgroundTop, palette.backgroundBottom] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: rect.midX, y: rect.maxY),
        end: CGPoint(x: rect.midX, y: rect.minY),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
}

func drawGauge(_ ctx: CGContext, palette: Palette) {
    let center = CGPoint(x: 512, y: 478)
    let radius: CGFloat = 290
    let lineWidth: CGFloat = 92
    let startDegrees: CGFloat = 225
    let sweepDegrees: CGFloat = 270
    let progress: CGFloat = 0.68
    let endDegrees = startDegrees - sweepDegrees * progress

    // Track
    ctx.setLineCap(.round)
    ctx.setLineWidth(lineWidth)
    ctx.setStrokeColor(palette.track)
    ctx.addArc(
        center: center,
        radius: radius,
        startAngle: radians(startDegrees),
        endAngle: radians(startDegrees - sweepDegrees),
        clockwise: true
    )
    ctx.strokePath()

    // Progress arc, filled with a diagonal gradient
    ctx.saveGState()
    ctx.addArc(
        center: center,
        radius: radius,
        startAngle: radians(startDegrees),
        endAngle: radians(endDegrees),
        clockwise: true
    )
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let gradient = CGGradient(
        colorsSpace: sRGB,
        colors: [palette.arcStart, palette.arcEnd] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: center.x - radius, y: center.y - radius * 0.7),
        end: CGPoint(x: center.x + radius, y: center.y + radius * 0.7),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()

    // Needle and hub
    let needleLength = radius - lineWidth / 2 - 38
    let tip = CGPoint(
        x: center.x + cos(radians(endDegrees)) * needleLength,
        y: center.y + sin(radians(endDegrees)) * needleLength
    )
    ctx.setStrokeColor(palette.needle)
    ctx.setLineWidth(42)
    ctx.setLineCap(.round)
    ctx.move(to: center)
    ctx.addLine(to: tip)
    ctx.strokePath()

    ctx.setFillColor(palette.needle)
    ctx.fillEllipse(in: CGRect(x: center.x - 58, y: center.y - 58, width: 116, height: 116))
    ctx.setFillColor(palette.hubDot)
    ctx.fillEllipse(in: CGRect(x: center.x - 21, y: center.y - 21, width: 42, height: 42))
}

/// Draws one variant. `pixelScale` is output pixels per design unit; shadow
/// parameters ignore the CTM, so they are scaled by hand.
func drawArtwork(_ ctx: CGContext, style: Style, shape: Shape, pixelScale: CGFloat) {
    let palette = Palette.make(style)
    let canvas = CGRect(x: 0, y: 0, width: designSize, height: designSize)

    switch shape {
    case .fullBleed:
        drawBackground(ctx, palette: palette, in: canvas)
        drawGauge(ctx, palette: palette)

    case .macOS:
        let margin: CGFloat = 100
        let body = canvas.insetBy(dx: margin, dy: margin)
        let bodyPath = RoundedRectangle(cornerRadius: 185.4, style: .continuous)
            .path(in: body)
            .cgPath

        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -10 * pixelScale),
            blur: 22 * pixelScale,
            color: CGColor(gray: 0, alpha: 0.30)
        )
        ctx.addPath(bodyPath)
        ctx.setFillColor(palette.backgroundBottom)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()
        drawBackground(ctx, palette: palette, in: body)
        ctx.translateBy(x: margin, y: margin)
        ctx.scaleBy(x: body.width / designSize, y: body.height / designSize)
        drawGauge(ctx, palette: palette)
        ctx.restoreGState()

    case .markOnly:
        // Enlarge the gauge around its own bounding-box center so it fills
        // the transparent canvas.
        let gaugeCenter = CGPoint(x: 512, y: 522)
        let zoom: CGFloat = 1.38
        ctx.translateBy(x: designSize / 2, y: designSize / 2)
        ctx.scaleBy(x: zoom, y: zoom)
        ctx.translateBy(x: -gaugeCenter.x, y: -gaugeCenter.y)
        drawGauge(ctx, palette: palette)
    }
}

// MARK: - Rendering

func renderPNG(size: Int, style: Style, shape: Shape) -> Data {
    // App Store icons must not carry an alpha channel, so full-bleed
    // variants render into an opaque context.
    let alphaInfo: CGImageAlphaInfo = shape == .fullBleed ? .noneSkipLast : .premultipliedLast
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: sRGB,
        bitmapInfo: alphaInfo.rawValue
    ) else {
        fatalError("Could not create a \(size)px bitmap context")
    }

    let pixelScale = CGFloat(size) / designSize
    ctx.interpolationQuality = .high
    ctx.setShouldAntialias(true)
    ctx.scaleBy(x: pixelScale, y: pixelScale)
    drawArtwork(ctx, style: style, shape: shape, pixelScale: pixelScale)

    guard let image = ctx.makeImage() else {
        fatalError("Could not snapshot the \(size)px bitmap context")
    }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil) else {
        fatalError("Could not create a PNG destination")
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else {
        fatalError("Could not encode the \(size)px PNG")
    }
    return data as Data
}

// MARK: - Output manifest

struct Output {
    let path: String
    let size: Int
    let style: Style
    let shape: Shape
}

/// File names match the existing `Contents.json` manifests, so regenerating
/// never requires an asset catalog edit.
let macSizes: [(file: String, size: Int)] = [
    ("16.png", 16), ("32 1.png", 32), ("32.png", 32), ("64.png", 64),
    ("128.png", 128), ("256.png", 256), ("256 1.png", 256),
    ("512.png", 512), ("512 1.png", 512), ("appstore.png", 1024),
]

let iosIconSet = "Tempo/Assets.xcassets/AppIcon.appiconset"
let macIconSet = "Tempo macOS/Assets.xcassets/AppIcon.appiconset"
let watchIconSet = "Tempo Watch/Assets.xcassets/AppIcon.appiconset"
let launchLogoSet = "Tempo/Assets.xcassets/LaunchLogo.imageset"

var outputs: [Output] = [
    // iOS: default, dark, tinted (see the appearances in Contents.json)
    Output(path: "\(iosIconSet)/1024 2.png", size: 1024, style: .vivid, shape: .fullBleed),
    Output(path: "\(iosIconSet)/1024 1.png", size: 1024, style: .dark, shape: .fullBleed),
    Output(path: "\(iosIconSet)/1024.png", size: 1024, style: .tinted, shape: .fullBleed),
    // watchOS
    Output(path: "\(watchIconSet)/1024.png", size: 1024, style: .vivid, shape: .fullBleed),
    // Launch screen
    Output(path: "\(launchLogoSet)/launchlogo-1x.png", size: 84, style: .dark, shape: .markOnly),
    Output(path: "\(launchLogoSet)/launchlogo-2x.png", size: 168, style: .dark, shape: .markOnly),
    Output(path: "\(launchLogoSet)/launchlogo-3x.png", size: 252, style: .dark, shape: .markOnly),
    Output(path: "DesignAssets/launchlogo-source.png", size: 1024, style: .dark, shape: .markOnly),
]
for iconSet in [macIconSet, iosIconSet] {
    for entry in macSizes {
        outputs.append(Output(path: "\(iconSet)/\(entry.file)", size: entry.size, style: .vivid, shape: .macOS))
    }
}

// MARK: - Main

let rootPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : FileManager.default.currentDirectoryPath
let root = URL(fileURLWithPath: rootPath, isDirectory: true)

for output in outputs {
    let url = root.appendingPathComponent(output.path)
    do {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try renderPNG(size: output.size, style: output.style, shape: output.shape).write(to: url)
        print("wrote \(output.path) (\(output.size)px)")
    } catch {
        FileHandle.standardError.write(Data("failed \(output.path): \(error)\n".utf8))
        exit(1)
    }
}
