import UIKit

/// White rounded card with an optional accent-color top bar.
final class CBTCard: UIView {

    // MARK: – Sub-views

    private let accentBar  = UIView()
    let contentStack       = UIStackView()

    // MARK: – Init

    init(accentColor: UIColor? = nil, padding: CGFloat = CBTSpacing.base) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor   = CBTColor.surface
        layer.cornerRadius = CBTRadius.lg
        CBTShadow.apply(to: self, level: .card)

        if let color = accentColor {
            addAccentBar(color: color)
        }

        contentStack.axis    = .vertical
        contentStack.spacing = CBTSpacing.md
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)

        let top: CGFloat = accentColor != nil ? CBTSpacing.xl + CBTSpacing.sm : padding
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: top),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: padding),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -padding),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -padding)
        ])
    }

    required init?(coder: NSCoder) { fatalError("use init(accentColor:padding:)") }

    // MARK: – Accent bar

    private func addAccentBar(color: UIColor) {
        accentBar.backgroundColor = color
        accentBar.translatesAutoresizingMaskIntoConstraints = false
        accentBar.layer.cornerRadius = CBTRadius.lg
        accentBar.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        addSubview(accentBar)
        NSLayoutConstraint.activate([
            accentBar.topAnchor.constraint(equalTo: topAnchor),
            accentBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            accentBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            accentBar.heightAnchor.constraint(equalToConstant: CBTSpacing.xl)
        ])
    }

    // MARK: – Convenience

    func add(_ views: UIView...) {
        views.forEach { contentStack.addArrangedSubview($0) }
    }
}
