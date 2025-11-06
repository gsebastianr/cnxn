//
//  ContentView.swift
//  cnxn
//
//  Created by Gopal Ramachandran on 11/4/25.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "link.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.tint)

                        Text("Capture a Connection")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Record where and when you met someone")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 32)

                    // Step 1: Capture Location
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Step 1: Capture Placetime", systemImage: "location.circle")
                            .font(.headline)

                        Button(action: {
                            viewModel.captureLocation()
                        }) {
                            HStack {
                                Image(systemName: viewModel.hasLocation ? "checkmark.circle.fill" : "location.fill")
                                Text(viewModel.hasLocation ? "Location Captured" : "Capture Current Location")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.hasLocation ? Color.green : Color.blue)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                        }

                        if let error = viewModel.locationManager.error {
                            Text(error.localizedDescription)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        if viewModel.hasLocation, let location = viewModel.locationManager.location {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Location: \(String(format: "%.6f, %.6f", location.coordinate.latitude, location.coordinate.longitude))")
                                Text("Time: \(Date().formatted(date: .abbreviated, time: .shortened))")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 2)

                    // Step 2: Describe the Encounter
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Step 2: Describe the Encounter", systemImage: "text.bubble")
                            .font(.headline)

                        TextField("Describe the encounter...", text: $viewModel.userDescription, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(5...10)
                            .disabled(!viewModel.hasLocation)

                        Text("Describe where you met, what happened, or any details that would help identify this specific encounter.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    .opacity(viewModel.hasLocation ? 1.0 : 0.5)

                    // Submit Button
                    Button(action: {
                        viewModel.submitDescription()
                    }) {
                        HStack {
                            if viewModel.isProcessing {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "paperplane.fill")
                                Text("Submit")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.canSubmit ? Color.blue : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }
                    .disabled(!viewModel.canSubmit)

                    // Results Display
                    if viewModel.showingResult, let capture = viewModel.capturedPlacetime {
                        VStack(alignment: .leading, spacing: 16) {
                            Label("Encounter Captured", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                                .foregroundStyle(.green)

                            VStack(alignment: .leading, spacing: 12) {
                                // Location & Time
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Placetime")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text("\(capture.formattedLocation)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(capture.formattedTimestamp)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Divider()

                                // Original Description
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Your Description")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text(capture.rawDescription)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Divider()

                                // Normalized Description (AI-processed)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("Normalized for Matching")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Image(systemName: "sparkles")
                                            .font(.caption)
                                            .foregroundStyle(.purple)
                                    }
                                    Text(capture.normalizedDescription ?? "Processing...")
                                        .font(.caption)
                                        .foregroundStyle(.purple)
                                        .padding(8)
                                        .background(Color.purple.opacity(0.1))
                                        .cornerRadius(8)
                                }

                                // Extracted Entities
                                if let entities = capture.formattedEntities {
                                    Divider()

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Key Elements Extracted")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Text(entities)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }

                            Button("Start New Capture") {
                                viewModel.reset()
                            }
                            .buttonStyle(.bordered)
                            .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                }
                .padding()
            }
            .navigationTitle("cnxn")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}
