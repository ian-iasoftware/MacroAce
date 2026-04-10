// DataSeeder.swift
// Macro Ace — Seeds SwiftData store from bundled JSON

import Foundation
import SwiftData

struct DataSeeder {
    @MainActor
    static func seed(into context: ModelContext) {
        // Seed MCQs
        if let mcqs: [MCQuestionJSON] = loadJSON("MCQs") {
            for q in mcqs {
                let model = MCQuestion(
                    id: q.id, unit: q.unit, topic: q.topic, stem: q.stem,
                    choiceA: q.choiceA, choiceB: q.choiceB,
                    choiceC: q.choiceC, choiceD: q.choiceD,
                    correctAnswer: q.correctAnswer,
                    explanation: q.explanation, difficulty: q.difficulty
                )
                context.insert(model)
            }
        }
        // Seed FRQs
        if let frqs: [FRQPromptJSON] = loadJSON("FRQs") {
            for f in frqs {
                let model = FRQPrompt(
                    id: f.id, unit: f.unit, title: f.title,
                    prompt: f.prompt, totalPoints: f.totalPoints,
                    rubric: f.rubric, modelAnswer: f.modelAnswer
                )
                context.insert(model)
            }
        }
        // Seed Flashcards
        if let cards: [FlashcardJSON] = loadJSON("flashcards") {
            for c in cards {
                let model = Flashcard(
                    id: c.id, unit: c.unit,
                    term: c.term, definition: c.definition
                )
                context.insert(model)
            }
        }
        // Initialize study progress for each unit
        for unit in MacroUnit.allCases {
            let progress = StudyProgress(unitNumber: unit.rawValue)
            context.insert(progress)
        }
        // Let SwiftData autosave handle persistence to avoid temporary identifier remapping bug
    }

    private static func loadJSON<T: Decodable>(_ name: String) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("⚠️ Could not find \(name).json in bundle")
            return nil
        }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
