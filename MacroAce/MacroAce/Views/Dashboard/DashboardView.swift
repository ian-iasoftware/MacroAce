// DashboardView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @Query private var progress: [StudyProgress]
    @Query private var answers: [UserAnswer]
    @Query private var sessions: [TestSession]
    @Query private var mcqs: [MCQuestion]

    @State private var navigateToQuickPractice = false
    @State private var navigateToFlashcards = false
    @State private var navigateToFRQ = false
    @State private var navigateTo15MCQs = false
    @State private var quiz15Questions: [MCQuestion] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerCard
                    statsRow
                    unitProgressSection
                    quickActions
                    APDisclaimerFooter()
                        .padding(.bottom)
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Macro Ace")
            .navigationDestination(isPresented: $navigateToFlashcards) {
                FlashcardsView()
            }
            .navigationDestination(isPresented: $navigateToFRQ) {
                FRQListView()
            }
            .navigationDestination(isPresented: $navigateTo15MCQs) {
                QuizView(questions: quiz15Questions, title: "Quick 15 MCQs")
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(spacing: 8) {
            Text("Preparation for the AP® Macroeconomics Exam")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 20) {
                ProgressRing(progress: overallMastery, size: 80)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Overall Mastery")
                        .font(.headline)
                    Text("\(totalAnswered) questions answered")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(sessions.filter(\.isCompleted).count) tests completed")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Stats

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(title: "MCQs", value: "\(mcqs.count)", icon: "list.bullet.rectangle", color: .accentGreen)
            StatCard(title: "Correct", value: "\(totalCorrect)", icon: "checkmark.circle", color: .green)
            StatCard(title: "Streak", value: "\(currentStreak)", icon: "flame.fill", color: .orange)
        }
    }

    // MARK: - Unit Progress

    private var unitProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Unit Progress")
                .font(.sectionTitle)
            ForEach(MacroUnit.allCases) { unit in
                unitRow(unit)
            }
        }
    }

    private func unitRow(_ unit: MacroUnit) -> some View {
        let prog = progress.first(where: { $0.unitNumber == unit.rawValue })
        let mastery = prog?.masteryPercent ?? 0
        return HStack(spacing: 12) {
            Image(systemName: unit.icon)
                .foregroundStyle(Color.unitColor(for: unit))
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(unit.title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                ProgressView(value: mastery, total: 100)
                    .tint(Color.unitColor(for: unit))
            }
            Text("\(Int(mastery))%")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .frame(width: 36)
        }
        .padding(12)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.sectionTitle)
            quickActionButton("Give me 15 MCQs", icon: "list.number", color: Color.accentGreen) {
                quiz15Questions = Array(mcqs.shuffled().prefix(15))
                navigateTo15MCQs = true
            }
            HStack(spacing: 12) {
                quickActionButton("Flashcards", icon: "rectangle.on.rectangle", color: .purple) {
                    navigateToFlashcards = true
                }
                quickActionButton("FRQ Practice", icon: "pencil.and.list.clipboard", color: .teal) {
                    navigateToFRQ = true
                }
            }
        }
    }

    private func quickActionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption.bold())
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Computed

    private var overallMastery: Double {
        let total = progress.reduce(0) { $0 + $1.questionsAttempted }
        let correct = progress.reduce(0) { $0 + $1.questionsCorrect }
        guard total > 0 else { return 0 }
        return Double(correct) / Double(total)
    }

    private var totalAnswered: Int { answers.count }
    private var totalCorrect: Int { answers.filter(\.isCorrect).count }

    private var currentStreak: Int {
        var streak = 0
        for a in answers.sorted(by: { $0.timestamp > $1.timestamp }) {
            if a.isCorrect { streak += 1 } else { break }
        }
        return streak
    }
}
