#!/usr/bin/env node
// Idempotent Firestore seed using the Firebase Admin SDK.
//
// Usage (from the `scripts` folder):
//   npm install
//   node seed_firestore.js                  # uses ./serviceAccountKey.json
//   GOOGLE_APPLICATION_CREDENTIALS=... node seed_firestore.js
//   node seed_firestore.js --dry-run        # print what would be written
//
// Every document has a stable id and is written with { merge: true }, so the
// script can be run any number of times without creating duplicates. Only the
// public catalogue is seeded (vendors, meals, combos, offers, projects,
// events); user data is never touched.
//
// If you do not have a service account key, use `seed_with_firebase_cli.js`
// instead, which only needs `firebase login`.

const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');
const { loadSeed } = require('./seed');

const PROJECT_ID = 'christone-f675e';
const dryRun = process.argv.includes('--dry-run');

function initAdmin() {
  const keyPath = path.join(__dirname, 'serviceAccountKey.json');
  if (fs.existsSync(keyPath)) {
    admin.initializeApp({
      credential: admin.credential.cert(require(keyPath)),
      projectId: PROJECT_ID,
    });
    return 'serviceAccountKey.json';
  }
  if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    admin.initializeApp({ credential: admin.credential.applicationDefault(), projectId: PROJECT_ID });
    return 'GOOGLE_APPLICATION_CREDENTIALS';
  }
  throw new Error(
    'No credentials found. Place serviceAccountKey.json in scripts/ or set ' +
      'GOOGLE_APPLICATION_CREDENTIALS, or run seed_with_firebase_cli.js instead.',
  );
}

function toFirestoreValue(value) {
  if (value instanceof Date) return admin.firestore.Timestamp.fromDate(value);
  if (Array.isArray(value)) return value.map(toFirestoreValue);
  if (value && typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, toFirestoreValue(v)]));
  }
  return value;
}

async function seed() {
  const collections = loadSeed();
  const summary = Object.entries(collections).map(([name, docs]) => `${name}: ${docs.length}`);
  console.log(`Seed plan → ${summary.join(', ')}`);

  if (dryRun) {
    console.log('Dry run; nothing written.');
    return;
  }

  const credentialSource = initAdmin();
  console.log(`Using credentials from ${credentialSource}`);
  const db = admin.firestore();

  for (const [name, docs] of Object.entries(collections)) {
    let batch = db.batch();
    let inBatch = 0;
    for (const doc of docs) {
      const { id, ...fields } = doc;
      const data = {
        ...toFirestoreValue(fields),
        id,
        seededAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (!fields.createdAt) data.createdAt = admin.firestore.FieldValue.serverTimestamp();
      batch.set(db.collection(name).doc(id), data, { merge: true });
      inBatch += 1;
      if (inBatch === 400) {
        await batch.commit();
        batch = db.batch();
        inBatch = 0;
      }
    }
    if (inBatch > 0) await batch.commit();
    console.log(`  ✔ ${name}: ${docs.length} documents upserted`);
  }
  console.log('Seeding complete.');
}

seed()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('Seed failed:', err.message || err);
    process.exit(1);
  });
