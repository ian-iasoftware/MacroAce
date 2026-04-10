// ReviewAnalyticsView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct ReviewAnalyticsView: View {
    @Query private var progress: [StudyProgress]
    @Query(sort: \UserAnswer.timestamp, order: .reverse) private var answers: [UserAnswer]
    @Query(sort: \TestSession.startDate, order: .reverse) private var sessions: [TestSession]
    @Query(sort: \FRQResponse.timestamp, order: .reverse) private var frqResponses: [FRQResponse]

    @State private var showLegal = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    overallStats
                    unitBreakdown
                    recentActivity
                    frqHistory

                    Button { showLegal = true } label: {
                        Label("Legal / About", systemImage: "info.circle")
                            .font(.subheadline)
                    }
                    .padding(.top)

                    APDisclaimerFooter()
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Review & Analytics")
            .sheet(isPresented: $showLegal) { LegalView() }
        }
    }

    // MARK: - Overall Stats

    private var overallStats: some View {
        let total = answers.count
        let correct = answers.filter(\.isCorrect).count
        let pct = total > 0 ? Double(correct) / Double(total) : 0

        return VStack(spacing: 12) {
            Text("Overall Performance")
                .font(.sectionTitle)
            HStack(spacing: 20) {
                ProgressRing(progress: pct, size: 90)
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(correct)/\(total) correct")
                        .font(.headline)
                    Text("\(sessions.filter(\.isCompleted).count) tests completed")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(frqResponses.count) FRQs graded")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Unit Breakdown

    private var unitBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Unit")
                .font(.sectionTitle)
            ForEach(MacroUnit.allCases) { unit in
                let prog = progress.first(where: { $0.unitNumber == unit.rawValue })
                HStack {
                    Image(systemName: unit.icon)
                        .foregroundStyle(Color.unitColor(for: unit))
                        .frame(width: 24)
                    Text(unit.shortTitle)
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(prog?.questionsAttempted ?? 0) attempted")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(Int(prog?.masteryPercent ?? 0))%")
                        .font(.caption.bold())
                        .frame(width: 36)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Recent Activity

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Answers")
                .font(.sectionTitle)
            if answers.isEmpty {
                Text("No answers yet. Start practicing!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(answers.prefix(10), id: \.id) { answer in
                    HStack {
                        Image(systemName: answer.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(answer.isCorrect ? .green : .red)
                        Text(answer.questionID)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(answer.timestamp.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - FRQ History

    private var frqHistory: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FRQ History")
                .font(.sectionTitle)
            if frqResponses.isEmpty {
                Text("No FRQ responses yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(frqResponses.prefix(5), id: \.id) { response in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(response.promptID)
                                .font(.caption.weight(.medium))
                            Text(response.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        Spacer()
                        Text("\(response.score)/\(response.totalPoints)")
                            .font(.subheadline.bold())
                            .foregroundStyle(response.score > response.totalPoints / 2 ? .green : .orange)
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
