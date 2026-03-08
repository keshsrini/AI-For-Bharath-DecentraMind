# GramSahayak - AI-Powered Rural Grievance Management Platform

A comprehensive Flutter mobile application for managing rural grievances with AI-powered features, offline-first architecture, and multi-tier user roles.

## Features

### Four-Tier User System
- **Citizen**: Submit complaints via voice/photo/text, track status, rate resolutions
- **Volunteer**: Verify complaints on-field, earn reputation points
- **Officer**: Manage assigned complaints with SLA tracking, take actions
- **Admin**: System oversight, analytics, Village Health Index monitoring

### Core Capabilities
- 8 regional languages (Tamil, Malayalam, Hindi, Telugu, Kannada, Bengali, Marathi, English)
- Offline-first operation with automatic sync
- Voice transcription via AWS Transcribe
- Real-time translation via AWS Translate
- GPS-based complaint location
- SLA tracking with auto-escalation
- Village Health Index (0-100 score)
- Gamification with badges and points
- Push notifications via Firebase

## Architecture

### Clean Architecture Layers
```
lib/
├── core/                    # Shared utilities
│   ├── constants/          # App constants, colors, enums
│   ├── errors/             # Failure types
│   ├── network/            # Dio client, network info
│   ├── utils/              # Validators, injection
│   └── widgets/            # Shared UI components
├── features/               # Feature modules
│   ├── auth/              # Authentication
│   ├── complaint/         # Complaint management
│   ├── citizen/           # Citizen role
│   ├── volunteer/         # Volunteer role
│   ├── officer/           # Officer role
│   └── admin/             # Admin role
└── main.dart
```

### State Management
- **BLoC Pattern** (flutter_bloc) for all state management
- **Repository Pattern** for data access
- **Dependency Injection** via get_it + injectable

### Data Layer
- **Hive** for local storage (offline-first)
- **Supabase** for backend (auth, realtime, PostgreSQL)
- **AWS Lambda** for AI processing
- **AWS Step Functions** for workflow orchestration

## Setup Instructions

### Prerequisites
- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / Xcode
- Supabase account
- AWS account (for Lambda, Transcribe, Translate)
- Firebase project (for push notifications)

### Installation

1. **Clone and install dependencies**
```bash
cd gram_sahayak
flutter pub get
```

2. **Configure Supabase**
   - Create a Supabase project at https://supabase.com
   - Update `lib/core/constants/app_constants.dart`:
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

3. **Configure AWS**
   - Set up AWS Lambda functions for:
     - Transcribe (voice to text)
     - Translate (language translation)
     - Complaint routing
   - Update API Gateway URL in `app_constants.dart`:
```dart
static const String awsApiGatewayUrl = 'YOUR_AWS_API_GATEWAY_URL';
```

4. **Configure Firebase**
   - Create Firebase project
   - Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Enable Cloud Messaging

5. **Generate code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

6. **Run the app**
```bash
flutter run
```

## Database Schema (Supabase)

### Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('citizen', 'volunteer', 'officer', 'admin')),
  village TEXT,
  panchayat_id UUID,
  language TEXT DEFAULT 'ta',
  points INTEGER DEFAULT 0,
  badges TEXT[],
  created_at TIMESTAMP DEFAULT NOW()
);
```

### Complaints Table
```sql
CREATE TABLE complaints (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  citizen_id UUID REFERENCES users(id),
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  photos TEXT[],
  audio_url TEXT,
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  village TEXT NOT NULL,
  panchayat_id UUID NOT NULL,
  language TEXT NOT NULL,
  translated_description TEXT,
  status TEXT DEFAULT 'pending',
  priority TEXT DEFAULT 'medium',
  assigned_officer_id UUID REFERENCES users(id),
  volunteer_id UUID REFERENCES users(id),
  sla_deadline TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  resolved_at TIMESTAMP,
  upvote_count INTEGER DEFAULT 0,
  citizen_confirmed BOOLEAN,
  satisfaction_rating INTEGER CHECK (satisfaction_rating BETWEEN 1 AND 5),
  resolution_note TEXT,
  resolution_photos TEXT[]
);
```

### Action Logs Table
```sql
CREATE TABLE action_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  complaint_id UUID REFERENCES complaints(id),
  actor_id UUID REFERENCES users(id),
  actor_role TEXT NOT NULL,
  action_type TEXT NOT NULL,
  note TEXT,
  photo_url TEXT,
  timestamp TIMESTAMP DEFAULT NOW()
);
```

## AWS Lambda Functions

### 1. Transcribe Function (Node.js)
```javascript
const AWS = require('aws-sdk');
const transcribe = new AWS.TranscribeService();

exports.handler = async (event) => {
  const { audioUrl, languageCode } = JSON.parse(event.body);
  
  const params = {
    TranscriptionJobName: `job-${Date.now()}`,
    LanguageCode: languageCode,
    Media: { MediaFileUri: audioUrl },
    OutputBucketName: 'your-bucket'
  };
  
  await transcribe.startTranscriptionJob(params).promise();
  // Poll for completion and return transcript
};
```

### 2. Translate Function
```javascript
const AWS = require('aws-sdk');
const translate = new AWS.Translate();

exports.handler = async (event) => {
  const { text, sourceLang, targetLang } = JSON.parse(event.body);
  
  const params = {
    Text: text,
    SourceLanguageCode: sourceLang,
    TargetLanguageCode: targetLang
  };
  
  const result = await translate.translateText(params).promise();
  return { statusCode: 200, body: JSON.stringify(result) };
};
```

## Testing

### Run unit tests
```bash
flutter test
```

### Run integration tests
```bash
flutter test integration_test/
```

### Generate coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Build for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Configuration Checklist

- [ ] Supabase URL and keys configured
- [ ] AWS API Gateway URL configured
- [ ] Firebase project added (google-services.json / GoogleService-Info.plist)
- [ ] Database tables created in Supabase
- [ ] AWS Lambda functions deployed
- [ ] S3 bucket for photo storage configured
- [ ] SNS topics for notifications created
- [ ] Step Functions workflow defined
- [ ] Translation files completed for all 8 languages

## Key Dependencies

- `flutter_bloc`: State management
- `get_it` + `injectable`: Dependency injection
- `dio`: HTTP client
- `hive_flutter`: Local storage
- `supabase_flutter`: Backend
- `easy_localization`: Internationalization
- `google_maps_flutter`: Maps
- `geolocator`: Location services
- `image_picker`: Camera/gallery
- `firebase_messaging`: Push notifications
- `fl_chart`: Analytics charts

## Performance Targets

- App launch: < 2 seconds
- Screen load: < 2 seconds on 2G
- Image size: < 500KB per photo
- Offline operation: Full CRUD on complaints
- Battery: Efficient background sync

## Support

For issues and questions:
- Email: support@gramsahayak.com
- GitHub: https://github.com/gramsahayak/app

## License

Copyright © 2026 GramSahayak. All rights reserved.
