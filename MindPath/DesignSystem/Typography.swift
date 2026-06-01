import UIKit

enum CBTFont {

    // MARK: – Display
    static let display    = UIFont.systemFont(ofSize: 34, weight: .bold)
    static let largeTitle = UIFont.systemFont(ofSize: 28, weight: .bold)
    static let title      = UIFont.systemFont(ofSize: 22, weight: .semibold)
    static let title2     = UIFont.systemFont(ofSize: 20, weight: .semibold)

    // MARK: – Body
    static let headline   = UIFont.systemFont(ofSize: 17, weight: .semibold)
    static let body       = UIFont.systemFont(ofSize: 17, weight: .regular)
    static let bodyMedium = UIFont.systemFont(ofSize: 15, weight: .medium)
    static let subhead    = UIFont.systemFont(ofSize: 15, weight: .regular)

    // MARK: – Small
    static let caption    = UIFont.systemFont(ofSize: 13, weight: .regular)
    static let captionBold = UIFont.systemFont(ofSize: 13, weight: .semibold)
    static let micro      = UIFont.systemFont(ofSize: 11, weight: .medium)
}

// MARK: – Convenience label factory
extension UILabel {
    static func make(style: UIFont,
                     color: UIColor = CBTColor.textPrimary,
                     alignment: NSTextAlignment = .left,
                     lines: Int = 0) -> UILabel {
        let label = UILabel()
        label.font = style
        label.textColor = color
        label.textAlignment = alignment
        label.numberOfLines = lines
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
}
