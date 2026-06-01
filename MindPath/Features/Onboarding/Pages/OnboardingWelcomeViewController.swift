import UIKit

final class OnboardingWelcomeViewController: UIViewController {

    var onNext: (() -> Void)?

    // MARK: – Subviews

    private let gradientLayer = CAGradientLayer()
    private let logoLabel     = UILabel()
    private let titleLabel    = UILabel()
    private let subtitleLabel = UILabel()
    private let startButton   = CBTButton(title: "Get Started", style: .primary)

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    // MARK: – UI

    private func buildUI() {
        // Soft gradient background
        gradientLayer.colors = [
            UIColor(hex: "#EBF4FF").cgColor,
            UIColor(hex: "#F7FBFF").cgColor,
            CBTColor.background.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.2, y: 0)
        gradientLayer.endPoint   = CGPoint(x: 0.8, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)

        // Logo
        logoLabel.text          = "🧠"
        logoLabel.font          = UIFont.systemFont(ofSize: 80)
        logoLabel.textAlignment = .center
        logoLabel.translatesAutoresizingMaskIntoConstraints = false

        // Title
        titleLabel.text          = "MindPath"
        titleLabel.font          = CBTFont.display
        titleLabel.textColor     = CBTColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Subtitle
        subtitleLabel.text          = "Your pocket companion\nfor mental wellness"
        subtitleLabel.font          = CBTFont.title2
        subtitleLabel.textColor     = CBTColor.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Feature rows
        let features = makeFeatureStack()

        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.addTarget(self, action: #selector(didTapStart), for: .touchUpInside)

        [logoLabel, titleLabel, subtitleLabel, features, startButton].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            logoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.xxxl),

            titleLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: CBTSpacing.base),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.sm),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            features.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xxxl),
            features.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            features.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -CBTSpacing.xl),
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl)
        ])
    }

    private func makeFeatureStack() -> UIView {
        let rows: [(String, String)] = [
            ("💬", "AI-guided CBT conversations"),
            ("🎮", "Therapeutic mini-games"),
            ("📈", "Track your progress & streaks")
        ]
        let stack = UIStackView()
        stack.axis    = .vertical
        stack.spacing = CBTSpacing.base
        stack.translatesAutoresizingMaskIntoConstraints = false

        rows.forEach { emoji, text in
            let row = UIStackView()
            row.axis    = .horizontal
            row.spacing = CBTSpacing.md
            row.alignment = .center

            let icon = UILabel()
            icon.text = emoji
            icon.font = UIFont.systemFont(ofSize: 24)
            icon.widthAnchor.constraint(equalToConstant: 36).isActive = true

            let label = UILabel.make(style: CBTFont.bodyMedium, color: CBTColor.textSecondary)
            label.text = text

            row.addArrangedSubview(icon)
            row.addArrangedSubview(label)
            stack.addArrangedSubview(row)
        }
        return stack
    }

    // MARK: – Actions

    @objc private func didTapStart() {
        onNext?()
    }
}
