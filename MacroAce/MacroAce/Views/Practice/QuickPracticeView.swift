// QuickPracticeView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct QuickPracticeView: View {
    @Query private var allQuestions: [MCQuestion]
    @Query private var answers: [UserAnswer]
    @State private var selectedMode: PracticeMode? = nil

    enum PracticeMode: String, CaseIterable, Identifiable {
        case random = "Random Mix"
        case missed = "Missed Questions"
        case unit1 = "Unit 1: Basics"
        case unit2 = "Unit 2: Indicators"
        case unit3 = "Unit 3: AD/AS"
        case unit4 = "Unit 4: Finance"
        case unit5 = "Unit 5: Long Run"
        case unit6 = "Unit 6: Trade"

        var id: String { rawValue }
        var icon: String {
            switch self {
            case .random: "shuffle"
            case .missed: "xmark.circle"
            default: "book"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("AP® Macroeconomics practice")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(PracticeMode.allCases) { mode in
                        NavigationLink {
                            QuizView(
                                questions: questionsFor(mode).shuffled().prefix(20).map { $0 },
                                title: mode.rawValue
                            )
                        } label: {
                            HStack {
                                Image(systemName: mode.icon)
                                    .frame(width: 30)
                                Text(mode.rawValue)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("\(questionsFor(mode).count) Qs")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.tertiary)
                            }
                            .padding()
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    APDisclaimerFooter()
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Quick Practice")
        }
    }

    private func questionsFor(_ mode: PracticeMode) -> [MCQuestion] {
        switch mode {
        case .random: return allQuestions
        case .missed:
            let missedIDs = Set(answers.filter { !$0.isCorrect }.map(\.questionID))
            return allQuestions.filter { missedIDs.contains($0.id) }
        case .unit1: return allQuestions.filter { $0.unit == 1 }
        case .unit2: return allQuestions.filter { $0.unit == 2 }
        case .unit3: return allQuestions.filter { $0.unit == 3 }
        case .unit4: return allQuestions.filter { $0.unit == 4 }
        case .unit5: return allQuestions.filter { $0.unit == 5 }
        case .unit6: return allQuestions.filter { $0.unit == 6 }
        }
    }
}
