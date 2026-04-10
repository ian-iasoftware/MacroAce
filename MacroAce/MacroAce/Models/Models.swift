// Models.swift
// Macro Ace — SwiftData Models

import Foundation
import SwiftData

// MARK: - Unit Definition

enum MacroUnit: Int, Codable, CaseIterable, Identifiable {
    case basicConcepts = 1
    case indicators = 2
    case nationalIncome = 3
    case financialSector = 4
    case longRun = 5
    case openEconomy = 6

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .basicConcepts: "Basic Economic Concepts"
        case .indicators: "Economic Indicators and the Business Cycle"
        case .nationalIncome: "National Income and Price Determination"
        case .financialSector: "Financial Sector"
        case .longRun: "Long-Run Consequences of Stabilization Policies"
        case .openEconomy: "Open Economy—International Trade and Finance"
        }
    }

    var shortTitle: String {
        switch self {
        case .basicConcepts: "Basics"
        case .indicators: "Indicators"
        case .nationalIncome: "AD/AS"
        case .financialSector: "Finance"
        case .longRun: "Long Run"
        case .openEconomy: "Trade"
        }
    }

    var icon: String {
        switch self {
        case .basicConcepts: "lightbulb.fill"
        case .indicators: "chart.line.uptrend.xyaxis"
        case .nationalIncome: "arrow.up.arrow.down"
        case .financialSector: "banknote.fill"
        case .longRun: "clock.arrow.2.circlepath"
        case .openEconomy: "globe.americas.fill"
        }
    }

    var color: String {
        switch self {
        case .basicConcepts: "unitGreen"
        case .indicators: "unitBlue"
        case .nationalIncome: "unitTeal"
        case .financialSector: "unitIndigo"
        case .longRun: "unitPurple"
        case .openEconomy: "unitOrange"
        }
    }
}

// MARK: - Multiple Choice Question

@Model
final class MCQuestion {
    @Attribute(.unique) var id: String
    var unit: Int
    var topic: String
    var stem: String
    var choiceA: String
    var choiceB: String
    var choiceC: String
    var choiceD: String
    var correctAnswer: String // "A", "B", "C", or "D"
    var explanation: String
    var difficulty: Int // 1-3

    init(id: String, unit: Int, topic: String, stem: String,
         choiceA: String, choiceB: String, choiceC: String, choiceD: String,
         correctAnswer: String, explanation: String, difficulty: Int = 2) {
        self.id = id
        self.unit = unit
        self.topic = topic
        self.stem = stem
        self.choiceA = choiceA
        self.choiceB = choiceB
        self.choiceC = choiceC
        self.choiceD = choiceD
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.difficulty = difficulty
    }

    var choices: [(String, String)] {
        [("A", choiceA), ("B", choiceB), ("C", choiceC), ("D", choiceD)]
    }

    var macroUnit: MacroUnit? {
        MacroUnit(rawValue: unit)
    }
}

// MARK: - Free Response Question

@Model
final class FRQPrompt {
    @Attribute(.unique) var id: String
    var unit: Int
    var title: String
    var prompt: String
    var totalPoints: Int
    var rubric: String
    var modelAnswer: String

    init(id: String, unit: Int, title: String, prompt: String,
         totalPoints: Int, rubric: String, modelAnswer: String) {
        self.id = id
        self.unit = unit
        self.title = title
        self.prompt = prompt
        self.totalPoints = totalPoints
        self.rubric = rubric
        self.modelAnswer = modelAnswer
    }
}

// MARK: - Flashcard

@Model
final class Flashcard {
    @Attribute(.unique) var id: String
    var unit: Int
    var term: String
    var definition: String
    var mastered: Bool

    init(id: String, unit: Int, term: String, definition: String, mastered: Bool = false) {
        self.id = id
        self.unit = unit
        self.term = term
        self.definition = definition
        self.mastered = mastered
    }
}

// MARK: - User Answer (MCQ)

@Model
final class UserAnswer {
    @Attribute(.unique) var id: String
    var questionID: String
    var selectedAnswer: String
    var isCorrect: Bool
    var timestamp: Date
    var testSessionID: String?

    init(questionID: String, selectedAnswer: String, isCorrect: Bool,
         timestamp: Date = .now, testSessionID: String? = nil) {
        self.id = UUID().uuidString
        self.questionID = questionID
        self.selectedAnswer = selectedAnswer
        self.isCorrect = isCorrect
        self.timestamp = timestamp
        self.testSessionID = testSessionID
    }
}

// MARK: - Test Session

@Model
final class TestSession {
    @Attribute(.unique) var id: String
    var startDate: Date
    var endDate: Date?
    var questionIDs: [String]
    var totalQuestions: Int
    var correctCount: Int
    var isCompleted: Bool
    var timeElapsed: TimeInterval

    init(questionIDs: [String]) {
        self.id = UUID().uuidString
        self.startDate = .now
        self.questionIDs = questionIDs
        self.totalQuestions = questionIDs.count
        self.correctCount = 0
        self.isCompleted = false
        self.timeElapsed = 0
    }

    var scorePercent: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(correctCount) / Double(totalQuestions) * 100
    }

    var apScore: Int {
        let pct = scorePercent
        if pct >= 80 { return 5 }
        if pct >= 65 { return 4 }
        if pct >= 50 { return 3 }
        if pct >= 35 { return 2 }
        return 1
    }
}

// MARK: - FRQ Response

@Model
final class FRQResponse {
    @Attribute(.unique) var id: String
    var promptID: String
    var responseText: String
    var score: Int
    var totalPoints: Int
    var feedback: String
    var timestamp: Date

    init(promptID: String, responseText: String, score: Int, totalPoints: Int, feedback: String) {
        self.id = UUID().uuidString
        self.promptID = promptID
        self.responseText = responseText
        self.score = score
        self.totalPoints = totalPoints
        self.feedback = feedback
        self.timestamp = .now
    }
}

// MARK: - Study Progress (per unit)

@Model
final class StudyProgress {
    @Attribute(.unique) var unitNumber: Int
    var questionsAttempted: Int
    var questionsCorrect: Int
    var lastStudied: Date?

    init(unitNumber: Int) {
        self.unitNumber = unitNumber
        self.questionsAttempted = 0
        self.questionsCorrect = 0
    }

    var masteryPercent: Double {
        guard questionsAttempted > 0 else { return 0 }
        return Double(questionsCorrect) / Double(questionsAttempted) * 100
    }
}

// MARK: - JSON Decodables for Seeding

struct MCQuestionJSON: Codable {
    let id: String
    let unit: Int
    let topic: String
    let stem: String
    let choiceA: String
    let choiceB: String
    let choiceC: String
    let choiceD: String
    let correctAnswer: String
    let explanation: String
    let difficulty: Int
}

struct FRQPromptJSON: Codable {
    let id: String
    let unit: Int
    let title: String
    let prompt: String
    let totalPoints: Int
    let rubric: String
    let modelAnswer: String
}

struct FlashcardJSON: Codable {
    let id: String
    let unit: Int
    let term: String
    let definition: String
}
