#!/usr/bin/env node

import fs from 'node:fs';
import path from 'node:path';
import admin from 'firebase-admin';

const mode = process.argv[2];
const filePathArg = process.argv[3] || 'seed/seed_data.json';
const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;

if (!serviceAccountPath) {
  console.error('Missing GOOGLE_APPLICATION_CREDENTIALS env var.');
  process.exit(1);
}

const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

const now = admin.firestore.FieldValue.serverTimestamp();

async function importSeed(filePathValue) {
  const absolute = path.resolve(filePathValue);
  const raw = fs.readFileSync(absolute, 'utf8');
  const json = JSON.parse(raw);

  for (const user of json.users || []) {
    const userRef = db.collection('users').doc(user.uid);
    await userRef.set(
      {
        ...user.profile,
        updatedAt: now,
        createdAt: now,
      },
      { merge: true },
    );

    for (const subject of user.subjects || []) {
      await userRef.collection('subjects').doc(subject.id).set({
        ...subject,
        createdAt: now,
        updatedAt: now,
      });
    }

    for (const task of user.tasks || []) {
      await userRef.collection('tasks').doc(task.id).set({
        ...task,
        createdAt: now,
        updatedAt: now,
      });
    }

    for (const plan of user.studyPlans || []) {
      await userRef.collection('study_plans').doc(plan.id).set({
        ...plan,
        generatedAt: now,
        updatedAt: now,
      });
    }
  }

  console.log('Seed import completed.');
}

async function exportSeed(filePathValue) {
  const usersSnap = await db.collection('users').get();
  const output = { users: [] };

  for (const userDoc of usersSnap.docs) {
    const userRef = db.collection('users').doc(userDoc.id);
    const [subjects, tasks, plans] = await Promise.all([
      userRef.collection('subjects').get(),
      userRef.collection('tasks').get(),
      userRef.collection('study_plans').get(),
    ]);

    output.users.push({
      uid: userDoc.id,
      profile: userDoc.data(),
      subjects: subjects.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
      tasks: tasks.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
      studyPlans: plans.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    });
  }

  const absolute = path.resolve(filePathValue);
  fs.mkdirSync(path.dirname(absolute), { recursive: true });
  fs.writeFileSync(absolute, JSON.stringify(output, null, 2), 'utf8');
  console.log(`Seed export completed: ${absolute}`);
}

if (mode === 'import') {
  importSeed(filePathArg).catch((err) => {
    console.error(err);
    process.exit(1);
  });
} else if (mode === 'export') {
  exportSeed(filePathArg).catch((err) => {
    console.error(err);
    process.exit(1);
  });
} else {
  console.log('Usage: node scripts/seed_firestore.mjs <import|export> [seed-json-path]');
  process.exit(1);
}
