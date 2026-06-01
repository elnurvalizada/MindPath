import UIKit

/// A row of dots that tracks the current onboarding step.
final class OnboardingProgressView: UIView {

    private let totalSteps: Int
    private var dots: [UIView] = []

    init(steps: Int) {
        self.totalSteps = steps
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        build()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func build() {
        let stack = UIStackView()
        stack.axis      = .horizontal
        stack.spacing   = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        dots = (0..<totalSteps).map { _ in
            let dot = UIView()
            dot.layer.cornerRadius = 4
            dot.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(dot)
            dot.heightAnchor.constraint(equalToConstant: 8).isActive = true
            return dot
        }
        setStep(0)
    }

    /// `step` is zero-based.
    func setStep(_ step: Int) {
        dots.enumerated().forEach { i, dot in
            let active = i <= step
            UIView.animate(withDuration: 0.25) {
                dot.backgroundColor = active ? CBTColor.primary : CBTColor.border
            }
            let width: CGFloat = i == step ? 24 : 8
            if let w = dot.constraints.first(where: { $0.firstAttribute == .width }) {
                w.constant = width
            } else {
                dot.widthAnchor.constraint(equalToConstant: width).isActive = true
            }
        }
        UIView.animate(withDuration: 0.25) { self.layoutIfNeeded() }
    }
}
