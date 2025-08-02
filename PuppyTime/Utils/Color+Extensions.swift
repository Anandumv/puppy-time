import SwiftUI

/// Color extensions for the PuppyTime app theme
extension Color {
    // MARK: - Primary Colors
    static let primaryBlue = Color(red: 0.4, green: 0.6, blue: 1.0)
    static let primaryGreen = Color(red: 0.3, green: 0.8, blue: 0.4)
    static let primaryOrange = Color(red: 1.0, green: 0.6, blue: 0.2)
    static let primaryPink = Color(red: 1.0, green: 0.4, blue: 0.6)
    static let primaryPurple = Color(red: 0.6, green: 0.4, blue: 1.0)
    
    // MARK: - Background Colors
    static let backgroundLight = Color(red: 0.98, green: 0.98, blue: 1.0)
    static let backgroundCard = Color.white
    static let backgroundSecondary = Color(red: 0.95, green: 0.95, blue: 0.98)
    
    // MARK: - Text Colors
    static let textPrimary = Color(red: 0.2, green: 0.2, blue: 0.2)
    static let textSecondary = Color(red: 0.5, green: 0.5, blue: 0.5)
    static let textAccent = Color.primaryBlue
    
    // MARK: - Semantic Colors
    static let success = Color(red: 0.2, green: 0.8, blue: 0.3)
    static let warning = Color(red: 1.0, green: 0.7, blue: 0.2)
    static let error = Color(red: 1.0, green: 0.3, blue: 0.3)
    static let info = Color(red: 0.3, green: 0.7, blue: 1.0)
    
    // MARK: - Puppy Emotion Colors
    static func emotionColor(for emotion: PuppyEmotion) -> Color {
        switch emotion {
        case .happy:
            return Color(red: 0.3, green: 0.8, blue: 0.3)
        case .sad:
            return Color(red: 0.3, green: 0.5, blue: 1.0)
        case .sleepy:
            return Color(red: 0.6, green: 0.4, blue: 0.8)
        case .sick:
            return Color(red: 1.0, green: 0.3, blue: 0.3)
        case .playful:
            return Color(red: 1.0, green: 0.6, blue: 0.2)
        }
    }
    
    // MARK: - Rarity Colors
    static func rarityColor(for rarity: ItemRarity) -> Color {
        switch rarity {
        case .common:
            return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .uncommon:
            return Color(red: 0.3, green: 0.8, blue: 0.3)
        case .rare:
            return Color(red: 0.3, green: 0.5, blue: 1.0)
        case .epic:
            return Color(red: 0.6, green: 0.3, blue: 0.8)
        case .legendary:
            return Color(red: 1.0, green: 0.6, blue: 0.2)
        }
    }
    
    // MARK: - Category Colors
    static func categoryColor(for category: RewardCategory) -> Color {
        switch category {
        case .accessories:
            return Color(red: 1.0, green: 0.4, blue: 0.6)
        case .toys:
            return Color(red: 1.0, green: 0.6, blue: 0.2)
        case .treats:
            return Color(red: 0.8, green: 0.3, blue: 0.3)
        case .backgrounds:
            return Color(red: 0.3, green: 0.7, blue: 1.0)
        case .customization:
            return Color(red: 0.6, green: 0.4, blue: 1.0)
        case .upgrades:
            return Color(red: 1.0, green: 0.7, blue: 0.2)
        }
    }
    
    // MARK: - Gradient Colors
    static let happyGradient = LinearGradient(
        colors: [Color(red: 0.3, green: 0.8, blue: 0.3), Color(red: 0.5, green: 0.9, blue: 0.5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sadGradient = LinearGradient(
        colors: [Color(red: 0.3, green: 0.5, blue: 1.0), Color(red: 0.5, green: 0.7, blue: 1.0)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sleepyGradient = LinearGradient(
        colors: [Color(red: 0.6, green: 0.4, blue: 0.8), Color(red: 0.7, green: 0.6, blue: 0.9)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sickGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.3, blue: 0.3), Color(red: 1.0, green: 0.5, blue: 0.5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let playfulGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.6, blue: 0.2), Color(red: 1.0, green: 0.8, blue: 0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [Color.backgroundLight, Color.backgroundSecondary],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [Color.white, Color(red: 0.99, green: 0.99, blue: 1.0)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Helper Methods
    
    /// Get gradient for puppy emotion
    static func emotionGradient(for emotion: PuppyEmotion) -> LinearGradient {
        switch emotion {
        case .happy:
            return happyGradient
        case .sad:
            return sadGradient
        case .sleepy:
            return sleepyGradient
        case .sick:
            return sickGradient
        case .playful:
            return playfulGradient
        }
    }
    
    /// Get color with opacity
    func withOpacity(_ opacity: Double) -> Color {
        return self.opacity(opacity)
    }
    
    /// Create color from hex string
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
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// Create warm pastel colors for time-based background shifting
    static func warmPastel(hue: Double, saturation: Double, brightness: Double) -> Color {
        // Ensure hue stays in warm range (0.0-0.3 for warm colors)
        let warmHue = hue.truncatingRemainder(dividingBy: 0.3)
        return Color(hue: warmHue, saturation: saturation, brightness: brightness)
    }
    
    /// Create time-based shifting background
    static func timeBasedBackground(time: Double) -> LinearGradient {
        let baseHue = (time * 0.001).truncatingRemainder(dividingBy: 0.3) // Slow shift in warm range
        return LinearGradient(
            gradient: Gradient(colors: [
                Color.warmPastel(hue: baseHue, saturation: 0.3, brightness: 0.95),
                Color.warmPastel(hue: baseHue + 0.1, saturation: 0.2, brightness: 0.85)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Shadow Styles

extension View {
    func cardShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.1),
            radius: 8,
            x: 0,
            y: 2
        )
    }
    
    func elevatedShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.15),
            radius: 12,
            x: 0,
            y: 4
        )
    }
    
    func softShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.05),
            radius: 4,
            x: 0,
            y: 1
        )
    }
}