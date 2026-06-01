import UIKit

final class AuthCoordinator: Coordinator {

    let navigationController = UINavigationController()
    var onComplete: (() -> Void)?

    private let viewModel = AuthViewModel()

    func start() {
        viewModel.onLoginSuccess    = { [weak self] in self?.finish() }
        viewModel.onRegisterSuccess = { [weak self] in self?.finish() }
        viewModel.onShowRegister    = { [weak self] in self?.showRegister() }
        viewModel.onShowLogin       = { [weak self] in
            self?.navigationController.popViewController(animated: true)
        }

        let loginVC = LoginViewController(viewModel: viewModel)
        navigationController.setViewControllers([loginVC], animated: false)
        navigationController.navigationBar.isHidden = true
    }

    func makeRootViewController() -> UIViewController {
        navigationController
    }

    // MARK: – Private navigation

    private func showRegister() {
        let registerVC = RegisterViewController(viewModel: viewModel)
        navigationController.navigationBar.isHidden = false
        navigationController.pushViewController(registerVC, animated: true)
    }

    private func finish() {
        onComplete?()
    }
}
