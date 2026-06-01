import UIKit

final class OnboardingCompleteViewController: UIViewController {

    var onFinish: (() -> Void)?

    // MARK: – Subviews

    private let confettiLayer  = CAEmitterLayer()
    private let iconLabel      = UILabel()
    private let titleLabel     = UILabel()
    private let subtitleLabel  = UILabel()
    private let summaryCard    = CBTCard()
    private let startButton    = CBTButton(title: "Let's Begin", style: .primary)

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        navigationItem.hidesBackButton = true
        buildUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateIn()
        launchConfetti()
    }

    // MARK: – UI

    private func buildUI() {
        iconLabel.text          = "🎉"
        iconLabel.font          = UIFont.systemFont(ofSize: 80)
        iconLabel.textAlignment = .center
        iconLabel.alpha         = 0
        iconLabel.transform     = CGAffineTransform(scaleX: 0.5, y: 0.5)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        let name = UserProfile.name.isEmpty ? "there" : UserProfile.name
        titleLabel.text          = "You're all set, \(name)!"
        titleLabel.font          = CBTFont.largeTitle
        titleLabel.textColor     = CBTColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.alpha         = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.text          = "Your personalised CBT journey starts now"
        subtitleLabel.font          = CBTFont.subhead
        subtitleLabel.textColor     = CBTColor.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.alpha         = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        buildSummaryCard()
        summaryCard.alpha = 0
        summaryCard.translatesAutoresizingMaskIntoConstraints = false

        startButton.addTarget(self, action: #selector(didTapStart), for: .touchUpInside)
        startButton.alpha = 0
        startButton.translatesAutoresizingMaskIntoConstraints = false

        [iconLabel, titleLabel, subtitleLabel, summaryCard, startButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            iconLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            iconLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.xxxl * 1.5),

            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: CBTSpacing.lg),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.sm),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            summaryCard.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xxxl),
            summaryCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            summaryCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -CBTSpacing.xl),
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl)
        ])
    }

    private func buildSummaryCard() {
        let stack = UIStackView()
        stack.axis    = .vertical
        stack.spacing = CBTSpacing.md

        let heading = UILabel.make(style: CBTFont.headline)
        heading.text = "Your profile"
        stack.addArrangedSubview(heading)

        // Name row
        if !UserProfile.name.isEmpty {
            stack.addArrangedSubview(makeSummaryRow(icon: "👤", text: UserProfile.name))
        }

        // Goals
        let goals = UserProfile.goals
        if !goals.isEmpty {
            let short = goals.prefix(3).joined(separator: " · ")
            let suffix = goals.count > 3 ? " +\(goals.count - 3) more" : ""
            stack.addArrangedSubview(makeSummaryRow(icon: "🎯", text: short + suffix))
        }

        // Feature teaser rows
        stack.addArrangedSubview(makeDivider())

        let teasers: [(String, String)] = [
            ("💬", "AI chat ready"),
            ("🎮", "Mini-games unlocked"),
            ("📈", "Progress tracking on")
        ]
        teasers.forEach { icon, text in
            stack.addArrangedSubview(makeSummaryRow(icon: icon, text: text, accent: CBTColor.accent))
        }

        summaryCard.add(stack)
    }

    private func makeSummaryRow(icon: String, text: String, accent: UIColor? = nil) -> UIView {
        let row = UIStackView()
        row.axis      = .horizontal
        row.spacing   = CBTSpacing.md
        row.alignment = .center

        let iconLbl = UILabel()
        iconLbl.text = icon
        iconLbl.font = UIFont.systemFont(ofSize: 18)
        iconLbl.widthAnchor.constraint(equalToConstant: 28).isActive = true

        let textLbl = UILabel.make(style: CBTFont.bodyMedium, color: accent ?? CBTColor.textPrimary)
        textLbl.text = text

        row.addArrangedSubview(iconLbl)
        row.addArrangedSubview(textLbl)
        return row
    }

    private func makeDivider() -> UIView {
        let div = UIView()
        div.backgroundColor = CBTColor.border
        div.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return div
    }

    // MARK: – Animation

    private func animateIn() {
        UIView.animate(withDuration: 0.55, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
            self.iconLabel.alpha     = 1
            self.iconLabel.transform = .identity
        }
        UIView.animate(withDuration: 0.4, delay: 0.35) {
            self.titleLabel.alpha    = 1
            self.subtitleLabel.alpha = 1
        }
        UIView.animate(withDuration: 0.4, delay: 0.55) {
            self.summaryCard.alpha = 1
            self.startButton.alpha = 1
        }
    }

    private func launchConfetti() {
        confettiLayer.emitterPosition = CGPoint(x: view.bounds.midX, y: -10)
        confettiLayer.emitterSize     = CGSize(width: view.bounds.width, height: 1)
        confettiLayer.emitterShape    = .line
        confettiLayer.renderMode      = .additive

        let colors: [UIColor] = [CBTColor.primary, CBTColor.accent, .systemYellow, .systemPink, .systemOrange]
        confettiLayer.emitterCells = colors.map { color in
            let cell = CAEmitterCell()
            cell.birthRate    = 6
            cell.lifetime     = 4
            cell.velocity     = 200
            cell.velocityRange = 100
            cell.emissionLongitude = .pi
            cell.emissionRange    = .pi / 4
            cell.spin         = 2
            cell.spinRange     = 3
            cell.scaleRange    = 0.3
            cell.scale         = 0.4
            cell.color         = color.withAlphaComponent(0.85).cgColor
            cell.contents      = makeConfettiImage()
            return cell
        }

        view.layer.addSublayer(confettiLayer)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.confettiLayer.birthRate = 0
        }
    }

    private func makeConfettiImage() -> CGImage? {
        let size = CGSize(width: 8, height: 8)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        UIColor.white.setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        let img = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return img?.cgImage
    }

    // MARK: – Actions

    @objc private func didTapStart() {
        UserProfile.hasCompletedOnboarding = true
        onFinish?()
    }
}
