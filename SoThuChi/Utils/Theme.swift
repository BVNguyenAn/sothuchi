import SwiftUI

enum Theme {
    static let bg = Color(hex: "#07080C")
    static let surface = Color(hex: "#0F1118")
    static let border = Color(hex: "#1E212D")
    static let borderLight = Color(hex: "#2A2E3F")
    static let text = Color(hex: "#F1F5F9")
    static let textMuted = Color(hex: "#71788E")
    static let textDim = Color(hex: "#3A3F52")
    static let income = Color(hex: "#34D399")
    static let expense = Color(hex: "#F87171")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension Int {
    var formattedVND: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        let numStr = formatter.string(from: NSNumber(value: self)) ?? "\(self)"
        return "\(numStr) ₫"
    }
}
