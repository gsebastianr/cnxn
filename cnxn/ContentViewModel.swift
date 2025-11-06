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
        guard !userDescription.isEmpty else { return }
        guard let location = locationManager.location else { return }

        isProcessing = true

        // Process the description
        let processed = descriptionProcessor.processDescription(userDescription)

        // Create the placetime capture
        let capture = PlacetimeCapture(
            location: location.coordinate,
            timestamp: Date(),
            rawDescription: userDescription,
            processedDescription: processed
        )

        // Simulate brief processing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.capturedPlacetime = capture
            self.isProcessing = false
            self.showingResult = true
        }

        // TODO: Send to AWS backend for matching
        // - Upload placetime + processed description + embedding
        // - Initiate similarity search
        // - Wait for potential matches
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
