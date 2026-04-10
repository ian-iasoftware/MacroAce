// MacroAceApp.swift
// Macro Ace — Preparation for the AP® Macroeconomics Exam
// AP® is a registered trademark of the College Board, which is not affiliated with, and does not endorse, this product.

import SwiftUI
import SwiftData

@main
struct MacroAceApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([
                MCQuestion.self,
                FRQPrompt.self,
                Flashcard.self,
                UserAnswer.self,
                TestSession.self,
                FRQResponse.self,
                StudyProgress.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
