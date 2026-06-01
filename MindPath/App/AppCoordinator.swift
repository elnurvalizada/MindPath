import UIKit

protocol Coordinator: AnyObject {
    func start()
}

final class AppCoordinator: Coordinator {

    private let window: UIWindow
    private var childCoordinators: [Coordinator] = []

    init(window: UIWindow) {
        self.window = window
    }

    func start() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDeleteAccount),
            name: .userDidDeleteAccount,
            object: nil
        )
        if UserProfile.hasCompletedOnboarding {
            showMainApp()
        } else {
            showOnboarding()
        }
        window.makeKeyAndVisible()
    }

    @objc private func handleDeleteAccount() {
        showOnboarding()
    }

    private func showAuth() {
        let coordinator = AuthCoordinator()
        childCoordinators = [coordinator]
        coordinator.onComplete = { [weak self] in
            if UserProfile.hasCompletedOnboarding {
                self?.showMainApp()
            } else {
                self?.showOnboarding()
            }
        }
        coordinator.start()
        transition(to: coordinator.makeRootViewController())
    }

    private func showOnboarding() {
        let coordinator = OnboardingCoordinator()
        childCoordinators = [coordinator]
        coordinator.onComplete = { [weak self] in
            self?.showMainApp()
        }
        coordinator.start()
        transition(to: coordinator.makeRootViewController())
    }

    private func showMainApp() {
        let homeCoord     = HomeCoordinator()
        let chatCoord     = ChatCoordinator()
        let gamesCoord    = GamesCoordinator()
        let progressCoord = ProgressCoordinator()

        childCoordinators = [homeCoord, chatCoord, gamesCoord, progressCoord]
        childCoordinators.forEach { $0.start() }

        let tabBar = MainTabBarController()
        tabBar.viewControllers = [
            homeCoord.navigationController,
            chatCoord.navigationController,
            gamesCoord.navigationController,
            progressCoord.navigationController
        ]

        homeCoord.onShowChat  = { [weak tabBar] in tabBar?.selectedIndex = 1 }
        homeCoord.onShowGames = { [weak tabBar] in tabBar?.selectedIndex = 2 }

        transition(to: tabBar)
    }

    private func transition(to viewController: UIViewController) {
        if window.rootViewController != nil {
            UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
                self.window.rootViewController = viewController
            }
        } else {
            window.rootViewController = viewController
        }
    }
}
