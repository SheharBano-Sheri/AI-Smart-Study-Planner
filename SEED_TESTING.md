# Seed Data Import/Export For Testing

This project includes:
- Firestore indexes file: `firestore.indexes.json`
- Sample seed dataset: `seed/seed_data.json`
- Seed script: `scripts/seed_firestore.mjs`

## 1) Prerequisites

1. Install Node.js LTS
2. Create a Firebase service account key JSON and save locally
3. Set env var in PowerShell:

```
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\serviceAccount.json"
```

4. Install dependency once:

```
npm init -y
npm install firebase-admin
```

## 2) Import sample seed data

```
node scripts/seed_firestore.mjs import seed/seed_data.json
```

## 3) Export current Firestore data to seed file

```
node scripts/seed_firestore.mjs export seed/exported_seed.json
```

## 4) Deploy indexes and rules

```
firebase deploy --only firestore:indexes,firestore:rules
```
