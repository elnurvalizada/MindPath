import UIKit

final class RegisterViewController: UIViewController {

    // MARK: – Dependencies

    private let viewModel: AuthViewModel

    // MARK: – UI

    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let l = UILabel.make(style: CBTFont.largeTitle)
        l.text = "Create account"
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        l.text = "Join MindPath and start your wellness journey"
        return l
    }()

    private let nameField            = CBTTextField(placeholder: "Full name")
    private let emailField           = CBTTextField(placeholder: "Email")
    private let passwordField        = CBTTextField(placeholder: "Password", isSecure: true)
    private let confirmPasswordField = CBTTextField(placeholder: "Confirm password", isSecure: true)

    private let showPasswordButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "eye"), for: .normal)
        b.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        b.tintColor = CBTColor.textTertiary
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let showConfirmButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "eye"), for: .normal)
        b.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        b.tintColor = CBTColor.textTertiary
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let passwordHintLabel: UILabel = {
        let l = UILabel.make(style: CBTFont.caption, color: CBTColor.textTertiary)
        l.text = "Minimum 8 characters"
        return l
    }()

    private let registerButton = CBTButton(title: "Create Account", style: .primary)

    private let loginStack   = UIStackView()
    private let loginPrompt: UILabel = {
        let l = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        l.text = "Already have an account?"
        return l
    }()
    private let loginButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Sign In", for: .normal)
        b.setTitleColor(CBTColor.primary, for: .normal)
        b.titleLabel?.font = CBTFont.bodyMedium
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let a = UIActivityIndicatorView(style: .medium)
        a.color = CBTColor.textOnPrimary
        a.hidesWhenStopped = true
        a.translatesAutoresizingMaskIntoConstraints = false
        return a
    }()

    // MARK: – Init

    init(viewModel: AuthViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("use init(viewModel:)") }

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        configureNavigationBar()
        setupScrollView()
        setupLayout()
        setupActions()
        bindViewModel()
        setupKeyboardDismiss()
    }

    // MARK: – Navigation bar

    private func configureNavigationBar() {
        title = "Sign Up"
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        navigationItem.standardAppearance  = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = CBTColor.primary
    }

    // MARK: – Layout

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        contentView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func setupLayout() {
        let hPad = CBTSpacing.xl

        // Password visibility toggles
        passwordField.textField.rightView        = showPasswordButton
        passwordField.textField.rightViewMode    = .always
        confirmPasswordField.textField.rightView = showConfirmButton
        confirmPasswordField.textField.rightViewMode = .always

        // Fields stack
        let fieldsStack = UIStackView(arrangedSubviews: [
            nameField, emailField, passwordField, passwordHintLabel, confirmPasswordField
        ])
        fieldsStack.axis    = .vertical
        fieldsStack.spacing = CBTSpacing.base
        fieldsStack.translatesAutoresizingMaskIntoConstraints = false

        // Card
        let card = CBTCard(padding: CBTSpacing.xl)
        card.translatesAutoresizingMaskIntoConstraints = false
        registerButton.addSubview(activityIndicator)
        card.contentStack.axis    = .vertical
        card.contentStack.spacing = CBTSpacing.lg
        card.contentStack.addArrangedSubview(fieldsStack)
        card.contentStack.addArrangedSubview(registerButton)

        // Login row
        loginStack.axis      = .horizontal
        loginStack.spacing   = CBTSpacing.xs
        loginStack.alignment = .center
        loginStack.translatesAutoresizingMaskIntoConstraints = false
        loginStack.addArrangedSubview(loginPrompt)
        loginStack.addArrangedSubview(loginButton)

        [titleLabel, subtitleLabel, card, loginStack].forEach {
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.xl),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: hPad),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -hPad),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.xs),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            card.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xl),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: hPad),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -hPad),

            activityIndicator.centerXAnchor.constraint(equalTo: registerButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: registerButton.centerYAnchor),

            loginStack.topAnchor.constraint(equalTo: card.bottomAnchor, constant: CBTSpacing.xl),
            loginStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loginStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -CBTSpacing.xxl)
        ])
    }

    // MARK: – Actions

    private func setupActions() {
        registerButton.addTarget(self, action: #selector(didTapRegister), for: .touchUpInside)
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        showPasswordButton.addTarget(self, action: #selector(didTapShowPassword), for: .touchUpInside)
        showConfirmButton.addTarget(self, action: #selector(didTapShowConfirm), for: .touchUpInside)

        nameField.textField.autocapitalizationType  = .words
        nameField.textField.autocorrectionType      = .no
        nameField.textField.returnKeyType           = .next
        nameField.textField.delegate                = self

        emailField.textField.keyboardType           = .emailAddress
        emailField.textField.autocapitalizationType = .none
        emailField.textField.autocorrectionType     = .no
        emailField.textField.returnKeyType          = .next
        emailField.textField.delegate               = self

        passwordField.textField.returnKeyType       = .next
        passwordField.textField.delegate            = self

        confirmPasswordField.textField.returnKeyType = .done
        confirmPasswordField.textField.delegate      = self
    }

    @objc private func didTapRegister() {
        [nameField, emailField, passwordField, confirmPasswordField].forEach { $0.clearError() }
        viewModel.register(
            name: nameField.text,
            email: emailField.text,
            password: passwordField.text,
            confirmPassword: confirmPasswordField.text
        )
    }

    @objc private func didTapLogin() {
        viewModel.onShowLogin?()
    }

    @objc private func didTapShowPassword() {
        showPasswordButton.isSelected.toggle()
        passwordField.textField.isSecureTextEntry = !showPasswordButton.isSelected
    }

    @objc private func didTapShowConfirm() {
        showConfirmButton.isSelected.toggle()
        confirmPasswordField.textField.isSecureTextEntry = !showConfirmButton.isSelected
    }

    // MARK: – ViewModel binding

    private func bindViewModel() {
        viewModel.onLoadingChanged = { [weak self] loading in
            guard let self else { return }
            if loading {
                self.registerButton.setTitle(nil, for: .normal)
                self.activityIndicator.startAnimating()
                self.registerButton.isEnabled = false
            } else {
                self.activityIndicator.stopAnimating()
                self.registerButton.setTitle("Create Account", for: .normal)
                self.registerButton.isEnabled = true
            }
        }

        viewModel.onFieldError = { [weak self] field, message in
            guard let self else { return }
            switch field {
            case .name:
                self.nameField.showError(message)
                self.shake(self.nameField)
            case .email:
                self.emailField.showError(message)
                self.shake(self.emailField)
            case .password:
                self.passwordField.showError(message)
                self.shake(self.passwordField)
            case .confirmPassword:
                self.confirmPasswordField.showError(message)
                self.shake(self.confirmPasswordField)
            }
        }
    }

    // MARK: – Helpers

    private func shake(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.4
        animation.values   = [-8, 8, -6, 6, -4, 4, 0]
        view.layer.add(animation, forKey: "shake")
    }

    private func setupKeyboardDismiss() {
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
}

// MARK: – UITextFieldDelegate

extension RegisterViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameField.textField:            emailField.textField.becomeFirstResponder()
        case emailField.textField:           passwordField.textField.becomeFirstResponder()
        case passwordField.textField:        confirmPasswordField.textField.becomeFirstResponder()
        case confirmPasswordField.textField: textField.resignFirstResponder(); didTapRegister()
        default: textField.resignFirstResponder()
        }
        return true
    }
}
