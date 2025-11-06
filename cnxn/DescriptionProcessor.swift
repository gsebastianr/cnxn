//
//  DescriptionProcessor.swift
//  cnxn
//
//  Created by Claude Code on 11/4/25.
//

import Foundation

class DescriptionProcessor {
    private let intelligenceProcessor = AppleIntelligenceProcessor()

    /// Processes a raw description using Apple Intelligence for normalization
    /// - Parameter rawText: The user's original description
    /// - Returns: A NormalizedDescription containing original, normalized text, and extracted entities
    func processDescription(_ rawText: String) async -> NormalizedDescription {
        print("🔄 DescriptionProcessor: Processing text...")

        // Use Apple Intelligence for normalization
        let result = await intelligenceProcessor.normalize(rawText)

        print("🔄 DescriptionProcessor: Normalized '\(rawText.prefix(30))...' -> '\(result.normalized.prefix(30))...'")

        return result
    }

    /// Legacy synchronous method for basic text cleanup
    /// Use processDescription(_:) async version for AI-powered normalization
    func basicCleanup(_ rawText: String) -> String {
        var processed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        processed = processed.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)

        if let first = processed.first {
            processed = first.uppercased() + processed.dropFirst()
        }

        return processed
    }

    /// Future: Generate embeddings for backend similarity matching
    /// This will be implemented when integrating with AWS backend
    func generateEmbedding(_ text: String) -> [Float] {
        // TODO: Implement embedding generation
        // Options:
        // 1. Use Apple's NLEmbedding (word-level embeddings)
        // 2. Send normalized text to AWS for server-side embedding
        // 3. Use Core ML model for on-device sentence embeddings
        return []
    }
}
