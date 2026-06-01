import UIKit

/// Three animated dots that pulse while the AI is generating a response.
final class TypingIndicatorCell: UITableViewCell {

    static let reuseID = "TypingIndicatorCell"

    private let bubbleView = UIView()
    private let dot1 = UIView()
    private let dot2 = UIView()
    private let dot3 = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle       = .none
        backgroundColor      = .clear
        contentView.backgroundColor = .clear
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        bubbleView.backgroundColor    = CBTColor.surface
        bubbleView.layer.cornerRadius = CBTRadius.lg
        bubbleView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        CBTShadow.apply(to: bubbleView, level: .card)
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubbleView)

        let dotSize: CGFloat = 8
        [dot1, dot2, dot3].forEach { dot in
            dot.backgroundColor   = CBTColor.textTertiary
            dot.layer.cornerRadius = dotSize / 2
            dot.translatesAutoresizingMaskIntoConstraints = false
            bubbleView.addSubview(dot)
            NSLayoutConstraint.activate([
                dot.widthAnchor.constraint(equalToConstant: dotSize),
                dot.heightAnchor.constraint(equalToConstant: dotSize)
            ])
        }

        let stack = UIStackView(arrangedSubviews: [dot1, dot2, dot3])
        stack.axis    = .horizontal
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.addSubview(stack)

        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: CBTSpacing.xs),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -CBTSpacing.xs),
            bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: CBTSpacing.base),

            stack.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: CBTSpacing.md),
            stack.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -CBTSpacing.md),
            stack.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: CBTSpacing.md),
            stack.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -CBTSpacing.md)
        ])
    }

    func startAnimating() {
        animateDot(dot1, delay: 0)
        animateDot(dot2, delay: 0.18)
        animateDot(dot3, delay: 0.36)
    }

    func stopAnimating() {
        [dot1, dot2, dot3].forEach { $0.layer.removeAllAnimations(); $0.alpha = 1 }
    }

    private func animateDot(_ dot: UIView, delay: TimeInterval) {
        dot.alpha = 0.3
        UIView.animate(withDuration: 0.5,
                       delay: delay,
                       options: [.repeat, .autoreverse],
                       animations: { dot.alpha = 1 })
    }
}
