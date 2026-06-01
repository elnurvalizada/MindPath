import UIKit

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        applyAppearance()
    }

    private func applyAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = CBTColor.surface
        appearance.shadowColor     = CBTColor.separator

        let normal   = appearance.stackedLayoutAppearance.normal
        let selected = appearance.stackedLayoutAppearance.selected

        normal.iconColor       = CBTColor.textTertiary
        normal.titleTextAttributes   = [.foregroundColor: CBTColor.textTertiary,
                                        .font: CBTFont.micro]
        selected.iconColor     = CBTColor.primary
        selected.titleTextAttributes = [.foregroundColor: CBTColor.primary,
                                        .font: CBTFont.micro]

        tabBar.standardAppearance  = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor           = CBTColor.primary
    }
}
