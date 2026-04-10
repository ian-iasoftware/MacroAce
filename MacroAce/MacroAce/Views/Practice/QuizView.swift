// QuizView.swift
// Macro Ace — Core MCQ Quiz Experience

import SwiftUI
import SwiftData
import FoundationModels

struct QuizView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let questions: [MCQuestion]
    let title: String
    var testSessionID: String? = nil
    var timedMinutes: Int? = nil

    @State private var currentIndex = 0
    @State private var selectedAnswer: String? = nil
    @State private var hasSubmitted = false
    @State private var correctCount = 0
    @State private var answeredCount = 0
    @State private var showResults = false
    @State private var reviewMistakes: [(MCQuestion, String)] = []
    @State private var timeRemaining: TimeInterval = 0
    @State private var timerActive = false
    @State private var isPaused = false
    @State private var aiExplanation: String? = nil
    @State private var isLoadingAI = false
    @State private var aiError: String? = nil

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let aiModel = SystemLanguageModel.default

    var body: some View {
        Group {
            if showResults {
                resultsView
            } else if questions.isEmpty {
                EmptyStateView(icon: "questionmark.circle", title: "No Questions", message: "No questions available for this selection.")
            } else {
                questionView
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let mins = timedMinutes {
                timeRemaining = TimeInterval(mins * 60)
                timerActive = true
            }
        }
        .onReceive(timer) { _ in
            guard timerActive, !isPaused, timeRemaining > 0 else { return }
            timeRemaining -= 1
            if timeRemaining <= 0 { showResults = true }
        }
    }

    // MARK: - Question View

    private var questionView: some View {
        let q = questions[currentIndex]
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Progress bar
                HStack {
                    Text("Q\(currentIndex + 1) of \(questions.count)")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    if timedMinutes != nil {
                        timerLabel
                    }
                    Text("\(correctCount)/\(answeredCount) correct")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: Double(currentIndex), total: Double(questions.count))
                    .tint(.accentGreen)

                if let unit = q.macroUnit {
                    UnitBadge(unit: unit)
                }

                // Stem
                Text(q.stem)
                    .font(.body)
                    .padding(.vertical, 4)

                // Choices
                ForEach(q.choices, id: \.0) { letter, text in
                    choiceButton(letter: letter, text: text, question: q)
                }

                // Submit / Next
                if !hasSubmitted {
                    Button {
                        submitAnswer(q)
                    } label: {
                        Text("Submit")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.accentGreen)
                    .disabled(selectedAnswer == nil)
                } else {
                    // Explanation
                    VStack(alignment: .leading, spacing: 8) {
                        Label(selectedAnswer == q.correctAnswer ? "Correct!" : "Incorrect",
                              systemImage: selectedAnswer == q.correctAnswer ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.headline)
                            .foregroundStyle(selectedAnswer == q.correctAnswer ? .green : .red)
                        Text(q.explanation)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        // AI Explanation
                        if let aiText = aiExplanation {
                            Divider()
                            Label("AI Explanation", systemImage: "sparkles")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.accentBlue)
                            Text(aiText)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else if let error = aiError {
                            Divider()
                            Label(error, systemImage: "exclamationmark.triangle")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        } else if isLoadingAI {
                            Divider()
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Generating explanation...")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } else if aiModel.availability == .available {
                            Divider()
                            Button {
                                Task { await explainWithAI(q) }
                            } label: {
                                Label("Explain with AI", systemImage: "sparkles")
                                    .font(.subheadline.bold())
                            }
                            .buttonStyle(.borderless)
                            .tint(Color.accentBlue)
                        }
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button {
                        nextQuestion()
                    } label: {
                        Text(currentIndex < questions.count - 1 ? "Next Question" : "See Results")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.accentBlue)
                }
            }
            .padding()
        }
        .background(AppGradient())
    }

    // MARK: - Timer

    private var timerLabel: some View {
        let mins = Int(timeRemaining) / 60
        let secs = Int(timeRemaining) % 60
        return HStack(spacing: 4) {
            Image(systemName: "clock")
            Text(String(format: "%d:%02d", mins, secs))
                .monospacedDigit()
            Button {
                isPaused.toggle()
            } label: {
                Image(systemName: isPaused ? "play.fill" : "pause.fill")
            }
        }
        .font(.caption.bold())
        .foregroundStyle(timeRemaining < 300 ? .red : .secondary)
    }

    // MARK: - Choice Button

    private func choiceButton(letter: String, text: String, question: MCQuestion) -> some View {
        let isSelected = selectedAnswer == letter
        let isCorrect = letter == question.correctAnswer
        var bg: Color = .clear
        if hasSubmitted {
            if isCorrect { bg = .green.opacity(0.15) }
            else if isSelected { bg = .red.opacity(0.15) }
        }

        return Button {
            guard !hasSubmitted else { return }
            selectedAnswer = letter
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(letter)
                    .font(.subheadline.bold())
                    .frame(width: 28, height: 28)
                    .background(isSelected ? Color.accentGreen : Color.secondary.opacity(0.15))
                    .foregroundStyle(isSelected ? .white : .primary)
                    .clipShape(Circle())
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding()
            .background(bg == .clear ? Color(.secondarySystemBackground) : bg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentGreen : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Logic

    private func submitAnswer(_ q: MCQuestion) {
        guard let selected = selectedAnswer else { return }
        hasSubmitted = true
        answeredCount += 1
        let correct = selected == q.correctAnswer
        if correct { correctCount += 1 }
        else { reviewMistakes.append((q, selected)) }

        // Persist answer
        let answer = UserAnswer(questionID: q.id, selectedAnswer: selected, isCorrect: correct, testSessionID: testSessionID)
        context.insert(answer)

        // Update progress
        if let unit = q.macroUnit {
            let desc = FetchDescriptor<StudyProgress>(predicate: #Predicate { $0.unitNumber == unit.rawValue })
            if let prog = try? context.fetch(desc).first {
                prog.questionsAttempted += 1
                if correct { prog.questionsCorrect += 1 }
                prog.lastStudied = .now
            }
        }
        try? context.save()
    }

    private func nextQuestion() {
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            selectedAnswer = nil
            hasSubmitted = false
            aiExplanation = nil
            aiError = nil
            isLoadingAI = false
        } else {
            showResults = true
        }
    }
    
    private func explainWithAI(_ q: MCQuestion) async {
        guard let selected = selectedAnswer else { return }
        isLoadingAI = true
        aiError = nil
        
        let wasCorrect = selected == q.correctAnswer
        let instructions = """
            You are an AP Macroeconomics tutor. Explain why the answer is correct or incorrect \
            in about 200 words. Be educational and help the student understand the underlying \
            economic concept. Use simple language.
            """
        
        let prompt = """
            Question: \(q.stem)
            
            A) \(q.choiceA)
            B) \(q.choiceB)
            C) \(q.choiceC)
            D) \(q.choiceD)
            
            Student selected: \(selected)
            Correct answer: \(q.correctAnswer)
            The student was \(wasCorrect ? "correct" : "incorrect").
            
            Explain why \(q.correctAnswer) is correct and help the student understand this macroeconomics concept.
            """
        
        do {
            let session = LanguageModelSession(instructions: instructions)
            let response = try await session.respond(to: prompt)
            aiExplanation = response.content
        } catch {
            aiError = "AI unavailable"
        }
        
        isLoadingAI = false
    }

    // MARK: - Results

    private var resultsView: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: scoreIcon)
                    .font(.system(size: 60))
                    .foregroundStyle(scoreColor)
                    .padding(.top, 30)

                Text("Quiz Complete!")
                    .font(.heroTitle)

                ProgressRing(progress: Double(correctCount) / max(Double(answeredCount), 1), size: 120)

                Text("\(correctCount) out of \(answeredCount) correct")
                    .font(.title3)

                if !reviewMistakes.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Review Mistakes")
                            .font(.sectionTitle)
                        ForEach(reviewMistakes, id: \.0.id) { q, selected in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(q.stem)
                                    .font(.subheadline)
                                    .lineLimit(2)
                                HStack {
                                    Label("Your answer: \(selected)", systemImage: "xmark.circle")
                                        .foregroundStyle(.red)
                                    Spacer()
                                    Label("Correct: \(q.correctAnswer)", systemImage: "checkmark.circle")
                                        .foregroundStyle(.green)
                                }
                                .font(.caption)
                                Text(q.explanation)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(.accentGreen)
                    .padding(.bottom)

                APDisclaimerFooter()
            }
            .padding()
        }
        .background(AppGradient())
    }

    private var scoreIcon: String {
        let pct = Double(correctCount) / max(Double(answeredCount), 1)
        if pct >= 0.8 { return "star.fill" }
        if pct >= 0.6 { return "hand.thumbsup.fill" }
        return "book.fill"
    }

    private var scoreColor: Color {
        let pct = Double(correctCount) / max(Double(answeredCount), 1)
        if pct >= 0.8 { return .yellow }
        if pct >= 0.6 { return .green }
        return .blue
    }
}
