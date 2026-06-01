import UIKit

/// Circular progress ring. Stroke starts at 12 o'clock and fills clockwise.
final class CBTProgressRing: UIView {

    // MARK: – Public

    var progress: CGFloat = 0 {
        didSet { setProgress(progress, animated: true) }
    }

    // MARK: – Private

    private let trackLayer     = CAShapeLayer()
    private let progressLayer  = CAShapeLayer()
    private let valueLabel     = UILabel()
    private let captionLabel   = UILabel()
    private let lineWidth:  CGFloat

    // MARK: – Init

    init(diameter:     CGFloat = 120,
         trackColor:   UIColor  = CBTColor.surfaceElevated,
         ringColor:    UIColor  = CBTColor.primary,
         lineWidth:    CGFloat  = 10) {
        self.lineWidth = lineWidth
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: diameter),
            heightAnchor.constraint(equalToConstant: diameter)
        ])
        setupLayers(trackColor: trackColor, ringColor: ringColor)
        setupLabels()
    }

    required init?(coder: NSCoder) { fatalError("use init(diameter:)") }

    // MARK: – Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        // Both layers share the same path; strokeEnd on progressLayer controls fill.
        // Arc starts at -π/2 (12 o'clock) so no layer transform is needed.
        let path = circlePath()
        trackLayer.path    = path
        progressLayer.path = path
    }

    // MARK: – Setup

    private func setupLayers(trackColor: UIColor, ringColor: UIColor) {
        for layer in [trackLayer, progressLayer] {
            layer.fillColor  = UIColor.clear.cgColor
            layer.lineWidth  = lineWidth
            layer.lineCap    = .round
            self.layer.addSublayer(layer)
        }
        trackLayer.strokeColor    = trackColor.cgColor
        trackLayer.strokeEnd      = 1

        progressLayer.strokeColor = ringColor.cgColor
        progressLayer.strokeStart = 0
        progressLayer.strokeEnd   = 0
    }

    private func setupLabels() {
        valueLabel.font          = CBTFont.title
        valueLabel.textColor     = CBTColor.textPrimary
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        captionLabel.font          = CBTFont.micro
        captionLabel.textColor     = CBTColor.textSecondary
        captionLabel.textAlignment = .center
        captionLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [valueLabel, captionLabel])
        stack.axis    = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    // MARK: – Path

    private func circlePath() -> CGPath {
        let diameter = min(bounds.width, bounds.height)
        let radius   = (diameter - lineWidth) / 2
        let center   = CGPoint(x: bounds.midX, y: bounds.midY)
        return UIBezierPath(
            arcCenter:  center,
            radius:     radius,
            startAngle: -.pi / 2,       // 12 o'clock
            endAngle:    .pi * 3 / 2,   // full circle back to 12
            clockwise:   true
        ).cgPath
    }

    // MARK: – Animation

    private func setProgress(_ value: CGFloat, animated: Bool) {
        let clamped = max(0, min(1, value))
        valueLabel.text = "\(Int(clamped * 100))%"

        CATransaction.begin()
        CATransaction.setDisableActions(!animated)
        if animated {
            let anim             = CABasicAnimation(keyPath: "strokeEnd")
            anim.fromValue       = progressLayer.presentation()?.strokeEnd ?? progressLayer.strokeEnd
            anim.toValue         = clamped
            anim.duration        = 0.65
            anim.timingFunction  = CAMediaTimingFunction(name: .easeOut)
            progressLayer.add(anim, forKey: "strokeEnd")
        }
        progressLayer.strokeEnd = clamped
        CATransaction.commit()
    }

    func setCaption(_ text: String) {
        captionLabel.text = text
    }
}
