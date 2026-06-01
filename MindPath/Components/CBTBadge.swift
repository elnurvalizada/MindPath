import UIKit

/// Small pill badge — used for streaks, mood tags, difficulty labels, etc.
final class CBTBadge: UIView {

    private let label = UILabel()

    // MARK: – Init

    init(text: String, color: UIColor = CBTColor.primary) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = CBTRadius.full

        backgroundColor = color.withAlphaComponent(0.15)

        label.text      = text
        label.font      = CBTFont.captionBold
        label.textColor = color
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: CBTSpacing.xs),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -CBTSpacing.xs),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: CBTSpacing.md),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -CBTSpacing.md)
        ])
    }

    required init?(coder: NSCoder) { fatalError("use init(text:color:)") }

    func update(text: String, color: UIColor) {
        label.text            = text
        label.textColor       = color
        backgroundColor       = color.withAlphaComponent(0.15)
    }
}
