import UIKit

/// Tappable game recommendation card embedded inside an AI message bubble.
final class GameRecommendationView: UIView {

    var onTap: ((String) -> Void)?
    private var gameID: String = ""

    // MARK: – Subviews

    private let emojiLabel  = UILabel.make(style: CBTFont.title2)
    private let titleLabel  = UILabel.make(style: CBTFont.headline, color: CBTColor.primary)
    private let skillLabel  = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary)
    private let arrowLabel  = UILabel.make(style: CBTFont.bodyMedium, color: CBTColor.primary)

    // MARK: – Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Setup

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor   = CBTColor.primaryLight.withAlphaComponent(0.25)
        layer.cornerRadius = CBTRadius.md
        layer.borderWidth  = 1
        layer.borderColor  = CBTColor.primaryLight.cgColor

        arrowLabel.text = "Play →"

        let textStack = UIStackView(arrangedSubviews: [titleLabel, skillLabel])
        textStack.axis    = .vertical
        textStack.spacing = 2
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let row = UIStackView(arrangedSubviews: [emojiLabel, textStack, UIView(), arrowLabel])
        row.axis      = .horizontal
        row.spacing   = CBTSpacing.sm
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: CBTSpacing.sm),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: CBTSpacing.md),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -CBTSpacing.md),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -CBTSpacing.sm)
        ])

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
        isUserInteractionEnabled = true
    }

    // MARK: – Configure

    func configure(with recommendation: GameRecommendation) {
        gameID          = recommendation.gameID
        emojiLabel.text = recommendation.emoji
        titleLabel.text = recommendation.title
        skillLabel.text = recommendation.skill
    }

    // MARK: – Interaction

    @objc private func tapped() {
        UIView.animate(withDuration: 0.1, animations: { self.alpha = 0.6 }) { _ in
            UIView.animate(withDuration: 0.1) { self.alpha = 1 }
        }
        onTap?(gameID)
    }
}
