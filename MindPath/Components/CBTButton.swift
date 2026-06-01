import UIKit

/// Branded button with three visual styles.
final class CBTButton: UIButton {

    enum Style { case primary, secondary, ghost, danger }

    // MARK: – Init

    init(title: String, style: Style = .primary) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        apply(style: style)
        setTitle(title, for: .normal)
        heightAnchor.constraint(equalToConstant: 52).isActive = true
        layer.cornerRadius = CBTRadius.lg
        titleLabel?.font = CBTFont.headline
    }

    required init?(coder: NSCoder) { fatalError("use init(title:style:)") }

    // MARK: – Style

    private func apply(style: Style) {
        var config = UIButton.Configuration.filled()
        config.contentInsets = NSDirectionalEdgeInsets(
            top: 0, leading: CBTSpacing.xl, bottom: 0, trailing: CBTSpacing.xl)

        switch style {
        case .primary:
            config.baseBackgroundColor = CBTColor.primary
            config.baseForegroundColor = CBTColor.textOnPrimary
        case .secondary:
            config.baseBackgroundColor = CBTColor.primaryLight
            config.baseForegroundColor = CBTColor.primaryDark
        case .ghost:
            config.baseBackgroundColor = .clear
            config.baseForegroundColor = CBTColor.primary
            layer.borderWidth = 1.5
            layer.borderColor = CBTColor.primary.cgColor
        case .danger:
            config.baseBackgroundColor = CBTColor.danger
            config.baseForegroundColor = CBTColor.textOnPrimary
        }

        configuration = config
        configurationUpdateHandler = { [weak self] button in
            guard let self else { return }
            self.alpha = button.state == .disabled ? 0.45 : 1.0
            self.transform = button.state == .highlighted
                ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
        }
    }
}
