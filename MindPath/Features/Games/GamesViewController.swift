import UIKit

final class GamesViewController: BaseViewController {

    // MARK: – Coordinator

    weak var coordinator: GamesCoordinator?

    // MARK: – Data

    private struct GameItem {
        let emoji: String
        let name: String
        let skill: String
        let badgeColor: UIColor
        let gameID: String
    }

    private let games: [GameItem] = [
        GameItem(emoji: "🎯", name: "ADHD Training",       skill: "Attention regulation", badgeColor: CBTColor.warning, gameID: "adhd"),
        GameItem(emoji: "🌊", name: "Panic Attack Relief", skill: "5-4-3-2-1 grounding", badgeColor: CBTColor.primary, gameID: "panic_attack"),
        GameItem(emoji: "🫁", name: "Anxiety Grounding",   skill: "4-7-8 breathing",      badgeColor: CBTColor.accent,  gameID: "anxiety"),
    ]

    // MARK: – Subviews

    private let scrollView   = UIScrollView()
    private let contentStack = UIStackView()

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mini-Games"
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
        contentStack.spacing = CBTSpacing.base
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: CBTSpacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CBTSpacing.base),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -CBTSpacing.base),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -CBTSpacing.xxxl),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -CBTSpacing.base * 2)
        ])

        let header = UILabel.make(style: CBTFont.title2)
        header.text = "CBT Skill Games"
        contentStack.addArrangedSubview(header)

        let sub = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        sub.text = "Each game targets a specific coping technique. Tap to play."
        contentStack.addArrangedSubview(sub)

        games.enumerated().forEach { idx, game in
            contentStack.addArrangedSubview(makeGameCard(game, index: idx))
        }
    }

    private func makeGameCard(_ game: GameItem, index: Int) -> UIView {
        let card = CBTCard()

        let emojiLabel  = UILabel.make(style: CBTFont.display, alignment: .center)
        emojiLabel.text = game.emoji
        emojiLabel.widthAnchor.constraint(equalToConstant: 56).isActive = true

        let nameLabel   = UILabel.make(style: CBTFont.headline)
        nameLabel.text  = game.name
        let badge       = CBTBadge(text: game.skill, color: game.badgeColor)
        let playButton  = CBTButton(title: "Play", style: .ghost)
        playButton.tag  = index
        playButton.addTarget(self, action: #selector(didTapGame(_:)), for: .touchUpInside)

        let infoStack   = UIStackView(arrangedSubviews: [nameLabel, badge, UIView(), playButton])
        infoStack.axis    = .vertical
        infoStack.spacing = CBTSpacing.sm
        infoStack.translatesAutoresizingMaskIntoConstraints = false

        let row = UIStackView(arrangedSubviews: [emojiLabel, infoStack])
        row.axis      = .horizontal
        row.spacing   = CBTSpacing.base
        row.alignment = .center
        card.add(row)
        return card
    }

    // MARK: – Actions

    @objc private func didTapGame(_ sender: UIButton) {
        let game = games[sender.tag]
        coordinator?.launch(gameID: game.gameID, from: self)
    }
}
