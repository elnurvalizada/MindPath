import UIKit

/// Five animated bars that react to a normalised audio level (0 – 1).
final class WaveformView: UIView {

    // MARK: – Public

    /// Update this from the audio metering callback (main thread).
    var audioLevel: Float = 0.08 {
        didSet { targetAmplitude = CGFloat(max(0.08, min(1.0, audioLevel))) }
    }

    // MARK: – Private

    private let barCount    = 5
    private let barWidth:   CGFloat = 7
    private let barGap:     CGFloat = 9
    private let minH:       CGFloat = 6
    private let maxH:       CGFloat = 64

    private var bars:            [UIView] = []
    private var displayLink:     CADisplayLink?
    private var phase:           Double = 0
    private var targetAmplitude: CGFloat = 0.08
    private var currentAmplitude: CGFloat = 0.08  // smoothed

    // Phase offsets give each bar a different position in the sine cycle
    private let phaseOffsets: [Double] = [0, 0.8, 1.6, 2.4, 3.2]

    // MARK: – Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        buildBars()
    }

    required init?(coder: NSCoder) { fatalError() }

    override var intrinsicContentSize: CGSize {
        let w = CGFloat(barCount) * barWidth + CGFloat(barCount - 1) * barGap
        return CGSize(width: w, height: maxH)
    }

    // MARK: – Build

    private func buildBars() {
        let alphas: [CGFloat] = [0.45, 0.70, 1.0, 0.70, 0.45]
        bars = (0..<barCount).map { i in
            let v = UIView()
            v.backgroundColor  = CBTColor.primary.withAlphaComponent(alphas[i])
            v.layer.cornerRadius = barWidth / 2
            addSubview(v)
            return v
        }
    }

    // MARK: – Layout (position bars once bounds are known)

    override func layoutSubviews() {
        super.layoutSubviews()
        let totalW = CGFloat(barCount) * barWidth + CGFloat(barCount - 1) * barGap
        var x = bounds.midX - totalW / 2
        bars.forEach { bar in
            bar.frame = CGRect(x: x, y: bounds.midY - minH / 2, width: barWidth, height: minH)
            x += barWidth + barGap
        }
    }

    // MARK: – Animation control

    func startAnimating() {
        guard displayLink == nil else { return }
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    func stopAnimating() {
        displayLink?.invalidate()
        displayLink = nil
        UIView.animate(withDuration: 0.35, delay: 0, options: .curveEaseOut) {
            self.bars.forEach { $0.frame.size.height = self.minH
                                $0.center.y = self.bounds.midY }
        }
    }

    // MARK: – Tick (CADisplayLink)

    @objc private func tick() {
        phase += 0.07

        // Smooth amplitude toward target to avoid jitter
        currentAmplitude += (targetAmplitude - currentAmplitude) * 0.15

        let midY = bounds.midY
        bars.enumerated().forEach { i, bar in
            let sine   = (sin(phase + phaseOffsets[i]) + 1) / 2  // 0…1
            let h      = minH + (maxH * currentAmplitude - minH) * CGFloat(sine)
            bar.frame  = CGRect(x: bar.frame.origin.x,
                                y: midY - h / 2,
                                width: barWidth,
                                height: max(minH, h))
        }
    }
}
