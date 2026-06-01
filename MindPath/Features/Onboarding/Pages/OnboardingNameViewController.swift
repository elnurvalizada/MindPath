import UIKit

final class OnboardingNameViewController: UIViewController {

    var onNext: (() -> Void)?

    // MARK: – Subviews

    private let progressView  = OnboardingProgressView(steps: 4)
    private let iconLabel     = UILabel()
    private let titleLabel    = UILabel()
    private let subtitleLabel = UILabel()
    private let nameField     = CBTTextField(placeholder: "Your first name")
    private let continueButton = CBTButton(title: "Continue", style: .primary)

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        buildUI()
        progressView.setStep(1)
        updateButton()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        nameField.textField.becomeFirstResponder()
    }

    // MARK: – UI

    private func buildUI() {
        progressView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(progressView)

        iconLabel.text          = "👋"
        iconLabel.font          = UIFont.systemFont(ofSize: 60)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text          = "What's your name?"
        titleLabel.font          = CBTFont.largeTitle
        titleLabel.textColor     = CBTColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.text          = "I'll use this to personalise your experience"
        subtitleLabel.font          = CBTFont.subhead
        subtitleLabel.textColor     = CBTColor.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        nameField.translatesAutoresizingMaskIntoConstraints = false
        nameField.textField.returnKeyType      = .done
        nameField.textField.autocapitalizationType = .words
        nameField.textField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)
        nameField.textField.delegate           = self
        nameField.onTextChange = { [weak self] _ in self?.updateButton() }

        continueButton.addTarget(self, action: #selector(didTapContinue), for: .touchUpInside)
        continueButton.translatesAutoresizingMaskIntoConstraints = false

        [progressView, iconLabel, titleLabel, subtitleLabel, nameField, continueButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.base),
            progressView.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            iconLabel.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: CBTSpacing.xxxl),
            iconLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: CBTSpacing.lg),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.sm),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            nameField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xxxl),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            continueButton.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: CBTSpacing.xl),
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl)
        ])
    }

    // MARK: – State

    private func updateButton() {
        let valid = !nameField.text.trimmingCharacters(in: .whitespaces).isEmpty
        continueButton.isEnabled = valid
        continueButton.alpha     = valid ? 1 : 0.45
    }

    // MARK: – Actions

    @objc private func nameChanged() { updateButton() }

    @objc private func didTapContinue() {
        let name = nameField.text.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        UserProfile.name = name
        view.endEditing(true)
        onNext?()
    }
}

extension OnboardingNameViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        didTapContinue()
        return true
    }
}
