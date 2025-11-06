//
//  AppleIntelligenceProcessor.swift
//  cnxn
//
//  Created by Claude Code on 11/6/25.
//

import Foundation
import NaturalLanguage

/// Processes text descriptions to create normalized, canonical versions
/// for matching similar encounters described by different people
class AppleIntelligenceProcessor {

    // MARK: - Public Interface

    /// Normalizes a description to create a canonical version for matching
    /// - Parameter text: The raw user description
    /// - Returns: A normalized version optimized for similarity matching
    func normalize(_ text: String) async -> NormalizedDescription {
        print("🤖 Starting normalization for text: \(text.prefix(50))...")

        // Simulate processing time (Apple Intelligence would take time)
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds

        // Extract entities and normalize
        let entities = extractEntities(from: text)
        let normalized = createNormalizedText(from: text, entities: entities)

        print("🤖 Normalization complete. Original: \(text.count) chars, Normalized: \(normalized.count) chars")

        return NormalizedDescription(
            original: text,
            normalized: normalized,
            entities: entities
        )
    }

    // MARK: - Entity Extraction

    private func extractEntities(from text: String) -> ExtractedEntities {
        let tagger = NLTagger(tagSchemes: [.nameType, .lexicalClass])
        tagger.string = text

        var people: [String] = []
        var places: [String] = []
        var activities: [String] = []
        var topics: [String] = []

        // Extract named entities
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .nameType) { tag, range in
            guard let tag = tag else { return true }

            let entity = String(text[range])
            switch tag {
            case .personalName:
                people.append(entity)
            case .placeName:
                places.append(entity)
            case .organizationName:
                places.append(entity) // Organizations often represent locations (e.g., "Starbucks")
            default:
                break
            }
            return true
        }

        // Extract activity verbs and noun phrases
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass) { tag, range in
            guard let tag = tag else { return true }

            let word = String(text[range]).lowercased()

            switch tag {
            case .verb:
                // Common activity verbs
                if ["met", "talked", "discussed", "played", "chatted", "spoke", "saw"].contains(word) {
                    activities.append(word)
                }
            case .noun:
                // Common topic nouns
                if ["soccer", "sports", "playground", "work", "business", "coffee", "lunch"].contains(word) {
                    topics.append(word)
                }
            default:
                break
            }
            return true
        }

        // Extract role-based identifiers (parent, mom, dad, colleague, etc.)
        let rolePatterns = ["parent", "mom", "dad", "mother", "father", "colleague", "professional", "friend"]
        for pattern in rolePatterns {
            if text.lowercased().contains(pattern) && !people.contains(pattern) {
                people.append(pattern.capitalized)
            }
        }

        return ExtractedEntities(
            people: people,
            places: places,
            activities: activities,
            topics: topics
        )
    }

    // MARK: - Normalization Logic

    private func createNormalizedText(from text: String, entities: ExtractedEntities) -> String {
        var components: [String] = []

        // Normalize people references
        if !entities.people.isEmpty {
            let peopleStr = entities.people.joined(separator: ", ")
            components.append("People: \(peopleStr)")
        }

        // Normalize location/setting
        if !entities.places.isEmpty {
            let placesStr = entities.places.joined(separator: ", ")
            components.append("Location: \(placesStr)")
        } else {
            // Try to infer location from common keywords
            let locationKeywords = extractLocationKeywords(from: text)
            if !locationKeywords.isEmpty {
                components.append("Setting: \(locationKeywords)")
            }
        }

        // Normalize activities
        if !entities.activities.isEmpty {
            let activitiesStr = standardizeActivities(entities.activities)
            components.append("Activity: \(activitiesStr)")
        }

        // Normalize topics discussed
        if !entities.topics.isEmpty {
            let topicsStr = entities.topics.joined(separator: ", ")
            components.append("Topics: \(topicsStr)")
        }

        // Extract key context from original text
        let context = extractContextualInfo(from: text)
        if !context.isEmpty {
            components.append("Context: \(context)")
        }

        // If we couldn't extract much, create a basic normalized form
        if components.isEmpty {
            return createBasicNormalization(from: text)
        }

        return components.joined(separator: ". ")
    }

    private func extractLocationKeywords(from text: String) -> String {
        let locationKeywords = ["park", "playground", "coffee shop", "café", "cafe", "restaurant",
                               "office", "school", "gym", "store", "mall", "beach", "street"]

        for keyword in locationKeywords {
            if text.lowercased().contains(keyword) {
                return keyword
            }
        }
        return ""
    }

    private func standardizeActivities(activities: [String]) -> String {
        let standardized = activities.map { activity in
            switch activity.lowercased() {
            case "chatted", "talked", "spoke":
                return "conversed"
            case "met", "saw":
                return "met"
            case "discussed":
                return "discussed"
            case "played":
                return "played"
            default:
                return activity
            }
        }
        return Set(standardized).joined(separator: ", ")
    }

    private func extractContextualInfo(from text: String) -> String {
        // Extract child-related context
        if text.lowercased().contains("child") || text.lowercased().contains("kid") ||
           text.lowercased().contains("son") || text.lowercased().contains("daughter") {
            return "children present"
        }

        // Extract professional context
        if text.lowercased().contains("work") || text.lowercased().contains("business") ||
           text.lowercased().contains("professional") {
            return "professional setting"
        }

        return ""
    }

    private func createBasicNormalization(from text: String) -> String {
        // Remove extra whitespace and punctuation
        var normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        normalized = normalized.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)

        // Remove subjective language patterns
        let subjectivePatterns = [
            "amazing", "great", "wonderful", "terrible", "awful", "fantastic",
            "I felt", "I thought", "I believe", "in my opinion"
        ]

        for pattern in subjectivePatterns {
            normalized = normalized.replacingOccurrences(of: pattern, with: "", options: [.caseInsensitive])
        }

        // Standardize tense to past simple
        normalized = normalized.replacingOccurrences(of: "I was ", with: "")
        normalized = normalized.replacingOccurrences(of: "I am ", with: "")

        return normalized.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Data Models

struct NormalizedDescription {
    let original: String
    let normalized: String
    let entities: ExtractedEntities
}

struct ExtractedEntities {
    let people: [String]
    let places: [String]
    let activities: [String]
    let topics: [String]

    var isEmpty: Bool {
        people.isEmpty && places.isEmpty && activities.isEmpty && topics.isEmpty
    }
}
