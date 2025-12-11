import SwiftUI

extension Color {
    /// Main dark gray/black color for buttons, borders, and accents (prototype: #252024)
    static let appMaroon = Color(hex: "252024")
    
    /// Dark gray with opacity variations
    static func appMaroon(opacity: Double) -> Color {
        Color.appMaroon.opacity(opacity)
    }
    
    /// Beige/off-white background color (prototype: #f5efea)
    static let appBeige = Color(hex: "f5efea")
    
    /// Dusty blue/lavender accent color (prototype: #aab0c5)
    static let appDustyBlue = Color(hex: "aab0c5")
    
    /// Secondary gray text color (prototype: #757575)
    static let appSecondaryGray = Color(hex: "757575")
    
    /// Placeholder text color (prototype: #959595)
    static let appPlaceholderGray = Color(hex: "959595")
    
    /// Light gray for image placeholders (prototype: #e8e8e8)
    static let appLightGray = Color(hex: "e8e8e8")
}

extension Color {
    /// Initialize Color from hex string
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

