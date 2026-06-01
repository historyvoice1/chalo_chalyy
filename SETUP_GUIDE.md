# Chalo Chaly - Setup Guide

## Prerequisites

Before you begin, ensure you have the following installed:

### Required Software
- **Flutter**: Version 3.41.9 or higher
- **Dart**: Version 3.11.5 or higher
- **Android SDK**: For Android development
- **Git**: For version control

### Optional Software
- **Xcode**: For iOS development (macOS only)
- **Android Studio**: For Android emulator and development
- **VS Code**: Recommended code editor

## Installation Steps

### 1. Install Flutter

#### Windows
1. Download Flutter from [flutter.dev](https://flutter.dev/docs/get-started/install/windows)
2. Extract the zip file to a location (e.g., `C:\flutter`)
3. Add Flutter to your PATH:
   - Open Environment Variables
   - Add `C:\flutter\bin` to PATH
4. Run `flutter doctor` to verify installation

#### macOS
```bash
# Using Homebrew
brew install flutter

# Or download from flutter.dev and add to PATH
export PATH="$PATH:~/flutter/bin"
```

#### Linux
```bash
# Download and extract
cd ~/development
tar xf ~/Downloads/flutter_linux_*.tar.xz

# Add to PATH
export PATH="$PATH:~/development/flutter/bin"
```

### 2. Verify Installation

```bash
flutter --version
dart --version
flutter doctor
```

### 3. Clone the Project

```bash
git clone <repository-url>
cd chalo_chaly
```

### 4. Get Dependencies

```bash
flutter pub get
```

### 5. Run the App

#### On Android Emulator
```bash
# Start emulator first
flutter emulators --launch <emulator-name>

# Run the app
flutter run
```

#### On Physical Device
```bash
# Enable USB debugging on your device
# Connect device via USB
flutter run
```

#### On iOS Simulator (macOS only)
```bash
# Start simulator
open -a Simulator

# Run the app
flutter run
```

## Project Setup

### 1. Database Setup
The database is automatically created on first run:
- Database file: `chalo_chaly.db`
- Location: Device's app data directory
- Tables created automatically by `DatabaseHelper`

### 2. Assets Setup
The following asset directories are configured:
- `assets/images/` - App images
- `assets/animations/` - Lottie animations
- `assets/icons/` - Custom icons
- `assets/fonts/` - Custom fonts (Poppins)

### 3. Configuration Files

#### pubspec.yaml
All dependencies are already configured. To update:
```bash
flutter pub upgrade
```

#### Constants
Edit `lib/constants/app_constants.dart` to modify:
- API base URL
- Database configuration
- Validation rules
- Cache duration

## Development Setup

### 1. Code Editor Setup

#### VS Code
1. Install Flutter extension
2. Install Dart extension
3. Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart"
    }
  ]
}
```

#### Android Studio
1. Install Flutter plugin
2. Install Dart plugin
3. Create new Flutter project or open existing

### 2. Emulator Setup

#### Android Emulator
```bash
# List available emulators
flutter emulators

# Create new emulator
flutter emulators --create --name <name>

# Launch emulator
flutter emulators --launch <name>
```

#### iOS Simulator (macOS)
```bash
# List available simulators
xcrun simctl list devices

# Launch simulator
open -a Simulator
```

### 3. Device Setup

#### Android Device
1. Enable Developer Mode:
   - Go to Settings → About Phone
   - Tap Build Number 7 times
2. Enable USB Debugging:
   - Go to Settings → Developer Options
   - Enable USB Debugging
3. Connect via USB
4. Run `flutter devices` to verify

#### iOS Device
1. Connect via USB
2. Trust the computer
3. Run `flutter devices` to verify

## Running the App

### Development Mode
```bash
flutter run
```

### Release Mode
```bash
flutter run --release
```

### Profile Mode (Performance testing)
```bash
flutter run --profile
```

## Building the App

### Android APK
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APKs by ABI
flutter build apk --split-per-abi --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS App
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Testing

### Run All Tests
```bash
flutter test
```

### Run Specific Test
```bash
flutter test test/services/auth_service_test.dart
```

### Generate Coverage Report
```bash
flutter test --coverage
```

## Debugging

### Enable Debug Logging
```bash
flutter run -v
```

### Use DevTools
```bash
flutter pub global activate devtools
devtools
```

### Hot Reload
- Press `r` in terminal while app is running
- Or use IDE shortcut

### Hot Restart
- Press `R` in terminal while app is running

## Troubleshooting

### Issue: Flutter not found
**Solution**: Add Flutter to PATH
```bash
export PATH="$PATH:~/flutter/bin"
```

### Issue: Android SDK not found
**Solution**: Set ANDROID_HOME
```bash
export ANDROID_HOME=~/Android/Sdk
export PATH="$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools"
```

### Issue: Gradle build fails
**Solution**: Clean and rebuild
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: Database locked error
**Solution**: 
1. Close the app
2. Clear app data
3. Reinstall the app

### Issue: Port already in use
**Solution**: Use different port
```bash
flutter run -d <device-id> --observatory-port=9999
```

## Environment Variables

Create a `.env` file in the project root (optional):
```
API_BASE_URL=https://api.chalochaly.com
DATABASE_NAME=chalo_chaly.db
DEBUG_MODE=false
```

## IDE Configuration

### VS Code settings.json
```json
{
  "dart.flutterSdkPath": "/path/to/flutter",
  "dart.enableSdkFormatter": true,
  "editor.formatOnSave": true,
  "[dart]": {
    "editor.defaultFormatter": "Dart-Code.dart-code",
    "editor.formatOnSave": true
  }
}
```

### Android Studio
1. File → Settings → Languages & Frameworks → Dart
2. Set Dart SDK path
3. Enable "Enable Dart support"

## Performance Optimization

### Enable Profiling
```bash
flutter run --profile
```

### Check Performance
1. Open DevTools
2. Go to Performance tab
3. Record and analyze

### Memory Profiling
1. Open DevTools
2. Go to Memory tab
3. Take snapshots and compare

## Continuous Integration

### GitHub Actions Example
```yaml
name: Flutter CI

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v1
      - run: flutter pub get
      - run: flutter test
      - run: flutter build apk --release
```

## Deployment Checklist

- [ ] Update version in `pubspec.yaml`
- [ ] Update `CHANGELOG.md`
- [ ] Run all tests
- [ ] Build release APK/AAB
- [ ] Test on multiple devices
- [ ] Update documentation
- [ ] Create git tag
- [ ] Upload to Play Store/App Store

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Flutter Packages](https://pub.dev)
- [Material Design](https://material.io/design)
- [SQLite Documentation](https://www.sqlite.org/docs.html)

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review Flutter documentation
3. Check GitHub issues
4. Contact the development team

---

**Last Updated**: June 1, 2026
**Version**: 1.0.0
