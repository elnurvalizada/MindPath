import UIKit

/// Toggleable chip used on the goals selection screen.
final class GoalChip: UIButton {

    let goalTitle: String

    override var isSelected: Bool {
        didSet { updateAppearance() }
    }

    init(title: String) {
        self.goalTitle = title
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setTitle(title, for: .normal)
        titleLabel?.font         = CBTFont.captionBold
        layer.cornerRadius       = CBTRadius.full
        layer.borderWidth        = 1.5
        contentEdgeInsets        = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        addTarget(self, action: #selector(toggle), for: .touchUpInside)
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func toggle() { isSelected.toggle() }

    private func updateAppearance() {
        UIView.animate(withDuration: 0.18) {
            if self.isSelected {
                self.backgroundColor  = CBTColor.primary
                self.layer.borderColor = CBTColor.primary.cgColor
                self.setTitleColor(.white, for: .normal)
                self.transform = CGAffineTransform(scaleX: 1.04, y: 1.04)
            } else {
                self.backgroundColor  = .clear
                self.layer.borderColor = CBTColor.border.cgColor
                self.setTitleColor(CBTColor.textSecondary, for: .normal)
                self.transform = .identity
            }
        }
    }
}
