import AppKit
import SwiftUI

enum MACleanerTheme {
    static let iconBackground = Color(red: 67.0 / 255.0, green: 55.0 / 255.0, blue: 217.0 / 255.0)
    static let iconPurple = Color(red: 178.0 / 255.0, green: 86.0 / 255.0, blue: 1.0)
    static let iconMid = Color(red: 116.0 / 255.0, green: 76.0 / 255.0, blue: 242.0 / 255.0)
    static let brandSystemImage = "paintbrush.pointed.fill"

    static let accentGradient = LinearGradient(
        colors: [
            Color(red: 0.39, green: 0.32, blue: 1.00),
            Color(red: 0.23, green: 0.68, blue: 1.00)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let successGradient = LinearGradient(
        colors: [
            Color(red: 0.35, green: 0.86, blue: 0.46),
            Color(red: 0.14, green: 0.57, blue: 0.42)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warningGradient = LinearGradient(
        colors: [
            Color(red: 1.00, green: 0.76, blue: 0.25),
            Color(red: 1.00, green: 0.43, blue: 0.13)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let purpleGradient = LinearGradient(
        colors: [
            Color(red: 0.78, green: 0.38, blue: 1.00),
            Color(red: 0.42, green: 0.30, blue: 0.95)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let windowBackground = LinearGradient(
        colors: [
            Color(red: 0.018, green: 0.030, blue: 0.060),
            Color(red: 0.030, green: 0.055, blue: 0.100),
            Color(red: 0.025, green: 0.100, blue: 0.160)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let sidebarBackground = LinearGradient(
        colors: [
            Color(red: 0.15, green: 0.14, blue: 0.36),
            Color(red: 0.10, green: 0.16, blue: 0.31),
            Color(red: 0.08, green: 0.18, blue: 0.32)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let contentPanel = LinearGradient(
        colors: [
            Color(red: 0.035, green: 0.050, blue: 0.095).opacity(0.96),
            Color(red: 0.045, green: 0.080, blue: 0.130).opacity(0.96),
            Color(red: 0.025, green: 0.095, blue: 0.145).opacity(0.96)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let posterSurface = LinearGradient(
        colors: [
            Color(red: 0.010, green: 0.018, blue: 0.036),
            Color(red: 0.015, green: 0.038, blue: 0.075),
            Color(red: 0.035, green: 0.020, blue: 0.090)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct GlassPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = 14
    var padding: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.22), radius: 18, x: 0, y: 10)
    }
}

struct PosterPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = 28
    var borderOpacity: Double = 0.16
    var shadowOpacity: Double = 0.28

    func body(content: Content) -> some View {
        content
            .background(MACleanerTheme.contentPanel, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(borderOpacity), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(shadowOpacity), radius: 34, x: 0, y: 22)
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = 14, padding: CGFloat = 0) -> some View {
        modifier(GlassPanelModifier(cornerRadius: cornerRadius, padding: padding))
    }

    func posterPanel(cornerRadius: CGFloat = 28, borderOpacity: Double = 0.16, shadowOpacity: Double = 0.28) -> some View {
        modifier(PosterPanelModifier(cornerRadius: cornerRadius, borderOpacity: borderOpacity, shadowOpacity: shadowOpacity))
    }
}

struct GradientIconView: View {
    let systemName: String
    var gradient: LinearGradient = MACleanerTheme.accentGradient
    var size: CGFloat = 46
    var backgroundColor: Color = MACleanerTheme.iconBackground

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: min(size * 0.24, 12), style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            MACleanerTheme.iconPurple,
                            MACleanerTheme.iconMid,
                            backgroundColor
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: systemName)
                .font(.system(size: size * 0.43, weight: .semibold))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.20), radius: 1, x: 0, y: 1)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 5)
    }
}

struct MACleanerBrandIconView: View {
    var size: CGFloat = 52

    var body: some View {
        BroomIconArtwork(size: size)
    }
}

struct MenuBarBroomIcon: View {
    var size: CGFloat = 20

    var body: some View {
        Image(nsImage: MenuBarBroomTemplateImage.image(size: size))
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.primary)
        .frame(width: size, height: size)
        .accessibilityLabel("MACleaner")
    }
}

private enum MenuBarBroomTemplateImage {
    static func image(size: CGFloat) -> NSImage {
        let pixelSize = NSSize(width: size, height: size)
        let image = NSImage(size: pixelSize)
        image.lockFocus()
        defer {
            image.unlockFocus()
            image.isTemplate = true
        }

        NSColor.black.setStroke()
        NSColor.black.setFill()

        let lineWidth = max(1.6, size * 0.12)
        let lineStyle: (NSBezierPath) -> Void = { path in
            path.lineWidth = lineWidth
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            path.stroke()
        }

        let sparkle = NSBezierPath()
        let sparkleCenter = CGPoint(x: size * 0.23, y: size * 0.32)
        let sparkleRadius = size * 0.145
        sparkle.move(to: CGPoint(x: sparkleCenter.x, y: sparkleCenter.y - sparkleRadius))
        sparkle.curve(
            to: CGPoint(x: sparkleCenter.x + sparkleRadius, y: sparkleCenter.y),
            controlPoint1: CGPoint(x: sparkleCenter.x + sparkleRadius * 0.18, y: sparkleCenter.y - sparkleRadius * 0.45),
            controlPoint2: CGPoint(x: sparkleCenter.x + sparkleRadius * 0.55, y: sparkleCenter.y - sparkleRadius * 0.18)
        )
        sparkle.curve(
            to: CGPoint(x: sparkleCenter.x, y: sparkleCenter.y + sparkleRadius),
            controlPoint1: CGPoint(x: sparkleCenter.x + sparkleRadius * 0.55, y: sparkleCenter.y + sparkleRadius * 0.18),
            controlPoint2: CGPoint(x: sparkleCenter.x + sparkleRadius * 0.18, y: sparkleCenter.y + sparkleRadius * 0.45)
        )
        sparkle.curve(
            to: CGPoint(x: sparkleCenter.x - sparkleRadius, y: sparkleCenter.y),
            controlPoint1: CGPoint(x: sparkleCenter.x - sparkleRadius * 0.18, y: sparkleCenter.y + sparkleRadius * 0.45),
            controlPoint2: CGPoint(x: sparkleCenter.x - sparkleRadius * 0.55, y: sparkleCenter.y + sparkleRadius * 0.18)
        )
        sparkle.curve(
            to: CGPoint(x: sparkleCenter.x, y: sparkleCenter.y - sparkleRadius),
            controlPoint1: CGPoint(x: sparkleCenter.x - sparkleRadius * 0.55, y: sparkleCenter.y - sparkleRadius * 0.18),
            controlPoint2: CGPoint(x: sparkleCenter.x - sparkleRadius * 0.18, y: sparkleCenter.y - sparkleRadius * 0.45)
        )
        sparkle.close()
        sparkle.fill()

        let handle = NSBezierPath()
        handle.move(to: CGPoint(x: size * 0.73, y: size * 0.13))
        handle.line(to: CGPoint(x: size * 0.56, y: size * 0.53))
        lineStyle(handle)

        let head = NSBezierPath()
        head.move(to: CGPoint(x: size * 0.34, y: size * 0.52))
        head.curve(
            to: CGPoint(x: size * 0.77, y: size * 0.69),
            controlPoint1: CGPoint(x: size * 0.52, y: size * 0.50),
            controlPoint2: CGPoint(x: size * 0.67, y: size * 0.58)
        )
        lineStyle(head)

        let bristleTop = NSBezierPath()
        bristleTop.move(to: CGPoint(x: size * 0.28, y: size * 0.64))
        bristleTop.curve(
            to: CGPoint(x: size * 0.71, y: size * 0.83),
            controlPoint1: CGPoint(x: size * 0.43, y: size * 0.78),
            controlPoint2: CGPoint(x: size * 0.56, y: size * 0.84)
        )
        lineStyle(bristleTop)

        let bristleBottom = NSBezierPath()
        bristleBottom.move(to: CGPoint(x: size * 0.28, y: size * 0.76))
        bristleBottom.curve(
            to: CGPoint(x: size * 0.53, y: size * 0.89),
            controlPoint1: CGPoint(x: size * 0.37, y: size * 0.84),
            controlPoint2: CGPoint(x: size * 0.44, y: size * 0.88)
        )
        lineStyle(bristleBottom)

        return image
    }
}

private struct BroomIconArtwork: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: min(size * 0.24, 12), style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            MACleanerTheme.iconPurple,
                            MACleanerTheme.iconMid,
                            MACleanerTheme.iconBackground
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            SparkleShape()
                .fill(subjectGradient)
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: -size * 0.22, y: -size * 0.08)
                .shadow(color: Color.black.opacity(0.14), radius: size * 0.015, x: size * 0.006, y: size * 0.008)

            SparkleShape()
                .fill(subjectGradient)
                .frame(width: size * 0.09, height: size * 0.09)
                .offset(x: -size * 0.31, y: size * 0.03)
                .shadow(color: Color.black.opacity(0.14), radius: size * 0.012, x: size * 0.004, y: size * 0.006)

            BroomGlyph()
                .fill(subjectGradient)
                .frame(width: size * 0.56, height: size * 0.70)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.08, y: size * 0.04)
                .shadow(color: Color.black.opacity(0.28), radius: size * 0.035, x: size * 0.025, y: size * 0.025)

            BroomCutLines()
                .stroke(MACleanerTheme.iconBackground.opacity(0.94), style: StrokeStyle(lineWidth: max(1.2, size * 0.022), lineCap: .round))
                .frame(width: size * 0.56, height: size * 0.70)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.08, y: size * 0.04)

            BroomGlyph()
                .stroke(.white.opacity(0.48), lineWidth: max(0.7, size * 0.010))
                .frame(width: size * 0.56, height: size * 0.70)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.08, y: size * 0.04)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 5)
    }

    private var subjectGradient: LinearGradient {
        LinearGradient(
            colors: [
                .white,
                Color(red: 232.0 / 255.0, green: 226.0 / 255.0, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct BroomGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let handle = RoundedRectangle(cornerRadius: rect.width * 0.06).path(
            in: CGRect(x: rect.midX - rect.width * 0.055, y: rect.minY, width: rect.width * 0.11, height: rect.height * 0.52)
        )
        path.addPath(handle)

        let head = RoundedRectangle(cornerRadius: rect.width * 0.08).path(
            in: CGRect(x: rect.minX + rect.width * 0.17, y: rect.minY + rect.height * 0.45, width: rect.width * 0.66, height: rect.height * 0.16)
        )
        path.addPath(head)

        path.move(to: CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.63))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.78, y: rect.minY + rect.height * 0.63))
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.76, y: rect.maxY - rect.height * 0.04),
            control1: CGPoint(x: rect.minX + rect.width * 0.81, y: rect.minY + rect.height * 0.75),
            control2: CGPoint(x: rect.minX + rect.width * 0.79, y: rect.minY + rect.height * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.62, y: rect.maxY - rect.height * 0.02),
            control1: CGPoint(x: rect.minX + rect.width * 0.70, y: rect.maxY),
            control2: CGPoint(x: rect.minX + rect.width * 0.66, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.50, y: rect.maxY - rect.height * 0.04),
            control1: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.maxY - rect.height * 0.03),
            control2: CGPoint(x: rect.minX + rect.width * 0.54, y: rect.maxY - rect.height * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.maxY - rect.height * 0.03),
            control1: CGPoint(x: rect.minX + rect.width * 0.45, y: rect.maxY),
            control2: CGPoint(x: rect.minX + rect.width * 0.41, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.25, y: rect.maxY - rect.height * 0.11),
            control1: CGPoint(x: rect.minX + rect.width * 0.31, y: rect.maxY - rect.height * 0.06),
            control2: CGPoint(x: rect.minX + rect.width * 0.28, y: rect.maxY - rect.height * 0.09)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.maxY - rect.height * 0.18),
            control1: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.maxY - rect.height * 0.15),
            control2: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.maxY - rect.height * 0.16)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.maxY - rect.height * 0.29),
            control1: CGPoint(x: rect.minX + rect.width * 0.04, y: rect.maxY - rect.height * 0.20),
            control2: CGPoint(x: rect.minX + rect.width * 0.04, y: rect.maxY - rect.height * 0.26)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.63),
            control1: CGPoint(x: rect.minX + rect.width * 0.14, y: rect.minY + rect.height * 0.80),
            control2: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY + rect.height * 0.70)
        )
        path.closeSubpath()
        return path
    }
}

