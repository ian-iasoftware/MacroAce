// StudyByUnitView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct StudyByUnitView: View {
    @Environment(\.modelContext) private var context
    @Query private var progress: [StudyProgress]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("Preparation for the AP® Macroeconomics Exam")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ForEach(MacroUnit.allCases) { unit in
                        NavigationLink(value: unit) {
                            unitCard(unit)
                        }
                        .buttonStyle(.plain)
                    }
                    APDisclaimerFooter()
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Study by Unit")
            .navigationDestination(for: MacroUnit.self) { unit in
                UnitTopicView(unit: unit)
            }
        }
    }

    private func unitCard(_ unit: MacroUnit) -> some View {
        let prog = progress.first(where: { $0.unitNumber == unit.rawValue })
        let mastery = prog?.masteryPercent ?? 0
        return HStack(spacing: 14) {
            Image(systemName: unit.icon)
                .font(.title2)
                .foregroundStyle(Color.unitColor(for: unit))
                .frame(width: 44, height: 44)
                .background(Color.unitColor(for: unit).opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                Text("Unit \(unit.rawValue)")
                    .font(.caption.bold())
                    .foregroundStyle(Color.unitColor(for: unit))
                Text(unit.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                ProgressView(value: mastery, total: 100)
                    .tint(Color.unitColor(for: unit))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Unit Topic View

struct UnitTopicView: View {
    let unit: MacroUnit
    @Query private var questions: [MCQuestion]

    var topics: [String] {
        Array(Set(questions.filter { $0.unit == unit.rawValue }.map(\.topic))).sorted()
    }

    var body: some View {
        List {
            Section {
                NavigationLink("All Questions (\(unitQuestionCount))") {
                    QuizView(questions: questions.filter { $0.unit == unit.rawValue }, title: unit.title)
                }
            }
            Section("Topics") {
                ForEach(topics, id: \.self) { topic in
                    let topicQs = questions.filter { $0.unit == unit.rawValue && $0.topic == topic }
                    NavigationLink {
                        QuizView(questions: topicQs, title: topic)
                    } label: {
                        HStack {
                            Text(topic)
                            Spacer()
                            Text("\(topicQs.count) Qs")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(unit.shortTitle)
    }

    private var unitQuestionCount: Int {
        questions.filter { $0.unit == unit.rawValue }.count
    }
}
