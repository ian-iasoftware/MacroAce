// LegalView.swift
// Macro Ace

import SwiftUI

struct LegalView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // App Header
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Color.accentGreen)
                        Text("Macro Ace")
                            .font(.heroTitle)
                        Text("Preparation for the AP® Macroeconomics Exam")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Text("Version 1.0")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom)

                    // Required AP® Disclaimer
                    disclaimerSection(
                        title: "AP® Trademark Notice",
                        content: "AP® is a registered trademark of the College Board, which is not affiliated with, and does not endorse, this product."
                    )

                    // Original Content Notice
                    disclaimerSection(
                        title: "Original Content",
                        content: """
                        All practice questions, free-response question prompts, scoring rubrics, \
                        model answers, and flashcard content in Macro Ace are 100% original material \
                        created specifically for this application.

                        No questions, prompts, or content have been copied, paraphrased, or derived \
                        from official College Board AP® Macroeconomics exams, released exam materials, \
                        or any other copyrighted College Board publications.

                        These are realistic, original sample questions designed to help students prepare \
                        for the AP® Macroeconomics Exam. They do not represent actual exam questions.
                        """
                    )

                    // Privacy
                    disclaimerSection(
                        title: "Privacy & Data",
                        content: """
                        Macro Ace is designed to be fully offline and privacy-focused. \
                        All study data, progress, and responses are stored locally on your device \
                        using SwiftData. No data is transmitted to any server.

                        FRQ grading uses Apple's on-device Foundation Model when available, \
                        meaning your written responses never leave your device.
                        """
                    )

                    // Copyright
                    disclaimerSection(
                        title: "Copyright",
                        content: "© 2025 Macro Ace. All rights reserved. All original content in this application is protected by copyright."
                    )
                }
                .padding()
            }
            .background(AppGradient())
            .navigationTitle("Legal & About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func disclaimerSection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
