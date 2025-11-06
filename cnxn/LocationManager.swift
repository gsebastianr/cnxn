//
//  LocationManager.swift
//  cnxn
//
//  Created by Claude Code on 11/4/25.
//

import Foundation
import CoreLocation
import Combine

@MainActor
class LocationManager: NSObject, ObservableObject {
    @Published var location: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var error: LocationError?

    private let locationManager = CLLocationManager()

    override init() {
        self.authorizationStatus = locationManager.authorizationStatus
        super.init()

        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest

        print("📍 LocationManager initialized with status: \(authorizationStatus.description)")
    }

    func requestPermission() {
        print("📍 Requesting location permission")
        locationManager.requestWhenInUseAuthorization()
    }

    private var shouldCaptureAfterAuth = false

    func captureCurrentLocation() {
        error = nil
        print("📍 captureCurrentLocation called, current status: \(authorizationStatus.description)")

        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            print("📍 Permission already granted, requesting location")
            locationManager.requestLocation()
        case .notDetermined:
            print("📍 Permission not determined, requesting permission")
            shouldCaptureAfterAuth = true
            requestPermission()
        case .denied, .restricted:
            print("📍 Permission denied or restricted")
            error = .permissionDenied
        @unknown default:
            print("📍 Unknown authorization status")
            error = .unknown
        }
    }

    enum LocationError: LocalizedError {
        case permissionDenied
        case locationUnavailable
        case unknown

        var errorDescription: String? {
            switch self {
            case .permissionDenied:
                return "Location permission is required to capture where you met someone."
            case .locationUnavailable:
                return "Unable to determine your current location. Please try again."
            case .unknown:
                return "An unknown error occurred while accessing your location."
            }
        }
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            let oldStatus = authorizationStatus
            authorizationStatus = manager.authorizationStatus
            print("📍 Authorization changed from \(oldStatus.description) to \(authorizationStatus.description)")

            // Automatically capture location if permission was just granted
            if shouldCaptureAfterAuth && (authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways) {
                print("📍 Permission granted! Automatically requesting location")
                shouldCaptureAfterAuth = false
                locationManager.requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard let location = locations.last else {
                print("📍 ❌ No location in locations array")
                return
            }
            print("📍 ✅ Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude)")
            self.location = location
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            print("📍 ❌ Location error: \(error.localizedDescription)")
            if let clError = error as? CLError {
                print("📍 CLError code: \(clError.code.rawValue)")
                switch clError.code {
                case .denied:
                    self.error = .permissionDenied
                default:
                    self.error = .locationUnavailable
                }
            } else {
                self.error = .unknown
            }
        }
    }
}

extension CLAuthorizationStatus {
    var description: String {
        switch self {
        case .notDetermined: return "notDetermined"
        case .restricted: return "restricted"
        case .denied: return "denied"
        case .authorizedAlways: return "authorizedAlways"
        case .authorizedWhenInUse: return "authorizedWhenInUse"
        @unknown default: return "unknown"
        }
    }
}
