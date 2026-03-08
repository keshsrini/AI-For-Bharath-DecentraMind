# GramSahayak - Quick Start Guide

Get the app running in 5 minutes for development/testing.

## Prerequisites
- Flutter 3.0+ installed
- Android Studio or Xcode
- Git

## Quick Setup (Development Mode)

### 1. Install Dependencies
```bash
cd gram_sahayak
flutter pub get
```

### 2. Generate Required Files
```bash
# Generate Hive adapters and injection config
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Configure Backend (Temporary - for testing)

For quick testing, update `lib/core/constants/app_constants.dart` with placeholder values:

```dart
class AppConstants {
  // Use demo Supabase instance (replace with your own)
  static const String supabaseUrl = 'https://demo.supabase.co';
  static const String supabaseAnonKey = 'demo-key';
  static const String awsApiGatewayUrl = 'https://demo-api.com';
  
  // ... rest of the file
}
```

### 4. Run the App
```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For specific device
flutter devices  # List devices
flutter run -d <device-id>
```

## Test User Roles

The app has 4 user roles. To test each:

### Citizen Role (Default)
1. Launch app
2. Enter any 10-digit phone number starting with 6-9
3. Click "Send OTP"
4. Enter any 6-digit OTP (mock auth)
5. You'll see Citizen dashboard

### Testing Other Roles
Modify the mock user in `lib/features/auth/presentation/bloc/auth_bloc.dart`:

```dart
// In _onVerifyOTP method, change role:
final user = UserEntity(
  id: 'user_123',
  phone: event.phoneNumber,
  name: 'Test User',
  role: 'volunteer',  // Change to: volunteer, officer, or admin
  language: 'ta',
  createdAt: DateTime.now(),
);
```

## Key Features to Test

### Citizen Features
- ✅ View Village Health Index
- ✅ Submit complaint (category selection)
- ✅ Add photos to complaint
- ✅ View complaint list with status
- ✅ View profile with badges
- ✅ Change language

### Volunteer Features
- ✅ View nearby complaints map
- ✅ Verification queue
- ✅ Performance dashboard

### Officer Features
- ✅ Dashboard with SLA tracking
- ✅ Complaint heatmap
- ✅ Action panel for complaints

### Admin Features
- ✅ System overview
- ✅ Analytics charts
- ✅ Manage officers
- ✅ System settings

## Development Tips

### Hot Reload
Press `r` in terminal while app is running to hot reload changes.

### Debug Mode
The app runs in debug mode by default with:
- Debug banner
- Performance overlay (press `P` in terminal)
- Widget inspector (press `I` in terminal)

### View Logs
```bash
# Android
adb logcat | grep flutter

# iOS
open Console.app and filter by device
```

### Common Issues

#### 1. Build Runner Errors
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

#### 2. Gradle Build Failed (Android)
```bash
cd android
./gradlew clean
cd ..
flutter run
```

#### 3. CocoaPods Issues (iOS)
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

#### 4. Asset Not Found
Make sure `pubspec.yaml` has:
```yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/translations/
```

## Next Steps

Once basic testing works:

1. **Set up Supabase** - Follow `SETUP_GUIDE.md` section 1
2. **Configure AWS** - Follow `SETUP_GUIDE.md` section 2
3. **Add Firebase** - Follow `SETUP_GUIDE.md` section 3
4. **Implement real auth** - Replace mock OTP with Supabase Auth
5. **Add real data** - Connect to Supabase database
6. **Test offline mode** - Enable airplane mode and test

## File Structure Overview

```
lib/
├── core/                      # Shared code
│   ├── constants/            # Colors, enums, constants
│   ├── network/              # API clients
│   └── utils/                # Helpers, validators
├── features/
│   ├── auth/                 # Login, OTP
│   ├── citizen/              # Citizen role screens
│   ├── volunteer/            # Volunteer role screens
│   ├── officer/              # Officer role screens
│   ├── admin/                # Admin role screens
│   └── complaint/            # Complaint management
└── main.dart                 # App entry point
```

## Useful Commands

```bash
# Check Flutter setup
flutter doctor

# List connected devices
flutter devices

# Run with specific device
flutter run -d <device-id>

# Build APK
flutter build apk

# Run tests
flutter test

# Format code
flutter format .

# Analyze code
flutter analyze

# Clean build
flutter clean

# Update dependencies
flutter pub upgrade
```

## Support

- Check `README.md` for full documentation
- Check `SETUP_GUIDE.md` for production setup
- Open issue on GitHub for bugs

## Demo Credentials

For testing without backend:
- Phone: Any 10-digit number (6-9 prefix)
- OTP: Any 6 digits
- Role: Modify in auth_bloc.dart

Happy coding! 🚀
