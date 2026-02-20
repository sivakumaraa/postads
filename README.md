# PostAds - Flutter Classified Ads App

A comprehensive classified ads application built with Flutter, featuring offline capabilities and PostgreSQL database integration.

## Features

### Core Functionality
- **Browse Ads**: View classified ads with images, descriptions, and pricing
- **Search & Filter**: Advanced search with category and price filtering
- **Create Ads**: Post new advertisements with multiple images
- **Ad Details**: Detailed view with contact options
- **Category Management**: Organized ad categories
- **User Management**: User profiles and authentication

### Offline Capabilities
- **SQLite Database**: Local storage for offline access
- **Sync Queue**: Automatic synchronization when online
- **Offline Mode**: Full functionality without internet connection
- **Data Persistence**: Local data storage and retrieval

### Technical Features
- **State Management**: BLoC pattern for predictable state
- **Database**: PostgreSQL for backend, SQLite for offline
- **Image Handling**: Multiple image upload with caching
- **Material Design**: Modern UI following Material 3 guidelines
- **Responsive Design**: Works on phones and tablets

## Project Structure

```
lib/
├── bloc/                  # BLoC state management
│   └── ad_bloc.dart      # Ad-related state management
├── models/               # Data models
│   ├── ad_model.dart     # Ad data model
│   ├── category_model.dart # Category data model
│   └── user_model.dart   # User data model
├── repositories/         # Data access layer
│   ├── ad_repository.dart # Ad data operations
│   └── category_repository.dart # Category data operations
├── services/            # Core services
│   └── database_service.dart # Database management
├── screens/            # UI screens
│   ├── home_screen.dart # Main home screen
│   ├── ad_details_screen.dart # Ad details view
│   ├── create_ad_screen.dart # Create new ad
│   ├── search_screen.dart # Search and filter
│   └── splash_screen.dart # App splash screen
├── widgets/            # Reusable UI components
│   ├── ad_card.dart    # Ad display card
│   └── category_filter.dart # Category filter widget
└── main.dart          # App entry point
```

## Database Schema

### PostgreSQL Tables
- **users**: User accounts and profiles
- **categories**: Ad categories with hierarchy
- **ads**: Main advertisements table
- **ad_views**: View tracking
- **user_favorites**: User favorites
- **messages**: User messaging system
- **sync_status**: Offline sync tracking

### SQLite Tables
- Mirrors PostgreSQL schema for offline storage
- **sync_queue**: Tracks changes for synchronization

## Setup Instructions

### Prerequisites
- Flutter SDK (>=3.10.4)
- PostgreSQL database
- Dart SDK

### Database Setup
1. Create PostgreSQL database
2. Run the provided schema:
   ```sql
   \i database_schema.sql
   ```

### App Configuration
1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Generate JSON serialization code:
   ```bash
   flutter pub run build_runner build
   ```

4. Configure database connection in `database_service.dart`:
   ```dart
   await _databaseService.connectToPostgreSQL(
     host: 'your_host',
     port: 5432,
     database: 'your_database',
     username: 'your_username',
     password: 'your_password',
   );
   ```

5. Run the app:
   ```bash
   flutter run
   ```

## Key Components

### Database Service
- Manages both SQLite and PostgreSQL connections
- Handles offline/online synchronization
- Provides unified API for data operations

### BLoC Pattern
- Separates business logic from UI
- Reactive state management
- Testable and maintainable code

### Offline-First Architecture
- Full functionality without internet
- Automatic sync when connection restored
- Conflict resolution strategies

## Usage

### Creating Ads
1. Tap the floating action button (+)
2. Fill in ad details (title, description, price)
3. Select category and location
4. Add images (optional)
5. Submit to create

### Searching
1. Tap search icon in app bar
2. Enter search terms
3. Apply filters (category, price range)
4. View results

### Offline Mode
- All features work offline
- Changes are queued for sync
- Automatic synchronization when online

## Development

### Adding New Features
1. Create/update models in `models/`
2. Add repository methods
3. Implement BLoC events and states
4. Build UI components
5. Update database schema if needed

### Testing
```bash
flutter test
```

### Building
```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## Dependencies

### Core
- `flutter`: UI framework
- `sqflite`: SQLite database
- `postgres`: PostgreSQL client
- `flutter_bloc`: State management
- `provider`: Dependency injection

### UI & Utilities
- `cached_network_image`: Image caching
- `image_picker`: Image selection
- `go_router`: Navigation
- `connectivity_plus`: Network status
- `shared_preferences`: Local preferences

### Code Generation
- `json_annotation`: JSON serialization
- `json_serializable`: Code generation
- `build_runner`: Build tool

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Add tests
5. Submit pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on the GitHub repository.
