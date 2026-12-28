import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (value >> 8) * 17, (value >> 4 & 0xF) * 17, (value & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, value >> 16, value >> 8 & 0xFF, value & 0xFF)
        case 8:
            (a, r, g, b) = (value >> 24, value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF)
        default:
            (a, r, g, b) = (255, 255, 255, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let solidcoreBlue = Color(hex: "3B82F6")
    static let solidcoreDeepBlue = Color(hex: "1D4ED8")
    static let lifeTimeGold = Color(hex: "E2B96F")
    static let barrysRed = Color(hex: "EF233C")
    static let handleBarTeal = Color(hex: "14B8A6")
    static let yogaSixSage = Color(hex: "52B788")
    static let strengthViolet = Color(hex: "8B5CF6")
    static let appBackground = Color(uiColor: .systemGroupedBackground)
}

extension ShapeStyle where Self == Color {
    static var solidcoreBlue: Color { Color.solidcoreBlue }
    static var solidcoreDeepBlue: Color { Color.solidcoreDeepBlue }
    static var lifeTimeGold: Color { Color.lifeTimeGold }
    static var barrysRed: Color { Color.barrysRed }
    static var handleBarTeal: Color { Color.handleBarTeal }
    static var yogaSixSage: Color { Color.yogaSixSage }
    static var strengthViolet: Color { Color.strengthViolet }
}
