import SwiftUI

// MARK: - App Color Palette

extension Color {
    static let primaryOrange   = Color(red: 1.0,  green: 0.42, blue: 0.17)  // #FF6B2B
    static let purpleAccent    = Color(red: 0.55, green: 0.36, blue: 0.96)  // #8B5CF6
    static let tealAccent      = Color(red: 0.0,  green: 0.75, blue: 0.80)  // #00BFD0  (approx)
    static let amberAccent     = Color(red: 0.96, green: 0.62, blue: 0.04)  // #F59E0B
    static let greenAccent     = Color(red: 0.13, green: 0.77, blue: 0.33)  // #22C55E
    static let errorRed        = Color(red: 0.94, green: 0.27, blue: 0.27)  // #EF4444

    // Glass surfaces
    static let bgDark          = Color(red: 0.07, green: 0.05, blue: 0.12)  // #120D1F
    static let glassSurface    = Color.white.opacity(0.06)
    static let glassBorder     = Color.white.opacity(0.12)
    static let glassCard       = Color.white.opacity(0.08)

    // Text
    static let textPrimary     = Color.white
    static let textSecondary   = Color.white.opacity(0.65)
    static let textHint        = Color.white.opacity(0.40)
}

// MARK: - Background Gradient

extension LinearGradient {
    static let appBackground = LinearGradient(
        colors: [
            Color(red: 0.07, green: 0.05, blue: 0.12),
            Color(red: 0.11, green: 0.06, blue: 0.20),
            Color(red: 0.07, green: 0.05, blue: 0.12)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let orangePurple = LinearGradient(
        colors: [Color.primaryOrange, Color.purpleAccent],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.09), Color.white.opacity(0.04)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Typography helpers

extension Font {
    static let displayLarge  = Font.system(size: 32, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 26, weight: .bold, design: .rounded)
    static let titleLarge    = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let titleMedium   = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let bodyLarge     = Font.system(size: 15, weight: .regular)
    static let bodyMedium    = Font.system(size: 13, weight: .regular)
    static let labelSmall    = Font.system(size: 11, weight: .medium)
}

// MARK: - Formatters

extension Double {
    var rupeeString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₹"
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "₹\(Int(self))"
    }
}

extension Date {
    var displayDate: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, d MMM"
        return f.string(from: self)
    }

    var displayDateTime: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy 'at' h:mm a"
        return f.string(from: self)
    }

    var displayTime: String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: self)
    }

    var dayOfWeek: String {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: self)
    }

    var dayOfMonth: String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: self)
    }
}

// MARK: - View Modifiers

struct GlassCardStyle: ViewModifier {
    var elevated: Bool = false

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.glassBorder, lineWidth: 1)
                    )
            )
            .shadow(color: elevated ? Color.black.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
    }
}

extension View {
    func glassCard(elevated: Bool = false) -> some View {
        modifier(GlassCardStyle(elevated: elevated))
    }

    func glassBackground() -> some View {
        background(LinearGradient.appBackground.ignoresSafeArea())
    }
}
