// FullTestView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct FullTestView: View {
    @Environment(\.modelContext) private var context
    @Query private var allQuestions: [MCQuestion]
    @Query(sort: \TestSession.startDate, order: .reverse) private var sessions: [TestSession]
    @State private var activeTest = false
    @State private var testQuestions: [MCQuestion] = []
    @State private var testSession: TestSession? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Preparation for the AP® Macroeconomics Exam")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Start new test
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(Color.accentGreen)
                        Text("Full Practice Exam")
                            .font(.headline)
                        Text("75 multiple-choice questions • 90 minutes")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button {
                            startNewTest()
                        } label: {
                            Text("Start Test")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.accentGreen)
                        .disabled(allQuestions.count < 75)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Past tests
                    if !sessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Past Tests")
                                .font(.sectionTitle)
                            ForEach(sessions) { session in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(session.startDate.formatted(date: .abbreviated, time: .shortened))
                                            .font(.subheadline.weight(.medium))
                                        Text(session.isCompleted ? "Completed" : "In Progress")
                                            .font(.caption)
                                            .foregroundStyle(session.isCompleted ? .green : .orange)
                                    }
                                    Spacer()
                                    if session.isCompleted {
                                        VStack(alignment: .trailing) {
                                            Text("\(Int(session.scorePercent))%")
                                                .font(.title3.bold())
                                            Text("AP Score: \(session.apScore)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                                .padding()
                                .background(.regularMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    APDisclaimerFooter()
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Practice Tests")
            .navigationDestination(isPresented: $activeTest) {
                if !testQuestions.isEmpty {
                    QuizView(
                        questions: testQuestions,
                        title: "Full Practice Test",
                        testSessionID: testSession?.id,
                        timedMinutes: 90
                    )
                    .onDisappear { finalizeTest() }
                }
            }
        }
    }

    private func startNewTest() {
        let shuffled = allQuestions.shuffled()
        testQuestions = Array(shuffled.prefix(min(75, shuffled.count)))
        let session = TestSession(questionIDs: testQuestions.map(\.id))
        context.insert(session)
        try? context.save()
        testSession = session
        activeTest = true
    }

    private func finalizeTest() {
        guard let session = testSession else { return }
        let sessionID = session.id
        let desc = FetchDescriptor<UserAnswer>(
            predicate: #Predicate { $0.testSessionID == sessionID }
        )
        if let answers = try? context.fetch(desc) {
            session.correctCount = answers.filter(\.isCorrect).count
            session.isCompleted = true
            session.endDate = .now
            try? context.save()
        }
    }
}
