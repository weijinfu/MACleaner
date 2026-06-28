#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let rootURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let resourcesURL = rootURL.appendingPathComponent("MACleanerApp/Resources", isDirectory: true)
let appIconSetURL = resourcesURL.appendingPathComponent("AppIcon.xcassets/AppIcon.appiconset", isDirectory: true)

let brandPurple = NSColor(srgbRed: 178.0 / 255.0, green: 86.0 / 255.0, blue: 1.0, alpha: 1)
let brandBlue = NSColor(srgbRed: 67.0 / 255.0, green: 55.0 / 255.0, blue: 217.0 / 255.0, alpha: 1)
let brandMid = NSColor(srgbRed: 116.0 / 255.0, green: 76.0 / 255.0, blue: 242.0 / 255.0, alpha: 1)
let white = NSColor.white
let subjectLowlight = NSColor(srgbRed: 232.0 / 255.0, green: 226.0 / 255.0, blue: 1.0, alpha: 1)
let subjectHighlight = NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.58)

struct IconOutput {
    let filename: String
    let size: Int
}

let appIconOutputs = [
    IconOutput(filename: "icon_16x16.png", size: 16),
    IconOutput(filename: "icon_16x16@2x.png", size: 32),
    IconOutput(filename: "icon_32x32.png", size: 32),
    IconOutput(filename: "icon_32x32@2x.png", size: 64),
    IconOutput(filename: "icon_128x128.png", size: 128),
    IconOutput(filename: "icon_128x128@2x.png", size: 256),
    IconOutput(filename: "icon_256x256.png", size: 256),
    IconOutput(filename: "icon_256x256@2x.png", size: 512),
    IconOutput(filename: "icon_512x512.png", size: 512),
    IconOutput(filename: "icon_512x512@2x.png", size: 1024)
]

func makeIcon(size: Int) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    defer { image.unlockFocus() }

    let scale = CGFloat(size)
    let rect = CGRect(x: 0, y: 0, width: scale, height: scale)

    drawIconBackground(in: rect)
    drawBroomMark(in: rect)
    return image
}

func drawIconBackground(in rect: CGRect) {
    let s = rect.width
    let background = NSBezierPath(
        roundedRect: rect,
        xRadius: s * 0.175,
        yRadius: s * 0.175
    )
    NSGradient(colors: [brandPurple, brandMid, brandBlue])?.draw(in: background, angle: -38)
}

func writeICNS(to url: URL) throws {
    let entries = [
        ("icp4", "icon_16x16.png"),
        ("icp5", "icon_32x32.png"),
        ("icp6", "icon_32x32@2x.png"),
        ("ic07", "icon_128x128.png"),
        ("ic08", "icon_256x256.png"),
        ("ic09", "icon_512x512.png"),
        ("ic10", "icon_512x512@2x.png")
    ]

    var chunks = Data()
    for (type, filename) in entries {
        let imageData = try Data(contentsOf: appIconSetURL.appendingPathComponent(filename))
        guard let typeData = type.data(using: .ascii), typeData.count == 4 else {
            throw NSError(domain: "MACleanerIcon", code: 4, userInfo: [NSLocalizedDescriptionKey: "Invalid ICNS chunk type"])
        }
        chunks.append(typeData)
        appendBigEndianUInt32(UInt32(imageData.count + 8), to: &chunks)
        chunks.append(imageData)
    }

    var icns = Data("icns".utf8)
    appendBigEndianUInt32(UInt32(chunks.count + 8), to: &icns)
    icns.append(chunks)
    try icns.write(to: url, options: .atomic)
}

func appendBigEndianUInt32(_ value: UInt32, to data: inout Data) {
    data.append(UInt8((value >> 24) & 0xff))
    data.append(UInt8((value >> 16) & 0xff))
    data.append(UInt8((value >> 8) & 0xff))
    data.append(UInt8(value & 0xff))
}

