// FRQGradingService.swift
// Macro Ace — On-device FRQ grading with Apple Intelligence

import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Result from grading an FRQ response
struct FRQGradeResult: Sendable {
    let score: Int
    let totalPoints: Int
    let feedback: String
}

@MainActor
final class FRQGradingService {

    /// Checks whether on-device Foundation Model is available
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return SystemLanguageModel.default.isAvailable
        }
        #endif
        return false
    }

    /// Grade a student's FRQ response using on-device AI
    static func grade(
        prompt: FRQPrompt,
        studentResponse: String
    ) async -> FRQGradeResult {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), Self.isAvailable {
            return await gradeWithFoundationModel(prompt: prompt, studentResponse: studentResponse)
        }
        #endif
        return fallbackGrade(prompt: prompt, studentResponse: studentResponse)
    }

    // MARK: - Foundation Model Grading

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private static func gradeWithFoundationModel(
        prompt: FRQPrompt,
        studentResponse: String
    ) async -> FRQGradeResult {
        do {
            let session = LanguageModelSession()

            let gradingPrompt = """
            You are an AP® Macroeconomics exam grader. Grade the following student response.

            QUESTION:
            \(prompt.prompt)

            SCORING RUBRIC (Total: \(prompt.totalPoints) points):
            \(prompt.rubric)

            MODEL ANSWER (for reference):
            \(prompt.modelAnswer)

            STUDENT'S RESPONSE:
            \(studentResponse)

            Provide your response in this exact format:
            SCORE: [number]/\(prompt.totalPoints)
            FEEDBACK:
            [Detailed, constructive feedback explaining which rubric points were earned and which were missed. Be specific and encouraging.]
            """

            let response = try await session.respond(to: gradingPrompt)
            let text = response.content

            // Parse score from response
            let score = parseScore(from: text, total: prompt.totalPoints)
            let feedback = parseFeedback(from: text)

            return FRQGradeResult(
                score: score,
                totalPoints: prompt.totalPoints,
                feedback: feedback.isEmpty ? text : feedback
            )
        } catch {
            return fallbackGrade(prompt: prompt, studentResponse: studentResponse)
        }
    }
    #endif

    // MARK: - Fallback Grading

    private static func fallbackGrade(
        prompt: FRQPrompt,
        studentResponse: String
    ) -> FRQGradeResult {
        // Simple heuristic-based grading when Foundation Model unavailable
        let wordCount = studentResponse.split(separator: " ").count
        let rubricKeywords = extractKeywords(from: prompt.rubric + " " + prompt.modelAnswer)
        let responseLower = studentResponse.lowercased()

        var matchedKeywords = 0
        for keyword in rubricKeywords {
            if responseLower.contains(keyword.lowercased()) {
                matchedKeywords += 1
            }
        }

        let keywordRatio = rubricKeywords.isEmpty ? 0 : Double(matchedKeywords) / Double(rubricKeywords.count)
        let lengthFactor = min(1.0, Double(wordCount) / 100.0)
        let rawScore = keywordRatio * 0.7 + lengthFactor * 0.3
        let score = min(prompt.totalPoints, Int(round(rawScore * Double(prompt.totalPoints))))

        let feedback = generateFallbackFeedback(
            score: score, total: prompt.totalPoints,
            wordCount: wordCount, matchedRatio: keywordRatio
        )

        return FRQGradeResult(score: score, totalPoints: prompt.totalPoints, feedback: feedback)
    }

    // MARK: - Helpers

    private static func parseScore(from text: String, total: Int) -> Int {
        // Look for "SCORE: X/Y" pattern
        let pattern = #"SCORE:\s*(\d+)"#
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text),
           let score = Int(text[range]) {
            return min(score, total)
        }
        return 0
    }

    private static func parseFeedback(from text: String) -> String {
        if let range = text.range(of: "FEEDBACK:") {
            return String(text[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return text
    }

    private static func extractKeywords(from text: String) -> [String] {
        let stopWords: Set<String> = ["the","a","an","is","are","was","were","be","been","for","of",
            "and","or","in","on","at","to","it","its","this","that","with","from","by","as","but"]
        let words = text.components(separatedBy: .alphanumerics.inverted)
            .filter { $0.count > 3 && !stopWords.contains($0.lowercased()) }
        return Array(Set(words).prefix(30))
    }

    private static func generateFallbackFeedback(
        score: Int, total: Int, wordCount: Int, matchedRatio: Double
    ) -> String {
        var parts: [String] = []
        parts.append("Score: \(score)/\(total)")
        parts.append("")

        if wordCount < 30 {
            parts.append("• Your response is quite brief. Try to provide more detail and fully address each part of the question.")
        } else if wordCount > 200 {
            parts.append("• Good level of detail in your response.")
        }

        if matchedRatio > 0.6 {
            parts.append("• You covered many of the key concepts from the rubric. Well done!")
        } else if matchedRatio > 0.3 {
            parts.append("• You addressed some key concepts but missed others. Review the rubric to see which points you may have missed.")
        } else {
            parts.append("• Consider reviewing the relevant unit material. Many key rubric concepts were not addressed in your response.")
        }

        parts.append("")
        parts.append("Note: This is an automated estimate. On-device AI grading is available on devices that support Apple Intelligence for more detailed feedback.")

        return parts.joined(separator: "\n")
    }
}
