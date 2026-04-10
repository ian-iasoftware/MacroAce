// FlashcardsView.swift
// Macro Ace

import SwiftUI
import SwiftData

struct FlashcardsView: View {
    @Query(sort: \Flashcard.unit) private var cards: [Flashcard]
    @State private var selectedUnit: MacroUnit? = nil
    @State private var currentIndex = 0
    @State private var isFlipped = false

    private var filteredCards: [Flashcard] {
        if let unit = selectedUnit {
            return cards.filter { $0.unit == unit.rawValue }
        }
        return cards
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Unit filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: selectedUnit == nil) {
                            selectedUnit = nil; currentIndex = 0; isFlipped = false
                        }
                        ForEach(MacroUnit.allCases) { unit in
                            FilterChip(title: unit.shortTitle, isSelected: selectedUnit == unit) {
                                selectedUnit = unit; currentIndex = 0; isFlipped = false
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                if filteredCards.isEmpty {
                    Spacer()
                    EmptyStateView(icon: "rectangle.on.rectangle", title: "No Cards", message: "No flashcards found.")
                    Spacer()
                } else {
                    Text("\(currentIndex + 1) of \(filteredCards.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Card
                    flashCard
                        .onTapGesture { withAnimation(.spring(duration: 0.4)) { isFlipped.toggle() } }

                    // Controls
                    HStack(spacing: 40) {
                        Button { previousCard() } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.title)
                        }
                        .disabled(currentIndex == 0)

                        Button {
                            filteredCards[currentIndex].mastered.toggle()
                        } label: {
                            Image(systemName: filteredCards[currentIndex].mastered ? "checkmark.circle.fill" : "circle")
                                .font(.title)
                                .foregroundStyle(filteredCards[currentIndex].mastered ? .green : .secondary)
                        }

                        Button { nextCard() } label: {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.title)
                        }
                        .disabled(currentIndex >= filteredCards.count - 1)
                    }
                    .padding(.bottom)
                }

                APDisclaimerFooter()
            }
            .background(AppGradient())
            .navigationTitle("Flashcards")
        }
    }

    private var flashCard: some View {
        let card = filteredCards[currentIndex]
        return ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, y: 4)

            VStack(spacing: 12) {
                Text(isFlipped ? "Definition" : "Term")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text(isFlipped ? card.definition : card.term)
                    .font(.title3.weight(.medium))
                    .multilineTextAlignment(.center)
                    .padding()
                Text("Tap to flip")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(24)
            .rotation3DEffect(.degrees(isFlipped ? 0 : 0), axis: (x: 0, y: 1, z: 0))
        }
        .frame(height: 280)
        .padding(.horizontal)
    }

    private func nextCard() {
        guard currentIndex < filteredCards.count - 1 else { return }
        isFlipped = false
        currentIndex += 1
    }

    private func previousCard() {
        guard currentIndex > 0 else { return }
        isFlipped = false
        currentIndex -= 1
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.accentGreen : Color.secondary.opacity(0.12))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}