func drawBroomMark(in rect: CGRect) {
    let s = rect.width
    let cx = rect.midX
    let cy = rect.midY
    drawSparkle(center: CGPoint(x: cx - s * 0.225, y: cy + s * 0.095), radius: s * 0.070)
    drawSparkle(center: CGPoint(x: cx - s * 0.305, y: cy - s * 0.010), radius: s * 0.040)

    NSGraphicsContext.current?.saveGraphicsState()
    let transform = NSAffineTransform()
    transform.translateX(by: cx + s * 0.070, yBy: cy - s * 0.018)
    transform.rotate(byDegrees: -18)
    transform.concat()

    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
    shadow.shadowBlurRadius = s * 0.020
    shadow.shadowOffset = NSSize(width: s * 0.018, height: -s * 0.020)

    drawHandle(scale: s, shadow: shadow)
    drawBroomHead(scale: s, shadow: shadow)
    drawBristles(scale: s, shadow: shadow)

    NSGraphicsContext.current?.restoreGraphicsState()
}

func drawHandle(scale s: CGFloat, shadow: NSShadow) {
    let handle = NSBezierPath(
        roundedRect: CGRect(x: -s * 0.034, y: s * 0.050, width: s * 0.068, height: s * 0.355),
        xRadius: s * 0.034,
        yRadius: s * 0.034
    )
    NSGraphicsContext.current?.saveGraphicsState()
    shadow.set()
    NSGradient(colors: [white, subjectLowlight])?.draw(in: handle, angle: -25)
    NSGraphicsContext.current?.restoreGraphicsState()

    subjectHighlight.setStroke()
    handle.lineWidth = max(1, s * 0.006)
    handle.stroke()
}

func drawBroomHead(scale s: CGFloat, shadow: NSShadow) {
    let head = NSBezierPath(
        roundedRect: CGRect(x: -s * 0.170, y: -s * 0.070, width: s * 0.340, height: s * 0.100),
        xRadius: s * 0.045,
        yRadius: s * 0.045
    )
    NSGraphicsContext.current?.saveGraphicsState()
    shadow.set()
    NSGradient(colors: [white, subjectLowlight])?.draw(in: head, angle: -20)
    NSGraphicsContext.current?.restoreGraphicsState()

    subjectHighlight.setStroke()
    head.lineWidth = max(1, s * 0.006)
    head.stroke()
}

func drawBristles(scale s: CGFloat, shadow: NSShadow) {
    let bristles = NSBezierPath()
    bristles.move(to: CGPoint(x: -s * 0.155, y: -s * 0.100))
    bristles.line(to: CGPoint(x: s * 0.155, y: -s * 0.100))
    bristles.curve(
        to: CGPoint(x: s * 0.132, y: -s * 0.335),
        controlPoint1: CGPoint(x: s * 0.168, y: -s * 0.178),
        controlPoint2: CGPoint(x: s * 0.150, y: -s * 0.270)
    )
    bristles.curve(
        to: CGPoint(x: s * 0.050, y: -s * 0.350),
        controlPoint1: CGPoint(x: s * 0.104, y: -s * 0.354),
        controlPoint2: CGPoint(x: s * 0.078, y: -s * 0.358)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.012, y: -s * 0.338),
        controlPoint1: CGPoint(x: s * 0.030, y: -s * 0.346),
        controlPoint2: CGPoint(x: s * 0.010, y: -s * 0.342)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.082, y: -s * 0.344),
        controlPoint1: CGPoint(x: -s * 0.030, y: -s * 0.354),
        controlPoint2: CGPoint(x: -s * 0.060, y: -s * 0.360)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.142, y: -s * 0.302),
        controlPoint1: CGPoint(x: -s * 0.104, y: -s * 0.328),
        controlPoint2: CGPoint(x: -s * 0.125, y: -s * 0.315)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.222, y: -s * 0.265),
        controlPoint1: CGPoint(x: -s * 0.170, y: -s * 0.286),
        controlPoint2: CGPoint(x: -s * 0.195, y: -s * 0.274)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.240, y: -s * 0.205),
        controlPoint1: CGPoint(x: -s * 0.250, y: -s * 0.255),
        controlPoint2: CGPoint(x: -s * 0.260, y: -s * 0.230)
    )
    bristles.curve(
        to: CGPoint(x: -s * 0.155, y: -s * 0.100),
        controlPoint1: CGPoint(x: -s * 0.205, y: -s * 0.178),
        controlPoint2: CGPoint(x: -s * 0.175, y: -s * 0.137)
    )
    bristles.close()

    NSGraphicsContext.current?.saveGraphicsState()
    shadow.set()
    NSGradient(colors: [white, subjectLowlight])?.draw(in: bristles, angle: -30)
    NSGraphicsContext.current?.restoreGraphicsState()

    let separatorColor = brandBlue.withAlphaComponent(0.94)
    separatorColor.setStroke()
    for x in [-s * 0.075, s * 0.045] {
        let cut = NSBezierPath()
        cut.move(to: CGPoint(x: x, y: -s * 0.125))
        cut.curve(
            to: CGPoint(x: x - s * 0.020, y: -s * 0.330),
            controlPoint1: CGPoint(x: x - s * 0.015, y: -s * 0.190),
            controlPoint2: CGPoint(x: x - s * 0.010, y: -s * 0.265)
        )
        cut.lineWidth = s * 0.018
        cut.lineCapStyle = .round
        cut.stroke()
    }

    subjectHighlight.setStroke()
    bristles.lineWidth = max(1, s * 0.006)
    bristles.stroke()
}

