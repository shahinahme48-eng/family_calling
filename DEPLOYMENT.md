# Family Calling App - Deployment Guide

## Web Deployment

### Prerequisites
- Flutter SDK
- Firebase project configured
- npm or similar package manager

### Build for Web
```bash
flutter build web --release
```

### Deploy to Firebase Hosting
1. Install Firebase CLI:
```bash
npm install -g firebase-tools
```

2. Login to Firebase:
```bash
firebase login
```

3. Initialize Firebase hosting:
```bash
firebase init hosting
```

4. Deploy:
```bash
firebase deploy
```

## Android Deployment

### Prerequisites
- Android SDK
- Keystore file for signing
- Google Play Developer account

### Build APK
```bash
flutter build apk --release
```

### Build App Bundle
```bash
flutter build appbundle --release
```

### Sign APK
Key is already configured in `android/key.properties`

### Upload to Google Play
1. Go to Google Play Console
2. Create new app
3. Upload `.aab` file to internal testing, alpha, beta, or production

## iOS Deployment

### Prerequisites
- macOS or Mac with Xcode
- Apple Developer account
- iOS certificates and provisioning profiles

### Build iOS App
```bash
flutter build ios --release
```

### Archive and Upload
1. Open in Xcode:
```bash
open ios/Runner.xcworkspace
```

2. Select "Product" → "Archive"
3. Sign in with Apple Developer account
4. Upload to App Store

## Environment Setup

### Required Environment Variables
```
FIREBASE_API_KEY=AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo
FIREBASE_PROJECT_ID=earnest-math-480508-i1
FIREBASE_MESSAGING_SENDER_ID=718765159352
```

## Firebase Setup for Production

1. Enable these services in Firebase Console:
   - Authentication (Phone number)
   - Realtime Database
   - Cloud Storage
   - Cloud Messaging

2. Set Database Rules:
```json
{
  "rules": {
    "users": {
      "$uid": {
        ".read": "$uid === auth.uid || root.child('users').child($uid).child('privacy').val() === 'public'",
        ".write": "$uid === auth.uid"
      }
    },
    "chats": {
      "$chatId": {
        ".read": "root.child('chats').child($chatId).child('members').hasChild(auth.uid)",
        ".write": "root.child('chats').child($chatId).child('members').hasChild(auth.uid)"
      }
    }
  }
}
```

## CI/CD Pipeline

### GitHub Actions Example
Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build web --release
      - uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: '${{ secrets.GITHUB_TOKEN }}'
          firebaseServiceAccount: '${{ secrets.FIREBASE_SERVICE_ACCOUNT }}'
          channelId: live
          projectId: earnest-math-480508-i1
```

## Version Management

Current version: 1.0.0+1

Update in `pubspec.yaml`:
```yaml
version: 1.0.1+2
```

## Security Checklist

- [ ] Firebase Security Rules configured
- [ ] API keys restricted to specific domains
- [ ] Phone number validation enabled
- [ ] Rate limiting enabled on authentication
- [ ] Sensitive data encrypted
- [ ] User data privacy policy visible
- [ ] GDPR compliance configured

## Post-Deployment Testing

1. Test phone authentication flow
2. Test messaging in real-time
3. Test video calls
4. Test push notifications
5. Test file uploads and downloads
6. Monitor Firebase logs
7. Check app performance metrics
