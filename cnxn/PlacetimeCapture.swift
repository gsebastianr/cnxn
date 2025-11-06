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
    var processedDescription: String?

    var formattedLocation: String {
        String(format: "%.6f, %.6f", location.latitude, location.longitude)
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}
