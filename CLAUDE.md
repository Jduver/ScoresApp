# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ScoresApp is a SwiftUI-based iOS application for browsing and managing musical scores. The app displays scores grouped by composer, with search functionality, sorting options, and the ability to add/delete scores.

## Developer Information

**Lead Developer**: Julio César Fernández Muñoz
**Expertise**: Extensive experience in Apple development environments, specializing in Swift and all Apple development frameworks, with particular focus on SwiftUI as the foundation for all developments.

## Workflow Requirements

**CRITICAL**: All code proposals and implementations MUST be consensuated and validated by Julio before being applied to the project. Never implement changes without explicit approval.

**FILE CREATION**: When creating new files, ALWAYS provide the complete file path so Julio can manually add them to the Xcode project. Files created outside Xcode are not automatically added to the project and will cause reference errors until manually added.

## Development Environment

- **Xcode Version**: Xcode 26
- **SDK**: iOS 26.1 (released November 2025)
- **Minimum Deployment Target**: iOS 17.5
- **Deployment Strategy**: Leverage iOS 26 features with appropriate fallbacks for older versions. Use `if #available(iOS 26, *)` checks to provide the best functionality on iOS 26 while maintaining compatibility with iOS 17.5+.

## Swift & API Standards

### Modern Swift Requirements

This project uses **Swift 6** with **strict concurrency** enabled. All code must comply with strict concurrency checking.

### Required Modern APIs

- **Asynchronous code**: Use `async/await` exclusively for asynchronous operations
- **Regular expressions**: Use Swift 5.7+ native `Regex` type, never legacy regex implementations
- **String formatting**: Use modern string interpolation, never C-style format strings (`%`)
- **Concurrency**: Use Swift structured concurrency (`Task`, `async/await`), never legacy patterns

### Prohibited Legacy APIs

**NEVER** use the following deprecated or legacy APIs:
- `DispatchQueue` and Grand Central Dispatch (GCD) patterns
- String format constructors with `%` (C-style formatting)
- Objective-C or C-based Swift APIs when modern Swift alternatives exist
- Pre-Swift 5.7 regular expression implementations
- Any APIs marked as deprecated by Apple

### When Uncertain

**DO NOT** invent or guess how an API works. When encountering unfamiliar APIs or uncertainty about implementation:

1. Consult official Apple documentation at developer.apple.com
2. Reference trusted sources like Swift Evolution proposals or Apple's sample code
3. Ask for clarification before implementing
4. Verify that the API is available in the target iOS versions (17.5 - 26.1)

Always prioritize the most modern implementation available in iOS 26.1, while ensuring iOS 17.5 compatibility with appropriate availability checks.

## Building and Running

### Build the project
```bash
xcodebuild -scheme ScoresApp -configuration Debug build
```

### Run in simulator
Open the project in Xcode and press Cmd+R, or use:
```bash
xcodebuild -scheme ScoresApp -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 15' build
```

### Clean build
```bash
xcodebuild -scheme ScoresApp clean
```

## Architecture

### MVVM Pattern
The app follows the Model-View-ViewModel (MVVM) architecture:

- **Models**: `Score` and `Composer` structs (ScoresApp/Models/Score.swift)
- **ViewModels**: `ScoresVM` (ScoresApp/ViewModel/ScoresVM.swift) - manages state, filtering, sorting, and deletion logic
- **Views**: SwiftUI views organized in ScoresApp/ directory and Components/ subdirectory

### Data Layer (Repository Pattern)
The data layer uses a protocol-based repository pattern for loading and saving JSON data:

- **`JSONLoader` protocol**: Generic JSON loading/saving functionality (ScoresApp/Repository/JSONLoader.swift)
- **`DataRepository` protocol**: Extends JSONLoader with score-specific operations (ScoresApp/Repository/DataRepository.swift)
- **`Repository` struct**: Production implementation that loads from scoresdata.json (ScoresApp/Repository/Repository.swift)
- **`RepositoryTest` struct**: Test implementation for previews that loads from scoresdatatest.json

The repository pattern allows easy swapping between real and test data sources via dependency injection in ScoresVM's initializer.

### View Organization

**Main Views**:
- `ScoresSectionView`: Primary view displaying scores grouped by composer in sections with navigation, search, and sorting (currently used as root view in ScoresApp/ScoresSectionView.swift:14)
- `ContentView`: Alternative flat list view (not currently used but available)
- `AddScoreView`: Modal sheet for adding new scores (currently a placeholder at ScoresApp/AddScoreView.swift)
- `ScoreDetailView`: Detail view shown when tapping a score row

**Reusable Components** (ScoresApp/Components/):
- `ScoreRow` and `ScoreRow2`: List item views for displaying scores
- `CloseButton`: Reusable close button for modal sheets
- `ComposerHeader`: Section header component
- `InsertButton`: Custom insert button component

### Key ViewModel Features

**ScoresVM** (ScoresApp/ViewModel/ScoresVM.swift) provides:
- `scores`: Main score collection loaded from repository
- `scoresFiltered`: Filtered scores based on search text
- `composers`: Computed property that groups scores by composer, applies search filtering, and sorts based on the `orden` setting
- `scoresByComposer`: Alternative grouping using Dictionary grouping
- `orden`: Sorting state (none, ascending, descending)
- `search`: Search text binding
- `delete(indexset:)`: Direct deletion by index
- `deleteRow(composer:indexset:)`: Deletion with confirmation alert
- `deletePendingScore()`: Confirms pending deletion after alert

The ViewModel uses `@Published` properties for reactive UI updates and handles all business logic including filtering, grouping, and deletion.

### View State Management

Views use:
- `@ObservedObject` to observe ScoresVM
- `@State` for local UI state (sheet presentation, search visibility, detents)
- `.searchable()` modifier for integrated search UI
- `.sheet()` for modal presentations with custom detents
- `.navigationDestination(for: Score.self)` for type-safe navigation

## Data Format

Scores are loaded from `ScoresApp/Resources/scoresdata.json`. Each score has:
- `id`: Unique integer identifier
- `title`: Score title
- `composer`: Composer name (used for grouping)
- `year`: Year of composition
- `length`: Duration in minutes
- `cover`: Image asset name
- `tracks`: Array of track names

## Development Notes

### Preview Support
All views include `#Preview` macros that use `RepositoryTest` to load test data without affecting production JSON files.

### Dependency Injection
ScoresVM accepts a `DataRepository` in its initializer (defaults to `Repository()`). For previews and testing, inject `RepositoryTest()` instead.

### Multiple List Implementations
ScoresSectionView contains four different list implementations (list1, list2, list3, list4) demonstrating various SwiftUI list and scroll view approaches. Currently `list2` is active, which uses `List` with sections and `NavigationLink`.

### Sorting Options
The `Ordenacion` enum defines sorting modes:
- `.none`: Sort by ID (original order)
- `.ascended`: Alphabetical by title (A-Z)
- `.descended`: Reverse alphabetical (Z-A)

Sorting is applied per-composer in the `composers` computed property.