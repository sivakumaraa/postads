# PostAds - Flutter Classified Ads App

A modern classified ads application built with Flutter featuring social login, smart matching, and INR currency support.

## Features

- **Social Login**: Google, Facebook, Apple authentication
- **Smart Matching**: Automatic ad matching based on category, location, price, and keywords
- **Search**: Full-text search across titles, descriptions, categories, and locations
- **INR Currency**: Indian Rupee currency support
- **Responsive Design**: Material 3 design with responsive layout
- **Profile Management**: User profiles with settings
- **Match Notifications**: Real-time match alerts when posting ads

## Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: StatefulWidget (built-in)
- **Currency**: INR (Indian Rupee)

## Getting Started

### Prerequisites

- Flutter SDK (^3.10.4)
- Dart SDK
- Chrome or Edge browser (for web)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/postads.git
cd postads/postads_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run -d chrome
```

### Building for Production

```bash
flutter build web --release
```

The build output will be in `build/web/` directory.

## Deployment

### Namecheap Hosting

1. Build the web app: `flutter build web --release`
2. Upload `build/web/` contents to your Namecheap hosting via File Manager

## Support

For support, email sivakumaraa@gmail.com or open an issue in the GitHub repository.

## Author

**Sivakumar AA**  
 sivakumaraa@gmail.com

## License

MIT License
