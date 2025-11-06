# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**cnxn** (pronounced "connection") is an iOS application designed to facilitate mutual interest-based connections between people who meet in person. The app allows users to express interest in connecting with someone they've met without the risk of rejection - connections only form when both parties indicate mutual interest.

### Core Concept

The application addresses situations where asking for contact information feels awkward or risky (dating scenarios, parent meetups, professional networking). Users capture the time/place of an encounter and describe the interaction. If both parties submit matching descriptions, a connection is established. If only one party indicates interest, the other person remains unaware.

### Current Implementation Stage

This is an early-stage project with a basic SwiftUI scaffold. The initial implementation focuses on:
1. Capturing user's location and time ("placetime")
2. Processing natural language descriptions of encounters using on-device Foundation Models
3. Converting descriptions to embeddings and streamlined text
4. Submitting data to AWS backend for similarity matching (scoped by placetime)

## Project Structure

- `cnxn/` - Main application source directory
  - `cnxnApp.swift` - App entry point using SwiftUI App lifecycle
  - `ContentView.swift` - Root view (currently placeholder "Hello, world!")
  - `Assets.xcassets/` - Asset catalog for colors, icons, and images
- `cnxn.xcodeproj/` - Xcode project configuration
- `cnxn.md` - Detailed product requirements and implementation roadmap

## Build & Development

### Building and Running

This is a standard Xcode project. Open and build using:

```bash
# Open in Xcode
open cnxn.xcodeproj

# Build from command line (requires xcodebuild)
xcodebuild -project cnxn.xcodeproj -scheme cnxn -configuration Debug build

# Run on simulator (after opening in Xcode, use Cmd+R or Product > Run)
```

### Target Configuration

- **Bundle ID**: `com.mathlete.cnxn`
- **Deployment Target**: iOS 26.0 (Note: This is an unusually high version; typical iOS versions are ~17-18 as of 2024-2025)
- **Swift Version**: 5.0
- **Supported Devices**: iPhone and iPad (Universal)
- **Swift Concurrency**: Enabled with MainActor isolation by default

### Development Features

- SwiftUI Previews enabled - use `#Preview` macros for rapid UI iteration
- String catalog generation enabled for localization support
- Asset symbol generation enabled - access assets type-safely in code

## Technical Architecture

### Planned Technology Stack

Based on the product requirements in `cnxn.md`, the application will utilize:

1. **Location Services**: CoreLocation for capturing user's current location
2. **On-Device ML**: Apple Foundation Models for processing natural language descriptions of encounters
3. **Text Processing**: Convert user descriptions to both streamlined text and embeddings
4. **Backend**: AWS infrastructure for:
   - Storing placetime + processed descriptions
   - Similarity search scoped by location/time proximity
   - Matching algorithm to identify mutual connections

### Initial MVP View

The first implementation milestone is a single view containing:
- A button to capture current placetime (location + timestamp)
- Text input field (text or voice dictation) for describing the encounter
- Submit button to send data to backend
- Display area showing captured placetime and processed description (for testing)

## Future Considerations

- Android version planned after iOS implementation
- Need to implement location permissions (Info.plist entries required)
- Privacy considerations for storing location and personal descriptions
- Matching algorithm design (similarity thresholds, time/distance windows)
- Connection notification and verification flow
- User authentication and profile management
