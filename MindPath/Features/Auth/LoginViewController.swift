import UIKit

final class LoginViewController: UIViewController {

    // MARK: – Dependencies

    private let viewModel: AuthViewModel

    // MARK: – UI

    private let scrollView   = UIScrollView()
    private let contentView  = UIView()

    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.image       = UIImage(systemName: "brain.head.profile")
        iv.tintColor   = CBTColor.primary
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel.make(style: CBTFont.largeTitle, alignment: .center)
        l.text = "Welcome back"
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary, alignment: .center)
        l.text = "Sign in to continue your journey"
        return l
    }()

    private let emailField    = CBTTextField(placeholder: "Email", isSecure: false)
    private let passwordField = CBTTextField(placeholder: "Password", isSecure: true)

    private let showPasswordButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "eye"), for: .normal)
        b.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        b.tintColor = CBTColor.textTertiary
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let loginButton   = CBTButton(title: "Sign In", style: .primary)
    private let forgotButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Forgot password?", for: .normal)
        b.setTitleColor(CBTColor.primary, for: .normal)
        b.titleLabel?.font = CBTFont.subhead
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let signUpStack  = UIStackView()
    private let signUpPrompt: UILabel = {
        let l = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        l.text = "Don't have an account?"
        return l
    }()
    private let signUpButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Sign Up", for: .normal)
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
        setupScrollView()
        setupLayout()
        setupActions()
        bindViewModel()
        setupKeyboardDismiss()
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

        // Card container
        let card = CBTCard(padding: CBTSpacing.xl)
        card.translatesAutoresizingMaskIntoConstraints = false

        // Password visibility toggle inside passwordField
        passwordField.textField.rightView = showPasswordButton
        passwordField.textField.rightViewMode = .always

        // Sign-up row
        signUpStack.axis      = .horizontal
        signUpStack.spacing   = CBTSpacing.xs
        signUpStack.alignment = .center
        signUpStack.translatesAutoresizingMaskIntoConstraints = false
        signUpStack.addArrangedSubview(signUpPrompt)
        signUpStack.addArrangedSubview(signUpButton)

        // Fields stack inside card
        let fieldsStack = UIStackView(arrangedSubviews: [emailField, passwordField])
        fieldsStack.axis    = .vertical
        fieldsStack.spacing = CBTSpacing.base
        fieldsStack.translatesAutoresizingMaskIntoConstraints = false

        // Loader overlay on button
        loginButton.addSubview(activityIndicator)

        card.contentStack.axis      = .vertical
        card.contentStack.spacing   = CBTSpacing.lg
        card.contentStack.addArrangedSubview(fieldsStack)
        card.contentStack.addArrangedSubview(loginButton)
        card.contentStack.addArrangedSubview(forgotButton)

        [logoImageView, titleLabel, subtitleLabel, card, signUpStack].forEach {
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            logoImageView.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.xxxl),
            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 72),
            logoImageView.heightAnchor.constraint(equalToConstant: 72),

            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: CBTSpacing.lg),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: hPad),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -hPad),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.xs),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            card.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xxl),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: hPad),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -hPad),

            activityIndicator.centerXAnchor.constraint(equalTo: loginButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: loginButton.centerYAnchor),

            signUpStack.topAnchor.constraint(equalTo: card.bottomAnchor, constant: CBTSpacing.xl),
            signUpStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            signUpStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -CBTSpacing.xxl)
        ])
    }

    // MARK: – Actions

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        forgotButton.addTarget(self, action: #selector(didTapForgot), for: .touchUpInside)
        signUpButton.addTarget(self, action: #selector(didTapSignUp), for: .touchUpInside)
        showPasswordButton.addTarget(self, action: #selector(didTapShowPassword), for: .touchUpInside)

        emailField.textField.keyboardType             = .emailAddress
        emailField.textField.autocapitalizationType   = .none
        emailField.textField.autocorrectionType       = .no
        emailField.textField.returnKeyType            = .next
        emailField.textField.delegate                 = self

        passwordField.textField.returnKeyType         = .done
        passwordField.textField.delegate              = self
    }

    @objc private func didTapLogin() {
        [emailField, passwordField].forEach { $0.clearError() }
        viewModel.login(email: emailField.text, password: passwordField.text)
    }

    @objc private func didTapForgot() {
        // TODO: wire up Firebase password reset
        let alert = UIAlertController(
            title: "Reset Password",
            message: "Password reset will be available after Firebase integration.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didTapSignUp() {
        viewModel.onShowRegister?()
    }

    @objc private func didTapShowPassword() {
        showPasswordButton.isSelected.toggle()
        passwordField.textField.isSecureTextEntry = !showPasswordButton.isSelected
    }

    // MARK: – ViewModel binding

    private func bindViewModel() {
        viewModel.onLoadingChanged = { [weak self] loading in
            guard let self else { return }
            if loading {
                self.loginButton.setTitle(nil, for: .normal)
                self.activityIndicator.startAnimating()
                self.loginButton.isEnabled = false
            } else {
                self.activityIndicator.stopAnimating()
                self.loginButton.setTitle("Sign In", for: .normal)
                self.loginButton.isEnabled = true
            }
        }

        viewModel.onFieldError = { [weak self] field, message in
            guard let self else { return }
            switch field {
            case .email:
                self.emailField.showError(message)
                self.shake(self.emailField)
            case .password:
                self.passwordField.showError(message)
                self.shake(self.passwordField)
            default:
                break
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

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailField.textField {
            passwordField.textField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            didTapLogin()
        }
        return true
    }
}
