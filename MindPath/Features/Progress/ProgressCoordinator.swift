import UIKit

final class ProgressCoordinator: Coordinator {

    let navigationController = UINavigationController()

    func start() {
        let vc = ProgressViewController()
        vc.coordinator = self
        navigationController.setViewControllers([vc], animated: false)
        navigationController.tabBarItem = UITabBarItem(
            title: "Progress",
            image: UIImage(systemName: "chart.bar"),
            selectedImage: UIImage(systemName: "chart.bar.fill")
        )
    }
}
