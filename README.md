# Rick and Morty Location Explorer

A Flutter application that allows users to explore locations from the Rick and Morty universe. Browse through various locations, view details, and discover characters associated with each location.

## Features

- Browse a paginated list of locations from the Rick and Morty API
- View detailed information about each location
- See characters that appear in each location
- Offline caching for improved performance
- Responsive design for mobile and web platforms

## Architecture

This application follows a clean architecture pattern with separation of concerns across multiple layers:

### Project Structure

```
lib/
├── main.dart                 # Application entry point
└── src/
    ├── app.dart              # Main app widget and routing
    ├── core/                 # Core utilities and constants
    │   └── async_status.dart # Async operation status management
    ├── data/                 # Data layer - API and caching
    │   ├── rick_and_morty_api.dart    # API client for Rick and Morty API
    │   ├── location_repository.dart   # Repository for location data
    │   └── location_cache.dart        # Local caching implementation
    ├── features/             # Feature-specific code
    │   └── locations/        # Location feature
    │       ├── location_list_screen.dart     # List screen UI
    │       ├── location_list_controller.dart # List screen logic
    │       ├── location_detail_screen.dart   # Detail screen UI
    │       └── location_detail_controller.dart # Detail screen logic
    ├── models/               # Data models
    │   ├── location.dart     # Location model
    │   ├── location_page.dart # Paginated location response
    │   └── character.dart    # Character model
    └── shared/               # Shared UI components
        ├── loading_state.dart # Loading state widget
        ├── error_state.dart   # Error state widget
        └── empty_state.dart   # Empty state widget
```

### Architecture Layers

1. **Presentation Layer** (`features/`)
   - Contains UI screens and their corresponding controllers
   - Controllers manage state and business logic for each screen
   - Uses Flutter's state management for reactive UI updates

2. **Data Layer** (`data/`)
   - Repository pattern for data access abstraction
   - API client for external data fetching
   - Local caching for offline support and performance

3. **Domain Layer** (`models/`)
   - Pure data models representing API responses
   - No business logic, just data structures

4. **Shared Layer** (`shared/`)
   - Reusable UI components for common states
   - Consistent error handling and loading indicators

5. **Core Layer** (`core/`)
   - Application-wide utilities and constants
   - Async operation status management

### Data Flow

1. User interacts with UI (screens in `features/`)
2. Controllers handle user actions and manage state
3. Controllers call repositories in the data layer
4. Repositories coordinate between API calls and local cache
5. Data flows back through the layers to update the UI

### State Management

The app uses a simple controller-based state management approach:
- Each screen has a corresponding controller
- Controllers extend `ChangeNotifier` for reactive updates
- UI listens to controller changes and rebuilds accordingly

### Caching Strategy

- Location data is cached locally using shared preferences
- Cache is checked before making API calls
- Improves performance and provides offline functionality

## Installation

### Prerequisites

- Flutter SDK (version 3.0 or higher)
- Dart SDK (comes with Flutter)
- Android Studio or VS Code with Flutter extensions

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/valentineRutto/RickandMortyLocationExplorer.git
   cd RickandMortyLocationExplorer
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
- Ensure Android SDK is installed
- Create an Android Virtual Device or connect a physical device

#### iOS (macOS only)
- Ensure Xcode is installed
- Run on iOS Simulator or physical device

#### Web
- Run `flutter run -d chrome` for web deployment

## Testing

Run the test suite:

```bash
flutter test
```

Current tests cover:
- Location cache functionality
- Location list screen behavior

## Building for Production

### Android APK
```bash
flutter build apk --release
```

### iOS (macOS only)
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## API Reference

This app uses the [Rick and Morty API](https://rickandmortyapi.com/):
- Locations endpoint: `https://rickandmortyapi.com/api/location`
- Characters endpoint: `https://rickandmortyapi.com/api/character`

