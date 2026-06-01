import UIKit

enum CBTColor {

    // MARK: – Brand
    static let primary        = UIColor(hex: "#5B6AEA")   // vibrant indigo
    static let primaryDark    = UIColor(hex: "#3D4EC4")
    static let primaryLight   = UIColor(hex: "#A8B0F4")

    static let accent         = UIColor(hex: "#6BBF95")   // growth green
    static let accentLight    = UIColor(hex: "#B2DEC6")

    // MARK: – Semantic
    static let warning        = UIColor(hex: "#F5A623")   // amber — mild alert
    static let danger         = UIColor(hex: "#E05C5C")   // red — escalation
    static let success        = UIColor(hex: "#52C07E")

    // MARK: – Backgrounds
    static let background     = UIColor(hex: "#F4F7FB")   // off-white canvas
    static let surface        = UIColor.white
    static let surfaceElevated = UIColor(hex: "#EEF3FA")

    // MARK: – Text
    static let textPrimary    = UIColor(hex: "#1A2A3A")
    static let textSecondary  = UIColor(hex: "#5A7080")
    static let textTertiary   = UIColor(hex: "#98B0BE")
    static let textOnPrimary  = UIColor.white

    // MARK: – Border / Separator
    static let border         = UIColor(hex: "#D8E4EF")
    static let separator      = UIColor(hex: "#E8EFF6")
}

// MARK: – UIColor hex initialiser
extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        let value = UInt64(hex, radix: 16) ?? 0
        let r = CGFloat((value >> 16) & 0xFF) / 255
        let g = CGFloat((value >> 8)  & 0xFF) / 255
        let b = CGFloat( value        & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}
