import UIKit

final class HomeCoordinator: Coordinator {

    let navigationController = UINavigationController()

    var onShowChat:  (() -> Void)?
    var onShowGames: (() -> Void)?

    func start() {
        let vc = HomeViewController()
        vc.coordinator = self
        navigationController.setViewControllers([vc], animated: false)
        navigationController.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )
    }

    func showChat()  { onShowChat?() }
    func showGames() { onShowGames?() }
}
