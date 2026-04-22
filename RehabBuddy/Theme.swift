import SwiftUI

enum Theme {
    static let background = Color(red: 0.067, green: 0.067, blue: 0.067)
    static let surface = Color(red: 0.102, green: 0.102, blue: 0.102)
    static let surfaceBorder = Color.white.opacity(0.06)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.5)
    static let textTertiary = Color.white.opacity(0.3)

    static let accent = Color(.systemGreen)

    static let dotEmpty = Color.white.opacity(0.06)
    static let dotEmptyBorder = Color.white.opacity(0.12)
    static let dotCompleted = Color(.systemGreen)
    static let dotGlow = Color(.systemGreen).opacity(0.4)

    static let ringTrack = Color.white.opacity(0.08)
}
