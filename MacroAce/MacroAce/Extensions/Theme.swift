// Theme.swift
// Macro Ace — Design System

import SwiftUI

extension Color {
    static let accentGreen = Color(red: 0.18, green: 0.55, blue: 0.34)
    static let accentBlue = Color(red: 0.20, green: 0.40, blue: 0.70)
    static let accentTeal = Color(red: 0.15, green: 0.50, blue: 0.55)
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    static let cardBackground = Color(.tertiarySystemBackground)

    static func unitColor(for unit: MacroUnit) -> Color {
        switch unit {
        case .basicConcepts: .green
        case .indicators: .blue
        case .nationalIncome: .teal
        case .financialSector: .indigo
        case .longRun: .purple
        case .openEconomy: .orange
        }
    }
}

extension Font {
    static let heroTitle = Font.system(size: 28, weight: .bold, design: .rounded)
    static let sectionTitle = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let cardTitle = Font.system(size: 16, weight: .semibold)
    static let cardBody = Font.system(size: 14, weight: .regular)
}

// MARK: - Reusable Gradient

struct AppGradient: View {
    var body: some View {
        LinearGradient(
            colors: [Color.accentGreen.opacity(0.15), Color.accentBlue.opacity(0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
