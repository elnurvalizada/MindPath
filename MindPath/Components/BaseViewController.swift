import UIKit

/// All screens inherit from this class to get consistent background, nav bar styling, and safe-area helpers.
class BaseViewController: UIViewController {

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        configureNavigationBar()
    }

    // MARK: – Navigation bar

    private func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor        = CBTColor.surface
        appearance.shadowColor            = CBTColor.separator
        appearance.titleTextAttributes    = [
            .font: CBTFont.headline,
            .foregroundColor: CBTColor.textPrimary
        ]
        appearance.largeTitleTextAttributes = [
            .font: CBTFont.largeTitle,
            .foregroundColor: CBTColor.textPrimary
        ]
        navigationItem.standardAppearance  = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = CBTColor.primary
    }

    // MARK: – Helpers

    /// Adds `view` to `container`, pins all edges.
    func pin(_ child: UIView, to container: UIView, insets: UIEdgeInsets = .zero) {
        container.addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: container.topAnchor, constant: insets.top),
            child.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: insets.left),
            child.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -insets.right),
            child.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -insets.bottom)
        ])
    }

    /// Convenience: show a simple alert.
    func showAlert(title: String, message: String, action: String = "OK") {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: action, style: .default))
        present(alert, animated: true)
    }
}
