import UIKit

final class OnboardingCoordinator: Coordinator {

    private let navigationController: UINavigationController
    var onComplete: (() -> Void)?

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
        self.navigationController.setNavigationBarHidden(true, animated: false)
    }

    func start() {
        showWelcome()
    }

    // MARK: – Flow

    private func showWelcome() {
        let vc = OnboardingWelcomeViewController()
        vc.onNext = { [weak self] in self?.showDisclaimer() }
        navigationController.setViewControllers([vc], animated: false)
    }

    private func showDisclaimer() {
        let vc = OnboardingDisclaimerViewController()
        vc.onAgree = { [weak self] in self?.showName() }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showName() {
        let vc = OnboardingNameViewController()
        vc.onNext = { [weak self] in self?.showGoals() }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showGoals() {
        let vc = OnboardingGoalsViewController()
        vc.onNext = { [weak self] in self?.showComplete() }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showComplete() {
        let vc = OnboardingCompleteViewController()
        vc.onFinish = { [weak self] in self?.onComplete?() }
        navigationController.pushViewController(vc, animated: true)
    }

    // MARK: – Entry point helper

    func makeRootViewController() -> UIViewController {
        navigationController
    }
}
