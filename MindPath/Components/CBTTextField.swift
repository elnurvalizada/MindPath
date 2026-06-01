import UIKit

/// Branded text field with floating placeholder label and validation state.
final class CBTTextField: UIView {

    // MARK: – Public

    var text: String { textField.text ?? "" }
    var onTextChange: ((String) -> Void)?

    // MARK: – Private

    private let containerView  = UIView()
    private let floatingLabel  = UILabel()
    let textField              = UITextField()
    private let errorLabel     = UILabel()

    private let placeholderText: String

    // MARK: – Init

    init(placeholder: String, isSecure: Bool = false) {
        self.placeholderText = placeholder
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setup(isSecure: isSecure)
    }

    required init?(coder: NSCoder) { fatalError("use init(placeholder:)") }

    // MARK: – Setup

    private func setup(isSecure: Bool) {
        // Container
        containerView.layer.cornerRadius = CBTRadius.md
        containerView.layer.borderWidth  = 1.5
        containerView.layer.borderColor  = CBTColor.border.cgColor
        containerView.backgroundColor    = CBTColor.surface
        containerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerView)

        // Floating label
        floatingLabel.text      = placeholderText
        floatingLabel.font      = CBTFont.body
        floatingLabel.textColor = CBTColor.textTertiary
        floatingLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(floatingLabel)

        // Text field
        textField.font               = CBTFont.body
        textField.textColor          = CBTColor.textPrimary
        textField.isSecureTextEntry  = isSecure
        textField.tintColor          = CBTColor.primary
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        textField.addTarget(self, action: #selector(editingBegan), for: .editingDidBegin)
        textField.addTarget(self, action: #selector(editingEnded), for: .editingDidEnd)
        containerView.addSubview(textField)

        // Error label
        errorLabel.font      = CBTFont.caption
        errorLabel.textColor = CBTColor.danger
        errorLabel.isHidden  = true
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(errorLabel)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 56),

            floatingLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: CBTSpacing.base),
            floatingLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),

            textField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: CBTSpacing.base),
            textField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -CBTSpacing.base),
            textField.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -CBTSpacing.xs),
            textField.topAnchor.constraint(equalTo: containerView.topAnchor, constant: CBTSpacing.lg),

            errorLabel.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: CBTSpacing.xs),
            errorLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: CBTSpacing.base),
            errorLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    // MARK: – State

    func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        containerView.layer.borderColor = CBTColor.danger.cgColor
    }

    func clearError() {
        errorLabel.isHidden = true
        containerView.layer.borderColor = CBTColor.border.cgColor
    }

    // MARK: – Floating label animation

    @objc private func editingBegan() {
        animateLabel(up: true)
        containerView.layer.borderColor = CBTColor.primary.cgColor
    }

    @objc private func editingEnded() {
        if textField.text?.isEmpty == true { animateLabel(up: false) }
        containerView.layer.borderColor = CBTColor.border.cgColor
    }

    @objc private func textChanged() {
        onTextChange?(textField.text ?? "")
    }

    private func animateLabel(up: Bool) {
        UIView.animate(withDuration: 0.2) {
            self.floatingLabel.transform = up
                ? CGAffineTransform(translationX: 0, y: -10).scaledBy(x: 0.75, y: 0.75)
                : .identity
            self.floatingLabel.textColor = up ? CBTColor.primary : CBTColor.textTertiary
        }
    }
}
