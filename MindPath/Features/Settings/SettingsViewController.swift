import UIKit

final class SettingsViewController: UIViewController {

    // MARK: – Subviews

    private let scrollView   = UIScrollView()
    private let contentStack = UIStackView()

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = CBTColor.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(didTapClose)
        )
        buildLayout()
    }

    // MARK: – Layout

    private func buildLayout() {
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        contentStack.axis    = .vertical
        contentStack.spacing = CBTSpacing.xl
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: CBTSpacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CBTSpacing.base),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -CBTSpacing.base),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -CBTSpacing.xxxl),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -CBTSpacing.base * 2)
        ])

        contentStack.addArrangedSubview(buildProfileCard())
        contentStack.addArrangedSubview(buildDataCard())
        contentStack.addArrangedSubview(buildDangerCard())
    }

    // MARK: – Profile card

    private func buildProfileCard() -> UIView {
        let card = CBTCard()

        let sectionTitle = UILabel.make(style: CBTFont.caption, color: CBTColor.textTertiary)
        sectionTitle.text = "PROFILE"

        let nameRow = makeRow(icon: "👤", label: "Name", value: UserProfile.name.isEmpty ? "—" : UserProfile.name)

        let goals = UserProfile.goals
        let goalsText = goals.isEmpty ? "None selected" : goals.prefix(3).joined(separator: ", ")
            + (goals.count > 3 ? " +\(goals.count - 3)" : "")
        let goalsRow = makeRow(icon: "🎯", label: "Goals", value: goalsText)

        card.add(sectionTitle, nameRow, makeDivider(), goalsRow)
        return card
    }

    // MARK: – Data retention card

    private func buildDataCard() -> UIView {
        let card = CBTCard()

        let sectionTitle = UILabel.make(style: CBTFont.caption, color: CBTColor.textTertiary)
        sectionTitle.text = "DATA & PRIVACY"

        let retentionRow = makeRow(icon: "🗑️", label: "Chat history", value: "Auto-deleted after 7 days")
        let audioRow     = makeRow(icon: "🎙️", label: "Audio",        value: "Never stored")
        let profileRow   = makeRow(icon: "📱", label: "Profile data", value: "Stored locally on device")

        card.add(sectionTitle, retentionRow, makeDivider(), audioRow, makeDivider(), profileRow)
        return card
    }

    // MARK: – Danger zone card

    private func buildDangerCard() -> UIView {
        let card = CBTCard(accentColor: CBTColor.danger)

        let sectionTitle = UILabel.make(style: CBTFont.caption, color: CBTColor.textTertiary)
        sectionTitle.text = "DANGER ZONE"

        let deleteButton = CBTButton(title: "Delete Account & Data", style: .danger)
        deleteButton.addTarget(self, action: #selector(didTapDelete), for: .touchUpInside)

        let warning = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary)
        warning.text = "This removes your name, goals, and all local data. It cannot be undone."
        warning.numberOfLines = 0

        card.add(sectionTitle, deleteButton, warning)
        return card
    }

    // MARK: – Helpers

    private func makeRow(icon: String, label: String, value: String) -> UIView {
        let row = UIStackView()
        row.axis      = .horizontal
        row.spacing   = CBTSpacing.md
        row.alignment = .center

        let iconLbl = UILabel()
        iconLbl.text = icon
        iconLbl.font = UIFont.systemFont(ofSize: 18)
        iconLbl.widthAnchor.constraint(equalToConstant: 28).isActive = true

        let labelLbl = UILabel.make(style: CBTFont.bodyMedium)
        labelLbl.text = label

        let valueLbl = UILabel.make(style: CBTFont.body, color: CBTColor.textSecondary)
        valueLbl.text = value
        valueLbl.textAlignment = .right
        valueLbl.setContentHuggingPriority(.defaultLow, for: .horizontal)
        valueLbl.numberOfLines = 2

        row.addArrangedSubview(iconLbl)
        row.addArrangedSubview(labelLbl)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(valueLbl)
        return row
    }

    private func makeDivider() -> UIView {
        let div = UIView()
        div.backgroundColor = CBTColor.border
        div.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return div
    }

    // MARK: – Actions

    @objc private func didTapClose() {
        dismiss(animated: true)
    }

    @objc private func didTapDelete() {
        let alert = UIAlertController(
            title: "Delete Account?",
            message: "Your name, goals, and all local app data will be permanently removed. You'll be taken back to the welcome screen.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.performDelete()
        })

        present(alert, animated: true)
    }

    private func performDelete() {
        UserProfile.reset()
        SessionRecord.reset()
        dismiss(animated: true) {
            NotificationCenter.default.post(name: .userDidDeleteAccount, object: nil)
        }
    }
}

// MARK: – Notification name

extension Notification.Name {
    static let userDidDeleteAccount = Notification.Name("CBTMaster.userDidDeleteAccount")
}
