// FRQListView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct FRQListView: View {
    @Query(sort: \FRQPrompt.unit) private var prompts: [FRQPrompt]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Preparation for the AP® Macroeconomics Exam")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .listRowBackground(Color.clear)
                }
                ForEach(MacroUnit.allCases) { unit in
                    let unitPrompts = prompts.filter { $0.unit == unit.rawValue }
                    if !unitPrompts.isEmpty {
                        Section(unit.title) {
                            ForEach(unitPrompts, id: \.id) { prompt in
                                NavigationLink {
                                    FRQPracticeView(prompt: prompt)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(prompt.title)
                                            .font(.subheadline.weight(.medium))
                                        Text("\(prompt.totalPoints) points")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("FRQ Practice")
        }
    }
}

// MARK: - FRQ Practice View

struct FRQPracticeView: View {
    @Environment(\.modelContext) private var context
    let prompt: FRQPrompt

    @State private var responseText = ""
    @State private var isGrading = false
    @State private var gradeResult: FRQGradeResult? = nil
    @State private var showRubric = false
    @State private var showModelAnswer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let unit = MacroUnit(rawValue: prompt.unit) {
                    UnitBadge(unit: unit)
                }

                Text(prompt.title)
                    .font(.headline)

                Text(prompt.prompt)
                    .font(.body)
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack {
                    Button { showRubric.toggle() } label: {
                        Label("Rubric", systemImage: "list.clipboard")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    Button { showModelAnswer.toggle() } label: {
                        Label("Model Answer", systemImage: "doc.text")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                }

                if showRubric {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Scoring Rubric (\(prompt.totalPoints) points)")
                            .font(.caption.bold())
                        Text(prompt.rubric)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color.yellow.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if showModelAnswer {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Model Answer")
                            .font(.caption.bold())
                        Text(prompt.modelAnswer)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color.green.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Response area
                Text("Your Response")
                    .font(.subheadline.weight(.semibold))

                TextEditor(text: $responseText)
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.quaternary)
                    )

                Button {
                    Task { await gradeResponse() }
                } label: {
                    HStack {
                        if isGrading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(isGrading ? "Grading…" : "Submit for Grading")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentGreen)
                .disabled(responseText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGrading)

                if FRQGradingService.isAvailable {
                    Label("On-device AI grading powered by Apple Intelligence", systemImage: "apple.intelligence")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Label("Keyword-based grading (Apple Intelligence not available on this device)", systemImage: "info.circle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                // Grade result
                if let result = gradeResult {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Score")
                                .font(.headline)
                            Spacer()
                            Text("\(result.score)/\(result.totalPoints)")
                                .font(.title2.bold())
                                .foregroundStyle(result.score > result.totalPoints / 2 ? .green : .orange)
                        }
                        Divider()
                        Text("Feedback")
                            .font(.subheadline.weight(.semibold))
                        Text(result.feedback)
                            .font(.subheadline)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                APDisclaimerFooter()
            }
            .padding()
        }
        .background(AppGradient())
        .navigationTitle("FRQ")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func gradeResponse() async {
        isGrading = true
        let result = await FRQGradingService.grade(prompt: prompt, studentResponse: responseText)
        gradeResult = result
        isGrading = false

        // Save response
        let frqResponse = FRQResponse(
            promptID: prompt.id,
            responseText: responseText,
            score: result.score,
            totalPoints: result.totalPoints,
            feedback: result.feedback
        )
        context.insert(frqResponse)
        try? context.save()
    }
}