private struct BroomCutLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.61))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.79, y: rect.minY + rect.height * 0.61))

        path.move(to: CGPoint(x: rect.minX + rect.width * 0.42, y: rect.minY + rect.height * 0.68))
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY - rect.height * 0.05),
            control1: CGPoint(x: rect.minX + rect.width * 0.39, y: rect.minY + rect.height * 0.78),
            control2: CGPoint(x: rect.minX + rect.width * 0.39, y: rect.minY + rect.height * 0.90)
        )

        path.move(to: CGPoint(x: rect.minX + rect.width * 0.60, y: rect.minY + rect.height * 0.68))
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.maxY - rect.height * 0.04),
            control1: CGPoint(x: rect.minX + rect.width * 0.57, y: rect.minY + rect.height * 0.78),
            control2: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.minY + rect.height * 0.91)
        )
        return path
    }
}

private struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.5

        path.move(to: CGPoint(x: cx, y: cy - r))
        path.addCurve(to: CGPoint(x: cx + r, y: cy), control1: CGPoint(x: cx + r * 0.18, y: cy - r * 0.45), control2: CGPoint(x: cx + r * 0.55, y: cy - r * 0.18))
        path.addCurve(to: CGPoint(x: cx, y: cy + r), control1: CGPoint(x: cx + r * 0.55, y: cy + r * 0.18), control2: CGPoint(x: cx + r * 0.18, y: cy + r * 0.45))
        path.addCurve(to: CGPoint(x: cx - r, y: cy), control1: CGPoint(x: cx - r * 0.18, y: cy + r * 0.45), control2: CGPoint(x: cx - r * 0.55, y: cy + r * 0.18))
        path.addCurve(to: CGPoint(x: cx, y: cy - r), control1: CGPoint(x: cx - r * 0.55, y: cy - r * 0.18), control2: CGPoint(x: cx - r * 0.18, y: cy - r * 0.45))
        path.closeSubpath()
        return path
    }
}

struct PrimaryGradientButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(MACleanerTheme.accentGradient, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .brightness(configuration.isPressed ? 0.10 : 0)
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Color.white.opacity(configuration.isPressed ? 0.55 : 0.20), lineWidth: configuration.isPressed ? 1.5 : 1)
            }
            .shadow(color: Color.blue.opacity(configuration.isPressed ? 0.36 : 0.16), radius: configuration.isPressed ? 14 : 8, x: 0, y: 5)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.42)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.12), value: isEnabled)
    }
}

struct GlassButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.20 : 0.06))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(Color.white.opacity(configuration.isPressed ? 0.42 : 0.14), lineWidth: configuration.isPressed ? 1.5 : 1)
            }
            .shadow(color: Color.blue.opacity(configuration.isPressed ? 0.22 : 0), radius: configuration.isPressed ? 10 : 0, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.38)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.12), value: isEnabled)
    }
}

struct PressFeedbackButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .brightness(configuration.isPressed ? 0.08 : 0)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(isEnabled ? 1 : 0.42)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.12), value: isEnabled)
    }
}
