import UIKit

// MARK: – Data model

struct ChartDataPoint {
    let label: String   // x-axis tick label
    let value: CGFloat  // 0.0 … 1.0 (normalised)
}

// MARK: – LineChartView

final class LineChartView: UIView {

    // Configuration
    var lineColor: UIColor     = CBTColor.primary
    var animationDuration: CFTimeInterval = 0.7

    // Layout constants
    private let yAxisWidth:    CGFloat = 36
    private let xAxisHeight:   CGFloat = 28
    private let topPad:        CGFloat = 16
    private let dotRadius:     CGFloat = 4

    // Layers
    private let gridLayer      = CAShapeLayer()
    private let fillLayer      = CAGradientLayer()
    private let fillMaskLayer  = CAShapeLayer()
    private let lineLayer      = CAShapeLayer()
    private var dotLayers:     [CAShapeLayer] = []

    // Label views
    private var xLabels: [UILabel] = []
    private var yLabels: [UILabel] = []

    private var dataPoints: [ChartDataPoint] = []

    // MARK: – Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Public API

    func setData(_ points: [ChartDataPoint], animated: Bool = true) {
        dataPoints = points
        setNeedsLayout()
        layoutIfNeeded()
        redraw(animated: animated)
    }

    // MARK: – Layer setup

    private func setupLayers() {
        backgroundColor = .clear

        // Grid (static, no animation)
        gridLayer.fillColor   = nil
        gridLayer.strokeColor = CBTColor.border.withAlphaComponent(0.6).cgColor
        gridLayer.lineWidth   = 1
        layer.addSublayer(gridLayer)

        // Gradient fill below the line
        fillLayer.colors   = [lineColor.withAlphaComponent(0.22).cgColor,
                               lineColor.withAlphaComponent(0).cgColor]
        fillLayer.startPoint = CGPoint(x: 0.5, y: 0)
        fillLayer.endPoint   = CGPoint(x: 0.5, y: 1)
        fillMaskLayer.fillColor   = UIColor.white.cgColor
        fillMaskLayer.strokeColor = nil
        fillLayer.mask = fillMaskLayer
        layer.addSublayer(fillLayer)

        // Line on top
        lineLayer.fillColor   = nil
        lineLayer.strokeColor = lineColor.cgColor
        lineLayer.lineWidth   = 2.5
        lineLayer.lineCap     = .round
        lineLayer.lineJoin    = .round
        layer.addSublayer(lineLayer)
    }