func drawSparkle(center: CGPoint, radius: CGFloat) {
    let sparkle = NSBezierPath()
    sparkle.move(to: CGPoint(x: center.x, y: center.y + radius))
    sparkle.curve(
        to: CGPoint(x: center.x + radius, y: center.y),
        controlPoint1: CGPoint(x: center.x + radius * 0.18, y: center.y + radius * 0.45),
        controlPoint2: CGPoint(x: center.x + radius * 0.55, y: center.y + radius * 0.18)
    )
    sparkle.curve(
        to: CGPoint(x: center.x, y: center.y - radius),
        controlPoint1: CGPoint(x: center.x + radius * 0.55, y: center.y - radius * 0.18),
        controlPoint2: CGPoint(x: center.x + radius * 0.18, y: center.y - radius * 0.45)
    )
    sparkle.curve(
        to: CGPoint(x: center.x - radius, y: center.y),
        controlPoint1: CGPoint(x: center.x - radius * 0.18, y: center.y - radius * 0.45),
        controlPoint2: CGPoint(x: center.x - radius * 0.55, y: center.y - radius * 0.18)
    )
    sparkle.curve(
        to: CGPoint(x: center.x, y: center.y + radius),
        controlPoint1: CGPoint(x: center.x - radius * 0.55, y: center.y + radius * 0.18),
        controlPoint2: CGPoint(x: center.x - radius * 0.18, y: center.y + radius * 0.45)
    )
    sparkle.close()

    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.16)
    shadow.shadowBlurRadius = radius * 0.20
    shadow.shadowOffset = NSSize(width: radius * 0.08, height: -radius * 0.08)
    NSGraphicsContext.current?.saveGraphicsState()
    shadow.set()
    NSGradient(colors: [white, subjectLowlight])?.draw(in: sparkle, angle: -35)
    NSGraphicsContext.current?.restoreGraphicsState()
}

func savePNG(_ image: NSImage, to url: URL) throws {
    guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil),
          let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil,
              width: cgImage.width,
              height: cgImage.height,
              bitsPerComponent: 8,
              bytesPerRow: cgImage.width * 4,
              space: colorSpace,
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
          )
    else {
        throw NSError(domain: "MACleanerIcon", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not encode PNG"])
    }

    context.clear(CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))

    guard let rgbImage = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else {
        throw NSError(domain: "MACleanerIcon", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not create PNG destination"])
    }

    CGImageDestinationAddImage(destination, rgbImage, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw NSError(domain: "MACleanerIcon", code: 3, userInfo: [NSLocalizedDescriptionKey: "Could not finalize PNG"])
    }
}

try FileManager.default.createDirectory(at: appIconSetURL, withIntermediateDirectories: true)

for output in appIconOutputs {
    let image = makeIcon(size: output.size)
    try savePNG(image, to: appIconSetURL.appendingPathComponent(output.filename))
}

let fullSizeIconURL = resourcesURL.appendingPathComponent("AppIcon.png")
try savePNG(makeIcon(size: 1024), to: fullSizeIconURL)
try writeICNS(to: resourcesURL.appendingPathComponent("AppIcon.icns"))

print("Generated MACleaner app icon assets.")
