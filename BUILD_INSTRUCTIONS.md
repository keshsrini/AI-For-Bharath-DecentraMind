# GramSahayak - Build Instructions

Complete guide to build and deploy the GramSahayak application.

## Prerequisites

### Required Software
- Flutter SDK 3.0+ ([Install Guide](https://docs.flutter.dev/get-started/install))
- Dart 3.0+
- Android Studio (for Android builds)
- Xcode 14+ (for iOS builds, macOS only)
- Git

### Verify Installation
```bash
flutter doctor -v
```

Ensure all checkmarks are green for your target platform.

---

## Development Build

### 1. Clone and Setup
```bash
# Clone repository
git clone <repository-url>
cd gram_sahayak

# Install dependencies
flutter pub get

# Generate code (Hive adapters, injection config)
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2. Run on Device/Emulator
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run with hot reload enabled (default)
flutter run

# Run in debug mode with verbose logging
flutter run -v
```

### 3. Development Tips
```bash
# Hot reload (while app is running)
Press 'r' in terminal

# Hot restart (while app is running)
Press 'R' in terminal

# Open DevTools
Press 'w' in terminal

# Toggle performance overlay
Press 'P' in terminal

# Toggle widget inspector
Press 'I' in terminal
```

---

## Android Build

### Debug Build (APK)
```bash
# Build debug APK
flutter build apk --debug

# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Release Build (APK)
```bash
# Build release APK
flutter build apk --release

# Build split APKs per ABI (smaller size)
flutter build apk --split-per-abi --release

# Output: build/app/outputs/flutter-apk/
# - app-armeabi-v7a-release.apk
# - app-arm64-v8a-release.apk
# - app-x86_64-release.apk
```

### Release Build (App Bundle for Play Store)
```bash
# Build Android App Bundle
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

### Signing Configuration

Create `android/key.properties`:
```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=<your-key-alias>
storeFile=<path-to-keystore-file>
```

Update `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### Generate Keystore
```bash
keytool -genkey -v -keystore ~/gram-sahayak-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias gram-sahayak
```

---

## iOS Build

### Prerequisites
- macOS with Xcode 14+
- Apple Developer Account
- CocoaPods installed

### Setup
```bash
# Install CocoaPods dependencies
cd ios
pod install
cd ..
```

### Debug Build
```bash
# Run on iOS simulator
flutter run -d "iPhone 15 Pro"

# Build iOS app (debug)
flutter build ios --debug
```

### Release Build
```bash
# Build iOS app (release)
flutter build ios --release

# Build IPA for distribution
flutter build ipa --release

# Output: build/ios/ipa/gram_sahayak.ipa
```

### Code Signing

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to Signing & Capabilities
4. Select your Team
5. Xcode will automatically manage provisioning profiles

### TestFlight Deployment
```bash
# Build IPA
flutter build ipa --release

# Upload to App Store Connect
# Use Xcode → Window → Organizer → Distribute App
# Or use Transporter app
```

---

## Web Build

### Development Server
```bash
# Run web server
flutter run -d chrome

# Run with specific port
flutter run -d chrome --web-port=8080
```

### Production Build
```bash
# Build for web
flutter build web --release

# Output: build/web/

# Deploy to hosting (example: Firebase Hosting)
firebase deploy --only hosting
```

### Web Configuration
Update `web/index.html` with:
- Google Maps API key
- Firebase configuration
- Meta tags for SEO

---

## Build Variants

### Flavor-based Builds (Dev/Staging/Prod)

Create `lib/main_dev.dart`:
```dart
import 'package:flutter/material.dart';
import 'main.dart' as app;

void main() {
  // Set environment to dev
  app.main();
}
```

Build commands:
```bash
# Development
flutter run --flavor dev -t lib/main_dev.dart

# Staging
flutter run --flavor staging -t lib/main_staging.dart

# Production
flutter run --flavor prod -t lib/main_prod.dart
```

---

## Build Optimization

### Reduce APK Size
```bash
# Enable code shrinking
flutter build apk --release --shrink

# Split per ABI
flutter build apk --split-per-abi --release

# Analyze APK size
flutter build apk --analyze-size
```

### Obfuscation (Security)
```bash
# Build with obfuscation
flutter build apk --obfuscate --split-debug-info=build/app/outputs/symbols

# Build iOS with obfuscation
flutter build ios --obfuscate --split-debug-info=build/ios/symbols
```

### Performance Profiling
```bash
# Build with performance profiling
flutter build apk --profile

# Run with performance overlay
flutter run --profile
```

---

## CI/CD Pipeline

### GitHub Actions Example

Create `.github/workflows/build.yml`:
```yaml
name: Build and Test

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.4'
      - run: flutter pub get
      - run: flutter pub run build_runner build --delete-conflicting-outputs
      - run: flutter test
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v3
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/app-release.apk

  build-ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.4'
      - run: flutter pub get
      - run: flutter pub run build_runner build --delete-conflicting-outputs
      - run: flutter test
      - run: flutter build ios --release --no-codesign
```

---

## Testing Before Release

### Pre-Release Checklist
- [ ] All tests passing (`flutter test`)
- [ ] No analyzer warnings (`flutter analyze`)
- [ ] Code formatted (`flutter format .`)
- [ ] App runs on physical devices (Android & iOS)
- [ ] Offline mode tested
- [ ] All user roles tested
- [ ] Performance acceptable on low-end devices
- [ ] No memory leaks
- [ ] Crash-free for 24 hours
- [ ] Backend integration working
- [ ] Push notifications working
- [ ] All translations complete

### Testing Commands
```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html

# Run integration tests
flutter test integration_test/

# Analyze code
flutter analyze

# Format code
flutter format .

# Check for outdated packages
flutter pub outdated
```

---

## Deployment

### Google Play Store

1. **Prepare Store Listing**
   - App name, description, screenshots
   - Privacy policy URL
   - Content rating questionnaire

2. **Build App Bundle**
   ```bash
   flutter build appbundle --release
   ```

3. **Upload to Play Console**
   - Go to https://play.google.com/console
   - Create new release
   - Upload AAB file
   - Fill release notes
   - Submit for review

4. **Release Tracks**
   - Internal testing (immediate)
   - Closed testing (alpha/beta)
   - Open testing
   - Production

### Apple App Store

1. **Prepare App Store Connect**
   - Create app record
   - Fill app information
   - Upload screenshots
   - Set pricing

2. **Build IPA**
   ```bash
   flutter build ipa --release
   ```

3. **Upload via Xcode**
   - Open Xcode Organizer
   - Select archive
   - Click "Distribute App"
   - Choose "App Store Connect"
   - Upload

4. **Submit for Review**
   - Complete all required fields
   - Submit for review
   - Wait for approval (1-3 days)

---

## Troubleshooting

### Common Build Issues

**Issue**: Gradle build failed
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

**Issue**: CocoaPods issues (iOS)
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter build ios
```

**Issue**: Build runner conflicts
```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

**Issue**: Out of memory during build
```bash
# Increase Gradle memory (android/gradle.properties)
org.gradle.jvmargs=-Xmx4096m
```

---

## Build Artifacts

### Android
- **Debug APK**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Release APK**: `build/app/outputs/flutter-apk/app-release.apk`
- **App Bundle**: `build/app/outputs/bundle/release/app-release.aab`

### iOS
- **Debug IPA**: `build/ios/iphoneos/Runner.app`
- **Release IPA**: `build/ios/ipa/gram_sahayak.ipa`

### Web
- **Build output**: `build/web/`

---

## Version Management

### Update Version
Edit `pubspec.yaml`:
```yaml
version: 1.0.0+1  # version+buildNumber
```

### Version Naming Convention
- **Major.Minor.Patch+BuildNumber**
- Example: `1.2.3+45`
  - Major: 1 (breaking changes)
  - Minor: 2 (new features)
  - Patch: 3 (bug fixes)
  - Build: 45 (incremental)

---

## Support

For build issues:
- Check Flutter documentation: https://docs.flutter.dev
- Check GitHub issues
- Contact development team

**Last Updated**: March 8, 2026
