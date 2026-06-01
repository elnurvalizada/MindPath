import UIKit

final class MessageBubbleCell: UITableViewCell {

    static let reuseID = "MessageBubbleCell"

    var onPlayGame: ((String) -> Void)?

    // MARK: – Subviews

    private let bubbleView   = UIView()
    private let messageLabel = UILabel()
    private let gameView     = GameRecommendationView()

    // MARK: – Constraints

    private var bubbleLeading:  NSLayoutConstraint!
    private var bubbleTrailing: NSLayoutConstraint!
    // Bottom of bubble: pinned to gameView bottom OR messageLabel bottom
    private var bottomToGame:    NSLayoutConstraint!
    private var bottomToMessage: NSLayoutConstraint!

    // MARK: – Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle       = .none
        backgroundColor      = .clear
        contentView.backgroundColor = .clear
        build()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Build

    private func build() {
        let pad = CBTSpacing.md

        bubbleView.layer.cornerRadius = CBTRadius.lg
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubbleView)

        messageLabel.numberOfLines = 0
        messageLabel.font          = CBTFont.body
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.addSubview(messageLabel)

        gameView.isHidden = true
        gameView.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.addSubview(gameView)

        // Bubble horizontal (only one active at a time)
        bubbleLeading  = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: CBTSpacing.base)
        bubbleTrailing = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -CBTSpacing.base)

        // Bubble bottom: either to game view or directly to message label
        bottomToGame    = bubbleView.bottomAnchor.constraint(equalTo: gameView.bottomAnchor,    constant: pad)
        bottomToMessage = bubbleView.bottomAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: pad)

        NSLayoutConstraint.activate([
            // bubble vertical
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: CBTSpacing.xs),
            contentView.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: CBTSpacing.xs),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.82),

            // message label inside bubble
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: pad),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: pad),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -pad),

            // game view below message label
            gameView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: CBTSpacing.sm),
            gameView.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: pad),
            gameView.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -pad)
        ])

        gameView.onTap = { [weak self] id in self?.onPlayGame?(id) }
    }

    // MARK: – Configure

    func configure(with message: ChatMessage, onPlayGame: ((String) -> Void)?) {
        self.onPlayGame = onPlayGame
        messageLabel.text = message.text

        let showGame = message.gameRecommendation != nil && message.role == .assistant

        // Toggle bottom constraint
        bottomToGame.isActive    = showGame
        bottomToMessage.isActive = !showGame

        if showGame, let rec = message.gameRecommendation {
            gameView.configure(with: rec)
            gameView.isHidden = false
        } else {
            gameView.isHidden = true
        }

        switch message.role {
        case .user:
            messageLabel.textColor     = CBTColor.textOnPrimary
            bubbleView.backgroundColor = CBTColor.primary
            bubbleView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner]
            bubbleView.layer.shadowOpacity = 0
            bubbleLeading.isActive  = false
            bubbleTrailing.isActive = true

        case .assistant:
            messageLabel.textColor     = CBTColor.textPrimary
            bubbleView.backgroundColor = CBTColor.surface
            bubbleView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMaxXMaxYCorner]
            CBTShadow.apply(to: bubbleView, level: .card)
            bubbleLeading.isActive  = true
            bubbleTrailing.isActive = false

        case .typing:
            break
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        bubbleLeading.isActive  = false
        bubbleTrailing.isActive = false
        bottomToGame.isActive   = false
        bottomToMessage.isActive = false
        gameView.isHidden        = true
    }
}
