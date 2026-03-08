# GramSahayak Setup Guide

Complete step-by-step guide to set up the GramSahayak application.

## 1. Supabase Backend Setup

### Create Supabase Project
1. Go to https://supabase.com and create account
2. Create new project
3. Note down:
   - Project URL
   - Anon/Public Key
   - Service Role Key (for admin operations)

### Database Setup

Run these SQL commands in Supabase SQL Editor:

```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('citizen', 'volunteer', 'officer', 'admin')),
  village TEXT,
  panchayat_id UUID,
  language TEXT DEFAULT 'ta',
  points INTEGER DEFAULT 0,
  badges TEXT[] DEFAULT '{}',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Panchayats table
CREATE TABLE panchayats (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  district TEXT NOT NULL,
  state TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Complaints table
CREATE TABLE complaints (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  citizen_id UUID REFERENCES users(id) ON DELETE CASCADE,
  category TEXT NOT NULL CHECK (category IN ('water', 'sanitation', 'health', 'roads', 'electricity', 'agriculture', 'other')),
  description TEXT NOT NULL,
  photos TEXT[] DEFAULT '{}',
  audio_url TEXT,
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  village TEXT NOT NULL,
  panchayat_id UUID REFERENCES panchayats(id),
  language TEXT NOT NULL,
  translated_description TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'verified', 'in_progress', 'resolved', 'escalated', 'disputed', 'rejected')),
  priority TEXT DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'critical')),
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
  resolution_photos TEXT[] DEFAULT '{}'
);

-- Action logs table
CREATE TABLE action_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  complaint_id UUID REFERENCES complaints(id) ON DELETE CASCADE,
  actor_id UUID REFERENCES users(id),
  actor_role TEXT NOT NULL,
  action_type TEXT NOT NULL,
  note TEXT,
  photo_url TEXT,
  timestamp TIMESTAMP DEFAULT NOW()
);

-- Village health index table
CREATE TABLE village_health_index (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  panchayat_id UUID REFERENCES panchayats(id) UNIQUE,
  score INTEGER CHECK (score BETWEEN 0 AND 100),
  resolution_rate DECIMAL(5,2),
  avg_resolution_days DECIMAL(5,2),
  sla_breach_pct DECIMAL(5,2),
  satisfaction_avg DECIMAL(3,2),
  calculated_at TIMESTAMP DEFAULT NOW()
);

-- Notifications table
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  complaint_id UUID REFERENCES complaints(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  sent_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_complaints_citizen ON complaints(citizen_id);
CREATE INDEX idx_complaints_officer ON complaints(assigned_officer_id);
CREATE INDEX idx_complaints_status ON complaints(status);
CREATE INDEX idx_complaints_panchayat ON complaints(panchayat_id);
CREATE INDEX idx_complaints_created ON complaints(created_at DESC);
CREATE INDEX idx_notifications_user ON notifications(user_id, is_read);

-- Row Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE complaints ENABLE ROW LEVEL SECURITY;
ALTER TABLE action_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Users can read their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid()::text = id::text);

-- Citizens can create complaints
CREATE POLICY "Citizens can create complaints" ON complaints
  FOR INSERT WITH CHECK (auth.uid()::text = citizen_id::text);

-- Users can view complaints they're involved in
CREATE POLICY "Users can view relevant complaints" ON complaints
  FOR SELECT USING (
    auth.uid()::text = citizen_id::text OR
    auth.uid()::text = assigned_officer_id::text OR
    auth.uid()::text = volunteer_id::text
  );

-- Officers can update assigned complaints
CREATE POLICY "Officers can update assigned complaints" ON complaints
  FOR UPDATE USING (auth.uid()::text = assigned_officer_id::text);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for complaints
CREATE TRIGGER update_complaints_updated_at BEFORE UPDATE ON complaints
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for users
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### Enable Realtime
1. Go to Database → Replication
2. Enable replication for: `complaints`, `notifications`, `action_logs`

### Storage Setup
1. Go to Storage
2. Create bucket: `complaint-photos`
3. Set policies:
```sql
-- Allow authenticated users to upload
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'complaint-photos');

-- Allow public read access
CREATE POLICY "Public can view photos"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'complaint-photos');
```

## 2. AWS Setup

### S3 Bucket for Audio Files
```bash
aws s3 mb s3://gramsahayak-audio
aws s3 mb s3://gramsahayak-transcripts
```

### IAM Role for Lambda
Create role with policies:
- AmazonTranscribeFullAccess
- TranslateFullAccess
- AmazonS3FullAccess
- CloudWatchLogsFullAccess

### Lambda Function: Transcribe
```javascript
// transcribe-audio/index.js
const AWS = require('aws-sdk');
const transcribe = new AWS.TranscribeService();
const s3 = new AWS.S3();

exports.handler = async (event) => {
  const { audioUrl, languageCode } = JSON.parse(event.body);
  const jobName = `transcribe-${Date.now()}`;
  
  const params = {
    TranscriptionJobName: jobName,
    LanguageCode: languageCode,
    Media: { MediaFileUri: audioUrl },
    OutputBucketName: 'gramsahayak-transcripts',
    Settings: {
      ShowSpeakerLabels: false,
      MaxSpeakerLabels: 1
    }
  };
  
  try {
    await transcribe.startTranscriptionJob(params).promise();
    
    // Poll for completion (simplified - use Step Functions in production)
    let status = 'IN_PROGRESS';
    let transcript = '';
    
    while (status === 'IN_PROGRESS') {
      await new Promise(resolve => setTimeout(resolve, 5000));
      const job = await transcribe.getTranscriptionJob({ 
        TranscriptionJobName: jobName 
      }).promise();
      status = job.TranscriptionJob.TranscriptionJobStatus;
      
      if (status === 'COMPLETED') {
        const transcriptUri = job.TranscriptionJob.Transcript.TranscriptFileUri;
        const response = await fetch(transcriptUri);
        const data = await response.json();
        transcript = data.results.transcripts[0].transcript;
      }
    }
    
    return {
      statusCode: 200,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ transcript })
    };
  } catch (error) {
    return {
      statusCode: 500,
      body: JSON.stringify({ error: error.message })
    };
  }
};
```

### Lambda Function: Translate
```javascript
// translate-text/index.js
const AWS = require('aws-sdk');
const translate = new AWS.Translate();

