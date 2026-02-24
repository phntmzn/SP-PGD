import AppKit
import QuartzCore
import ScreenSaver

@objc(PinkGreenGradientSaverView)
final class PinkGreenGradientSaverView: ScreenSaverView {
    private let startTime = CACurrentMediaTime()
    private let colorSpace = CGColorSpaceCreateDeviceRGB()

    private let pink = NSColor(calibratedRed: 1.00, green: 0.33, blue: 0.70, alpha: 1.0)
    private let green = NSColor(calibratedRed: 0.35, green: 0.92, blue: 0.45, alpha: 1.0)

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        animationTimeInterval = 1.0 / 30.0
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        animationTimeInterval = 1.0 / 30.0
    }

    override func animateOneFrame() {
        needsDisplay = true
    }

    override func draw(_ rect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }

        let t = CACurrentMediaTime() - startTime
        let swing = sin(t * 0.60)
        let drift = cos(t * 0.47)
        let alt = sin(t * 0.33)
        let bounds = self.bounds

        let start = CGPoint(
            x: bounds.minX + bounds.width * normalized(0.22 + 0.32 * swing),
            y: bounds.minY + bounds.height * normalized(0.24 + 0.28 * drift)
        )
        let end = CGPoint(
            x: bounds.minX + bounds.width * normalized(0.78 - 0.32 * swing),
            y: bounds.minY + bounds.height * normalized(0.76 - 0.28 * drift)
        )

        drawLinearBackground(in: context, start: start, end: end)

        let motion = min(bounds.width, bounds.height) * (isPreview ? 0.12 : 0.20)

        drawRadialBlob(
            in: context,
            color: pink,
            center: CGPoint(x: bounds.midX + motion * swing, y: bounds.midY - motion * drift),
            radius: bounds.width * 0.65,
            alpha: 0.68
        )
        drawRadialBlob(
            in: context,
            color: green,
            center: CGPoint(x: bounds.midX - motion * swing, y: bounds.midY + motion * 0.9 * drift),
            radius: bounds.width * 0.68,
            alpha: 0.64
        )
        drawRadialBlob(
            in: context,
            color: pink,
            center: CGPoint(x: bounds.midX - motion * 1.3 * drift, y: bounds.midY - motion * 1.1 * alt),
            radius: bounds.width * 0.72,
            alpha: 0.55
        )
        drawRadialBlob(
            in: context,
            color: green,
            center: CGPoint(x: bounds.midX + motion * 1.15 * alt, y: bounds.midY - motion * 1.25 * swing),
            radius: bounds.width * 0.75,
            alpha: 0.50
        )
        drawRadialBlob(
            in: context,
            color: .white,
            center: CGPoint(x: bounds.midX + motion * 0.7 * swing, y: bounds.midY + motion * 0.65 * drift),
            radius: bounds.width * 0.80,
            alpha: 0.18
        )

        context.setFillColor(NSColor(calibratedWhite: 0.0, alpha: 0.10).cgColor)
        context.fill(bounds)
    }

    private func drawLinearBackground(in context: CGContext, start: CGPoint, end: CGPoint) {
        let colors = [pink.cgColor, green.cgColor] as CFArray
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0, 1]) else { return }

        context.saveGState()
        context.setBlendMode(.normal)
        context.drawLinearGradient(gradient, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.restoreGState()
    }

    private func drawRadialBlob(in context: CGContext, color: NSColor, center: CGPoint, radius: CGFloat, alpha: CGFloat) {
        let outer = color.withAlphaComponent(0.0).cgColor
        let inner = color.withAlphaComponent(alpha).cgColor
        let colors = [inner, outer] as CFArray
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0, 1]) else { return }

        context.saveGState()
        context.setBlendMode(.screen)
        context.drawRadialGradient(
            gradient,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: radius,
            options: [.drawsAfterEndLocation]
        )
        context.restoreGState()
    }

    private func normalized(_ value: Double) -> Double {
        min(max(value, 0.0), 1.0)
    }
}
