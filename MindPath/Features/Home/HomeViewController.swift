import UIKit

final class HomeViewController: BaseViewController {

    // MARK: – Coordinator

    weak var coordinator: HomeCoordinator?

    // MARK: – Subviews

    private let scrollView   = UIScrollView()
    private let contentStack = UIStackView()

    private let greetingLabel  = UILabel.make(style: CBTFont.largeTitle, color: CBTColor.textPrimary)
    private let subtitleLabel  = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)

    private let progressCard   = CBTCard(accentColor: CBTColor.primary)
    private let progressRing   = CBTProgressRing(diameter: 120)

    private let moodRow        = UIStackView()
    private let statsRow       = UIStackView()

    private let chatButton     = CBTButton(title: "Start Chat Session", style: .primary)
    private let gameButton     = CBTButton(title: "Play Mini-Game",     style: .secondary)

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MindPath"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "gearshape"),
            style: .plain,
            target: self,
            action: #selector(didTapSettings)
        )
        buildLayout()
        populateContent()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        progressRing.progress = 0.68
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

        addGreeting()
        addProgressCard()
        addStatsRow()
        addMoodRow()
        addActionButtons()
    }

    private func addGreeting() {
        let stack = UIStackView(arrangedSubviews: [greetingLabel, subtitleLabel])
        stack.axis    = .vertical
        stack.spacing = CBTSpacing.xs
        contentStack.addArrangedSubview(stack)
    }

    private func addProgressCard() {
        progressRing.setCaption("Today")

        let ringWrapper = UIView()
        ringWrapper.translatesAutoresizingMaskIntoConstraints = false
        ringWrapper.addSubview(progressRing)
        NSLayoutConstraint.activate([
            progressRing.centerXAnchor.constraint(equalTo: ringWrapper.centerXAnchor),
            progressRing.topAnchor.constraint(equalTo: ringWrapper.topAnchor),
            progressRing.bottomAnchor.constraint(equalTo: ringWrapper.bottomAnchor)
        ])

        let titleLabel  = UILabel.make(style: CBTFont.headline, alignment: .center)
        titleLabel.text = "Daily Goal"
        let detailLabel = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary, alignment: .center)
        detailLabel.text = "2 of 3 activities completed"

        progressCard.add(ringWrapper, titleLabel, detailLabel)
        contentStack.addArrangedSubview(progressCard)
    }

    private func addStatsRow() {
        statsRow.axis         = .horizontal
        statsRow.spacing      = CBTSpacing.sm
        statsRow.distribution = .fillEqually
        statsRow.translatesAutoresizingMaskIntoConstraints = false

        let items: [(String, String, UIColor)] = [
            ("🔥", "7-day\nStreak",  CBTColor.warning),
            ("💬", "8\nSessions",   CBTColor.primary),
            ("🎮", "5\nGames",      CBTColor.accent),
        ]

        for (emoji, label, color) in items {
            let card = CBTCard()

            let emojiLbl = UILabel.make(style: CBTFont.title2, alignment: .center)
            emojiLbl.text = emoji

            let valueLbl = UILabel.make(style: CBTFont.captionBold, color: color, alignment: .center)
            valueLbl.text = label
            valueLbl.numberOfLines = 2

            card.add(emojiLbl, valueLbl)
            statsRow.addArrangedSubview(card)
        }

        contentStack.addArrangedSubview(statsRow)
    }

    private func addMoodRow() {
        moodRow.axis    = .horizontal
        moodRow.spacing = CBTSpacing.sm
        moodRow.translatesAutoresizingMaskIntoConstraints = false

        let moods: [(String, UIColor)] = [
            ("Calm",        CBTColor.accent),
            ("Focused",     CBTColor.primary),
            ("Anxious",     CBTColor.warning),
            ("Overwhelmed", CBTColor.danger)
        ]
        moods.map { CBTBadge(text: $0.0, color: $0.1) }.forEach { moodRow.addArrangedSubview($0) }
        moodRow.addArrangedSubview(UIView())
        contentStack.addArrangedSubview(moodRow)
    }

    private func addActionButtons() {
        chatButton.addTarget(self, action: #selector(didTapChat), for: .touchUpInside)
        gameButton.addTarget(self, action: #selector(didTapGame), for: .touchUpInside)
        contentStack.addArrangedSubview(chatButton)
        contentStack.addArrangedSubview(gameButton)
    }

    // MARK: – Content

    private func populateContent() {
        let hour = Calendar.current.component(.hour, from: Date())
        let timeGreeting: String
        switch hour {
        case 5..<12:  timeGreeting = "Good morning"
        case 12..<17: timeGreeting = "Good afternoon"
        default:      timeGreeting = "Good evening"
        }
        let name = UserProfile.name
        greetingLabel.text = name.isEmpty ? "\(timeGreeting) 👋" : "\(timeGreeting), \(name) 👋"
        subtitleLabel.text = "How are you feeling today?"
    }

    // MARK: – Actions

    @objc private func didTapSettings() {
        let settings = SettingsViewController()
        let nav = UINavigationController(rootViewController: settings)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    @objc private func didTapChat() {
        coordinator?.showChat()
    }

    @objc private func didTapGame() {
        coordinator?.showGames()
    }
}
