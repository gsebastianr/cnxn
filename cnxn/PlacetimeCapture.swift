//
//  PlacetimeCapture.swift
//  cnxn
//
//  Created by Claude Code on 11/4/25.
//

import Foundation
import CoreLocation

struct PlacetimeCapture: Identifiable {
    let id = UUID()
    let location: CLLocationCoordinate2D
    let timestamp: Date
    let rawDescription: String
    var processedDescription: String? // Legacy field
    var normalizedDescription: String? // AI-normalized version for matching
    var extractedEntities: ExtractedEntities? // Key elements extracted

    var formattedLocation: String {
        String(format: "%.6f, %.6f", location.latitude, location.longitude)
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }

    var formattedEntities: String? {
        guard let entities = extractedEntities else { return nil }

        var parts: [String] = []
        if !entities.people.isEmpty {
            parts.append("👥 \(entities.people.joined(separator: ", "))")
        }
        if !entities.places.isEmpty {
            parts.append("📍 \(entities.places.joined(separator: ", "))")
        }
        if !entities.activities.isEmpty {
            parts.append("🎯 \(entities.activities.joined(separator: ", "))")
        }
        if !entities.topics.isEmpty {
            parts.append("💬 \(entities.topics.joined(separator: ", "))")
        }

        return parts.isEmpty ? nil : parts.joined(separator: "\n")
    }
}
