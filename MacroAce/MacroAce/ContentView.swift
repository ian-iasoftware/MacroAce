// ContentView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .dashboard
    @State private var hasSeeded = false

    var body: some View {
        Group {
            if hasSeeded {
                TabView(selection: $selectedTab) {
                    Tab("Home", systemImage: "house.fill", value: .dashboard) {
                        DashboardView()
                    }
                    Tab("Study", systemImage: "book.fill", value: .study) {
                        StudyByUnitView()
                    }
                    Tab("Practice", systemImage: "bolt.fill", value: .practice) {
                        QuickPracticeView()
                    }
                    Tab("Tests", systemImage: "doc.text.fill", value: .test) {
                        FullTestView()
                    }
                    Tab("Review", systemImage: "chart.bar.fill", value: .review) {
                        ReviewAnalyticsView()
                    }
                }
                .tint(Color.accentGreen)
            } else {
                LoadingView()
            }
        }
        .task {
            seedIfNeeded()
            hasSeeded = true
        }
    }

    @MainActor
    private func seedIfNeeded() {
        let descriptor = FetchDescriptor<MCQuestion>()
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        DataSeeder.seed(into: modelContext)
    }
}

enum AppTab: String, Hashable {
    case dashboard, study, practice, test, review
}
