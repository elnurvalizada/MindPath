import UIKit

enum CBTSpacing {
    static let xxs: CGFloat  =  2
    static let xs: CGFloat   =  4
    static let sm: CGFloat   =  8
    static let md: CGFloat   = 12
    static let base: CGFloat = 16
    static let lg: CGFloat   = 20
    static let xl: CGFloat   = 24
    static let xxl: CGFloat  = 32
    static let xxxl: CGFloat = 48
}

enum CBTRadius {
    static let sm: CGFloat   =  8
    static let md: CGFloat   = 12
    static let lg: CGFloat   = 16
    static let xl: CGFloat   = 24
    static let full: CGFloat = 999
}

enum CBTShadow {
    static func apply(to view: UIView, level: Level = .card) {
        view.layer.shadowColor   = UIColor(hex: "#1A2A3A", alpha: 0.10).cgColor
        view.layer.shadowOffset  = CGSize(width: 0, height: level.yOffset)
        view.layer.shadowRadius  = level.blur
        view.layer.shadowOpacity = 1
        view.layer.masksToBounds = false
    }

    enum Level {
        case subtle, card, modal
        var yOffset: CGFloat { switch self { case .subtle: 1; case .card: 4; case .modal: 8 } }
        var blur:    CGFloat { switch self { case .subtle: 2; case .card: 8; case .modal: 20 } }
    }
}
