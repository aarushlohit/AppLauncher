# Aarush App Store

A premium, lightweight personal app distribution platform built with Flutter. Download and install your applications directly via APK links.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## ✨ Features

- 🎨 **Premium Modern UI** - Minimalist design with smooth animations
- 🌗 **Dark & Light Mode** - Full theme support with orange accent
- 👤 **Personalized Experience** - First-launch name entry with local storage
- 📱 **App Discovery** - Clean card-based app listings
- ⬇️ **APK Download** - Direct APK download with progress tracking
- 📲 **Auto-Install** - Automatic APK installation with permission handling
- 🔐 **Permission Management** - Smart permission requests and guidance
- 📶 **Network Aware** - Internet connectivity checking

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── app_model.dart           # App data model
├── screens/
│   ├── welcome_screen.dart      # First-launch welcome
│   ├── home_screen.dart         # Main app list
│   └── app_details_screen.dart  # App details & download
├── services/
│   ├── download_service.dart    # APK download logic
│   ├── permission_service.dart  # Permission handling
│   └── storage_service.dart     # Local storage
├── theme/
│   ├── theme.dart               # Light & dark themes
│   └── theme_provider.dart      # Theme state management
└── widgets/
    ├── app_card.dart            # App listing card
    ├── download_progress.dart   # Download UI components
    └── search_bar.dart          # Custom search bar
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.3.0 or higher)
- Android Studio / VS Code
- Android SDK (API 21+)

### Installation

1. **Clone the repository**
   ```bash
   cd /path/to/aarushappstore
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📦 Building APK

### Debug Build
```bash
flutter build apk --debug
```

### Release Build
```bash
flutter build apk --release
```

### Split APKs (Smaller Size)
```bash
flutter build apk --split-per-abi
```

The APK files will be generated at:
- `build/app/outputs/flutter-apk/app-release.apk`
- Or split APKs: `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, `app-x86_64-release.apk`

## 🔧 Configuration

### Adding New Apps

Edit `lib/models/app_model.dart` and add new apps in the `AppRepository.getAllApps()` method:

```dart
static List<AppModel> getAllApps() {
  return [
    AppModel.zairok(),
    // Add more apps here
    AppModel(
      id: 'new_app',
      name: 'New App',
      description: 'App description...',
      shortDescription: 'Short description',
      version: '1.0.0',
      developer: 'Developer Name',
      size: '10 MB',
      iconPath: 'assets/icons/new_app.png',
      downloadUrl: 'https://example.com/app.apk',
      screenshots: [],
      category: 'Utilities',
    ),
  ];
}
```

### Customizing Theme

Edit `lib/theme/theme.dart` to customize colors:

```dart
static const Color primaryOrange = Color(0xFFFF6A00);
static const Color lightOrange = Color(0xFFFF8C33);
static const Color darkOrange = Color(0xFFE55A00);
```

## 📋 Android Permissions

The app requires the following permissions (already configured):

| Permission | Purpose |
|------------|---------|
| `INTERNET` | Download APK files |
| `WRITE_EXTERNAL_STORAGE` | Save APK to device |
| `REQUEST_INSTALL_PACKAGES` | Install APKs |
| `ACCESS_NETWORK_STATE` | Check connectivity |

## 🔮 Future Roadmap

- [ ] App categories
- [ ] Update notifications
- [ ] Auto-update system
- [ ] Push notifications
- [ ] App screenshots from network
- [ ] User ratings & reviews
- [ ] Multiple download sources

## 🛠️ Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Provider
- **HTTP Client**: Dio
- **Local Storage**: SharedPreferences
- **Permissions**: permission_handler
- **File Handling**: path_provider, open_filex
- **Connectivity**: connectivity_plus

## 📱 Supported Platforms

- ✅ Android (API 21+)
- ⬜ iOS (requires signing configuration)
- ⬜ Web (limited functionality)

## 👨‍💻 Developer

**Aarush Lohit**

---

Made with ❤️ using Flutter