exports.handler = async (event) => {
  const { text, sourceLang, targetLang } = JSON.parse(event.body);
  
  const params = {
    Text: text,
    SourceLanguageCode: sourceLang,
    TargetLanguageCode: targetLang
  };
  
  try {
    const result = await translate.translateText(params).promise();
    return {
      statusCode: 200,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 
        translatedText: result.TranslatedText 
      })
    };
  } catch (error) {
    return {
      statusCode: 500,
      body: JSON.stringify({ error: error.message })
    };
  }
};
```

### Lambda Function: Route Complaint
```javascript
// route-complaint/index.js
const { createClient } = require('@supabase/supabase-js');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_KEY
);

exports.handler = async (event) => {
  const complaint = JSON.parse(event.body);
  
  // Determine priority based on category and keywords
  let priority = 'medium';
  const urgentKeywords = ['emergency', 'urgent', 'critical', 'immediate'];
  if (urgentKeywords.some(kw => complaint.description.toLowerCase().includes(kw))) {
    priority = 'high';
  }
  
  // Find appropriate officer based on category and location
  const { data: officers } = await supabase
    .from('users')
    .select('*')
    .eq('role', 'officer')
    .eq('village', complaint.village)
    .limit(1);
  
  const assignedOfficer = officers?.[0];
  
  // Calculate SLA deadline
  const slaHours = {
    water: 72,
    sanitation: 72,
    health: 48,
    roads: 168,
    electricity: 48,
    agriculture: 120,
    other: 120
  };
  
  const deadline = new Date();
  deadline.setHours(deadline.getHours() + slaHours[complaint.category]);
  
  return {
    statusCode: 200,
    body: JSON.stringify({
      priority,
      assignedOfficerId: assignedOfficer?.id,
      slaDeadline: deadline.toISOString()
    })
  };
};
```

### API Gateway Setup
1. Create REST API
2. Create resources:
   - `/transcribe` → POST → Lambda: transcribe-audio
   - `/translate` → POST → Lambda: translate-text
   - `/route-complaint` → POST → Lambda: route-complaint
3. Enable CORS
4. Deploy to stage: `prod`
5. Note API Gateway URL

### Step Functions Workflow
```json
{
  "Comment": "Complaint Processing Workflow",
  "StartAt": "RouteComplaint",
  "States": {
    "RouteComplaint": {
      "Type": "Task",
      "Resource": "arn:aws:lambda:REGION:ACCOUNT:function:route-complaint",
      "Next": "WaitForSLA80"
    },
    "WaitForSLA80": {
      "Type": "Wait",
      "SecondsPath": "$.sla80Seconds",
      "Next": "SendSLAWarning"
    },
    "SendSLAWarning": {
      "Type": "Task",
      "Resource": "arn:aws:sns:REGION:ACCOUNT:gramsahayak-notifications",
      "Next": "WaitForSLA100"
    },
    "WaitForSLA100": {
      "Type": "Wait",
      "SecondsPath": "$.sla100Seconds",
      "Next": "EscalateComplaint"
    },
    "EscalateComplaint": {
      "Type": "Task",
      "Resource": "arn:aws:lambda:REGION:ACCOUNT:function:escalate-complaint",
      "End": true
    }
  }
}
```

## 3. Firebase Setup

### Create Firebase Project
1. Go to https://console.firebase.google.com
2. Create new project
3. Add Android app:
   - Package name: `com.gramsahayak.gram_sahayak`
   - Download `google-services.json`
   - Place in `android/app/`
4. Add iOS app:
   - Bundle ID: `com.gramsahayak.gramSahayak`
   - Download `GoogleService-Info.plist`
   - Place in `ios/Runner/`

### Enable Cloud Messaging
1. Go to Project Settings → Cloud Messaging
2. Note Server Key
3. Configure in Supabase Edge Function for sending notifications

## 4. Flutter App Configuration

Update `lib/core/constants/app_constants.dart`:
```dart
class AppConstants {
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_ANON_KEY';
  static const String awsApiGatewayUrl = 'https://YOUR_API_ID.execute-api.REGION.amazonaws.com/prod';
}
```

## 5. Run Code Generation
```bash
cd gram_sahayak
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## 6. Test the App
```bash
flutter run
```

## Troubleshooting

### Supabase Connection Issues
- Verify URL and keys
- Check network connectivity
- Review RLS policies

### AWS Lambda Errors
- Check CloudWatch logs
- Verify IAM permissions
- Test with sample payloads

### Firebase Notifications Not Working
- Verify google-services.json placement
- Check Firebase console for errors
- Test with Firebase Console test message

## Production Checklist
- [ ] Enable Supabase RLS on all tables
- [ ] Set up AWS CloudWatch alarms
- [ ] Configure backup strategy
- [ ] Set up monitoring (Sentry, Firebase Crashlytics)
- [ ] Enable rate limiting on API Gateway
- [ ] Configure CDN for static assets
- [ ] Set up CI/CD pipeline
- [ ] Perform security audit
- [ ] Load testing
- [ ] Prepare rollback plan
