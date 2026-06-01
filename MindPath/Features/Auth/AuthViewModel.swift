import Foundation

enum AuthField {
    case name, email, password, confirmPassword
}

final class AuthViewModel {

    // MARK: – Callbacks (set by coordinator / view controllers)

    var onLoginSuccess: (() -> Void)?
    var onRegisterSuccess: (() -> Void)?
    var onShowRegister: (() -> Void)?
    var onShowLogin: (() -> Void)?
    var onFieldError: ((AuthField, String) -> Void)?
    var onLoadingChanged: ((Bool) -> Void)?

    // MARK: – Actions

    func login(email: String, password: String) {
        if let msg = validateEmail(email) { onFieldError?(.email, msg); return }
        if let msg = validateNonEmpty(password, field: "Password") { onFieldError?(.password, msg); return }
        performLogin(email: email, password: password)
    }

    func register(name: String, email: String, password: String, confirmPassword: String) {
        if let msg = validateNonEmpty(name.trimmingCharacters(in: .whitespaces), field: "Name") {
            onFieldError?(.name, msg); return
        }
        if let msg = validateEmail(email)                          { onFieldError?(.email, msg); return }
        if let msg = validatePassword(password)                    { onFieldError?(.password, msg); return }
        if let msg = validatePasswordsMatch(password, confirmPassword) { onFieldError?(.confirmPassword, msg); return }
        performRegister(name: name, email: email, password: password)
    }

    // MARK: – Stubs (replace with Firebase calls in step 2)

    private func performLogin(email: String, password: String) {
        onLoadingChanged?(true)
        // TODO: replace with Auth.auth().signIn(withEmail:password:)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.onLoadingChanged?(false)
            UserProfile.isLoggedIn = true
            self?.onLoginSuccess?()
        }
    }

    private func performRegister(name: String, email: String, password: String) {
        onLoadingChanged?(true)
        // TODO: replace with Auth.auth().createUser(withEmail:password:)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.onLoadingChanged?(false)
            UserProfile.isLoggedIn = true
            UserProfile.name = name
            self?.onRegisterSuccess?()
        }
    }

    // MARK: – Validation helpers

    private func validateNonEmpty(_ value: String, field: String) -> String? {
        value.isEmpty ? "\(field) cannot be empty." : nil
    }

    private func validateEmail(_ email: String) -> String? {
        let pattern = #"^[A-Z0-9._%+\-]+@[A-Z0-9.\-]+\.[A-Z]{2,}$"#
        let valid = email.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
        return valid ? nil : "Enter a valid email address."
    }

    private func validatePassword(_ password: String) -> String? {
        password.count >= 8 ? nil : "Password must be at least 8 characters."
    }

    private func validatePasswordsMatch(_ a: String, _ b: String) -> String? {
        a == b ? nil : "Passwords do not match."
    }
}
