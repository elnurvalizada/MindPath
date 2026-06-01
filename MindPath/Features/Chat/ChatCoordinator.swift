import UIKit

final class ChatCoordinator: Coordinator {

    let navigationController = UINavigationController()

    func start() {
        let vc = ChatViewController(viewModel: ChatViewModel())
        vc.coordinator = self
        navigationController.setViewControllers([vc], animated: false)
        navigationController.tabBarItem = UITabBarItem(
            title: "Chat",
            image: UIImage(systemName: "message"),
            selectedImage: UIImage(systemName: "message.fill")
        )
    }
}
