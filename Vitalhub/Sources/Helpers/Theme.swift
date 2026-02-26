import SwiftUI

struct Theme {
    // Use AppColors to ensure app runs without crashing if assets are missing
    static let primary = AppColors.primary
    static let background = AppColors.background
    static let accent = AppColors.accent

    static let glassGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color.white.opacity(0.2),
            Color.white.opacity(0.05)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let darkGlassGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color.black.opacity(0.6),
            Color.black.opacity(0.3)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cornerRadius: CGFloat = 20
    static let padding: CGFloat = 16
}
