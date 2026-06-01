import UIKit

/// Persistent red banner shown once a T3 crisis message is detected.
/// Not dismissable — remains for the entire session.
final class CrisisBannerView: UIView {

    private let accent = UIView()
    private let label  = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        build()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func build() {
        backgroundColor = CBTColor.danger.withAlphaComponent(0.10)

        accent.backgroundColor = CBTColor.danger
        accent.translatesAutoresizingMaskIntoConstraints = false
        addSubview(accent)

        label.text          = "🚨  Crisis support is available  •  Call 988 or local emergency services"
        label.font          = CBTFont.captionBold
        label.textColor     = CBTColor.danger
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)

        NSLayoutConstraint.activate([
            accent.leadingAnchor.constraint(equalTo: leadingAnchor),
            accent.topAnchor.constraint(equalTo: topAnchor),
            accent.bottomAnchor.constraint(equalTo: bottomAnchor),
            accent.widthAnchor.constraint(equalToConstant: 4),

            label.leadingAnchor.constraint(equalTo: accent.trailingAnchor, constant: CBTSpacing.sm),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -CBTSpacing.base),
            label.topAnchor.constraint(equalTo: topAnchor, constant: CBTSpacing.sm),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -CBTSpacing.sm),
        ])
    }
}
