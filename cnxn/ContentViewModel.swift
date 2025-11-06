//
//  ContentViewModel.swift
//  cnxn
//
//  Created by Claude Code on 11/4/25.
//

import Foundation
import CoreLocation
import Combine

@MainActor
class ContentViewModel: ObservableObject {
    @Published var userDescription: String = ""
    @Published var capturedPlacetime: PlacetimeCapture?
    @Published var isProcessing: Bool = false
    @Published var showingResult: Bool = false

    let locationManager = LocationManager()
    private let descriptionProcessor = DescriptionProcessor()
    private var cancellables = Set<AnyCancellable>()

    init() {
        print("🔵 ContentViewModel initialized")

        // Observe location changes and trigger view updates
        locationManager.$location
            .sink { [weak self] newLocation in
                print("🔵 Location changed in ViewModel: \(newLocation?.coordinate.latitude ?? 0), \(newLocation?.coordinate.longitude ?? 0)")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        // Observe authorization status changes
        locationManager.$authorizationStatus
            .sink { [weak self] status in
                print("🔵 Authorization status changed in ViewModel: \(status.description)")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        // Observe error changes
        locationManager.$error
            .sink { [weak self] error in
                print("🔵 Error changed in ViewModel: \(error?.localizedDescription ?? "none")")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    func captureLocation() {
        print("🔵 captureLocation called in ViewModel")
        locationManager.captureCurrentLocation()
    }

    func submitDescription() {
        guard !userDescription.isEmpty else {
            print("🔵 Submit failed: empty description")
            return
        }
        guard let location = locationManager.location else {
            print("🔵 Submit failed: no location")
            return
        }

        print("🔵 Submitting description for processing...")
        isProcessing = true

        Task {
            do {
                // Process the description with Apple Intelligence
                print("🔵 Starting AI normalization...")
                let normalized = await descriptionProcessor.processDescription(userDescription)

                // Create the placetime capture with normalized data
                let capture = PlacetimeCapture(
                    location: location.coordinate,
                    timestamp: Date(),
                    rawDescription: userDescription,
                    processedDescription: descriptionProcessor.basicCleanup(userDescription),
                    normalizedDescription: normalized.normalized,
                    extractedEntities: normalized.entities
                )

                print("🔵 Capture created with normalized description")

                // Update UI on main thread
                await MainActor.run {
                    self.capturedPlacetime = capture
                    self.isProcessing = false
                    self.showingResult = true
                    print("🔵 ✅ Processing complete, UI updated")
                }

                // TODO: Send to AWS backend for matching
                // - Upload placetime + normalized description + embedding
                // - Initiate similarity search (using normalized text)
                // - Wait for potential matches

            } catch {
                print("🔵 ❌ Error processing description: \(error)")
                await MainActor.run {
                    self.isProcessing = false
                }
            }
        }
    }

    func reset() {
        userDescription = ""
        capturedPlacetime = nil
        showingResult = false
        locationManager.location = nil
        locationManager.error = nil
    }

    var hasLocation: Bool {
        let result = locationManager.location != nil
        print("🔵 hasLocation checked: \(result), location: \(locationManager.location?.coordinate.latitude ?? 0), \(locationManager.location?.coordinate.longitude ?? 0)")
        return result
    }

    var canSubmit: Bool {
        let result = hasLocation && !userDescription.isEmpty && !isProcessing
        print("🔵 canSubmit checked: \(result)")
        return result
    }
}
