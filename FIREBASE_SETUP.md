# Firebase Setup Guide (Flutter)

This project is already wired to use:
- Firebase Authentication (email/password + forgot password)
- Cloud Firestore (per-user profile storage)

## 1) Install required tools

1. Install Firebase CLI:
   - npm install -g firebase-tools
2. Log in:
   - firebase login
3. Install FlutterFire CLI:
   - dart pub global activate flutterfire_cli

If Dart global bin is not in PATH, add it:
- Windows path usually: C:\Users\<YourUser>\AppData\Local\Pub\Cache\bin

## 2) Create Firebase project

1. Open Firebase Console: https://console.firebase.google.com
2. Click Create project.
3. Enable these products:
   - Authentication -> Sign-in method -> Email/Password -> Enable
   - Cloud Firestore -> Create database -> Start in production mode

## 3) Configure Flutter app with Firebase

From project root, run:

flutterfire configure

Select your Firebase project and platforms (Android, iOS, Web if needed).
This creates `lib/firebase_options.dart` and platform config files.

## 4) Platform essentials

### Android
- Ensure package name in Firebase app matches Android applicationId in `android/app/build.gradle.kts`.
- `google-services.json` should be in `android/app/`.

### iOS
- `GoogleService-Info.plist` should be added in Runner target.

### Web (if used)
- Web options are added to `lib/firebase_options.dart` by FlutterFire.

## 5) Firestore data model used by this app

Collection: `users`

Document ID: Firebase Auth UID

Fields:
- email: string
- displayName: string
- createdAt: timestamp
- updatedAt: timestamp
- lastLoginAt: timestamp
- studyStreak: number
- totalSubjects: number

This ensures each user's data is stored separately by UID.

## 6) Recommended Firestore security rules

Use these rules in Firestore Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, create, update: if request.auth != null && request.auth.uid == userId;
      allow delete: if false;

         match /subjects/{subjectId} {
            allow read, create, update, delete: if request.auth != null && request.auth.uid == userId;
         }

         match /tasks/{taskId} {
            allow read, create, update, delete: if request.auth != null && request.auth.uid == userId;
         }

         match /study_plans/{planId} {
            allow read, create, update, delete: if request.auth != null && request.auth.uid == userId;
         }
    }
  }
}
```

## 7) Forgot password flow

In app login screen:
- Enter email
- Tap Forgot password?
- Firebase sends reset link to that email

## 8) Run the app

1. flutter pub get
2. flutter run

If you see Firebase initialization error, verify `flutterfire configure` completed and generated files exist.

## 9) Firestore indexes and test seed data

This repository now includes:
- `firestore.indexes.json`
- `seed/seed_data.json`
- `scripts/seed_firestore.mjs`
- `SEED_TESTING.md`

Deploy indexes + rules:

```
firebase deploy --only firestore:indexes,firestore:rules
```

For importing/exporting seed data, follow `SEED_TESTING.md`.