    // MARK: – Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !dataPoints.isEmpty else { return }
        buildAxisLabels()
        redraw(animated: false)
    }

    // MARK: – Drawing

    private func redraw(animated: Bool) {
        guard !dataPoints.isEmpty, bounds.width > 0 else { return }

        let chartRect = CGRect(
            x: yAxisWidth,
            y: topPad,
            width: bounds.width - yAxisWidth,
            height: bounds.height - topPad - xAxisHeight
        )

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        // Grid
        gridLayer.frame = bounds
        gridLayer.path  = buildGridPath(in: chartRect)

        // Fill area
        fillLayer.frame    = chartRect
        let fillPath        = buildAreaPath(in: chartRect)
        fillMaskLayer.frame = CGRect(origin: .zero, size: chartRect.size)
        fillMaskLayer.path  = fillPath

        // Line
        lineLayer.frame = chartRect
        let linePath    = buildLinePath(in: chartRect)
        lineLayer.path  = linePath

        CATransaction.commit()

        // Animate
        if animated {
            animateLine()
            animateFill()
        }

        // Dots
        buildDots(in: chartRect, animated: animated)
    }

    private func buildLinePath(in rect: CGRect) -> CGPath {
        guard dataPoints.count > 1 else { return UIBezierPath().cgPath }
        let pts = points(for: dataPoints, in: rect)
        return smoothPath(through: pts).cgPath
    }

    private func buildAreaPath(in rect: CGRect) -> CGPath {
        guard dataPoints.count > 1 else { return UIBezierPath().cgPath }
        let pts  = points(for: dataPoints, in: rect)
        let line = smoothPath(through: pts)
        line.addLine(to: CGPoint(x: pts.last!.x, y: rect.height))
        line.addLine(to: CGPoint(x: pts.first!.x, y: rect.height))
        line.close()
        return line.cgPath
    }

    private func buildGridPath(in rect: CGRect) -> CGPath {
        let path = UIBezierPath()
        let steps = 4   // 0%, 25%, 50%, 75%, 100%
        for i in 0...steps {
            let y = rect.minY + rect.height * (1 - CGFloat(i) / CGFloat(steps))
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path.cgPath
    }

    // MARK: – Smooth bezier through points

    private func smoothPath(through pts: [CGPoint]) -> UIBezierPath {
        let path = UIBezierPath()
        guard pts.count > 1 else { return path }
        path.move(to: pts[0])
        for i in 1..<pts.count {
            let prev    = pts[i - 1]
            let current = pts[i]
            let cp1 = CGPoint(x: prev.x + (current.x - prev.x) * 0.4, y: prev.y)
            let cp2 = CGPoint(x: current.x - (current.x - prev.x) * 0.4, y: current.y)
            path.addCurve(to: current, controlPoint1: cp1, controlPoint2: cp2)
        }
        return path
    }

    // MARK: – Coordinate conversion

    private func points(for data: [ChartDataPoint], in rect: CGRect) -> [CGPoint] {
        guard data.count > 1 else { return [] }
        return data.enumerated().map { i, pt in
            let x = rect.minX + rect.width * CGFloat(i) / CGFloat(data.count - 1)
            let y = rect.minY + rect.height * (1 - pt.value)
            return CGPoint(x: x - rect.minX, y: y - rect.minY)
        }
    }

    // MARK: – Dots

    private func buildDots(in rect: CGRect, animated: Bool) {
        dotLayers.forEach { $0.removeFromSuperlayer() }
        dotLayers = []

        let pts = points(for: dataPoints, in: rect)
        let delay = animated ? animationDuration * 0.8 : 0

        for (i, pt) in pts.enumerated() {
            let dot = CAShapeLayer()
            let frame = CGRect(
                x: rect.minX + pt.x - dotRadius,
                y: rect.minY + pt.y - dotRadius,
                width: dotRadius * 2,
                height: dotRadius * 2
            )
            dot.path        = UIBezierPath(ovalIn: CGRect(origin: .zero, size: frame.size)).cgPath
            dot.fillColor   = lineColor.cgColor
            dot.strokeColor = UIColor.white.cgColor
            dot.lineWidth   = 1.5
            dot.frame       = frame
            layer.addSublayer(dot)
            dotLayers.append(dot)

            if animated {
                dot.transform = CATransform3DMakeScale(0, 0, 1)
                dot.opacity   = 0
                let anim                  = CABasicAnimation(keyPath: "transform")
                anim.toValue             = CATransform3DIdentity
                anim.duration            = 0.3
                anim.timingFunction      = CAMediaTimingFunction(name: .easeOut)
                anim.beginTime           = CACurrentMediaTime() + delay + Double(i) * 0.04
                anim.fillMode            = .both
                anim.isRemovedOnCompletion = false
                let fade                 = CABasicAnimation(keyPath: "opacity")
                fade.toValue             = 1
                fade.duration            = 0.2
                fade.beginTime           = anim.beginTime
                fade.fillMode            = .both
                fade.isRemovedOnCompletion = false
                dot.add(anim, forKey: "scale")
                dot.add(fade, forKey: "fade")
            }
        }
    }

    // MARK: – Animations

    private func animateLine() {
        let anim                   = CABasicAnimation(keyPath: "strokeEnd")
        anim.fromValue             = 0
        anim.toValue               = 1
        anim.duration              = animationDuration
        anim.timingFunction        = CAMediaTimingFunction(name: .easeInEaseOut)
        anim.fillMode              = .both
        anim.isRemovedOnCompletion = false
        lineLayer.strokeEnd        = 1
        lineLayer.add(anim, forKey: "draw")
    }

    private func animateFill() {
        let anim                   = CABasicAnimation(keyPath: "opacity")
        anim.fromValue             = 0
        anim.toValue               = 1
        anim.duration              = animationDuration * 1.1
        anim.timingFunction        = CAMediaTimingFunction(name: .easeIn)
        anim.fillMode              = .both
        anim.isRemovedOnCompletion = false
        fillLayer.opacity          = 1
        fillLayer.add(anim, forKey: "fade")
    }

    // MARK: – Axis labels

    private func buildAxisLabels() {
        (xLabels + yLabels).forEach { $0.removeFromSuperview() }
        xLabels = []
        yLabels = []

        let chartRect = CGRect(
            x: yAxisWidth,
            y: topPad,
            width: bounds.width - yAxisWidth,
            height: bounds.height - topPad - xAxisHeight
        )

        // X-axis
        let n = dataPoints.count
        let step = max(1, n / 6)    // show at most ~6 labels
        for i in stride(from: 0, through: n - 1, by: step) {
            let pt  = dataPoints[i]
            let x   = chartRect.minX + chartRect.width * CGFloat(i) / CGFloat(n - 1)
            let lbl = makeAxisLabel(pt.label)
            lbl.frame = CGRect(x: x - 24, y: bounds.height - xAxisHeight + 4, width: 48, height: 20)
            addSubview(lbl)
            xLabels.append(lbl)
        }

        // Y-axis: Low / Mid / High
        let yTicks: [(String, CGFloat)] = [("High", 0), ("Mid", 0.5), ("Low", 1)]
        for (text, ratio) in yTicks {
            let y   = chartRect.minY + chartRect.height * ratio
            let lbl = makeAxisLabel(text)
            lbl.textAlignment = .right
            lbl.frame = CGRect(x: 0, y: y - 10, width: yAxisWidth - 6, height: 20)
            addSubview(lbl)
            yLabels.append(lbl)
        }
    }

    private func makeAxisLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text          = text
        l.font          = CBTFont.micro
        l.textColor     = CBTColor.textTertiary
        l.textAlignment = .center
        return l
    }

    // MARK: – Color update

    func updateLineColor(_ color: UIColor) {
        lineColor = color
        lineLayer.strokeColor = color.cgColor
        fillLayer.colors = [color.withAlphaComponent(0.22).cgColor,
                            color.withAlphaComponent(0).cgColor]
        dotLayers.forEach { $0.fillColor = color.cgColor }
    }
}
