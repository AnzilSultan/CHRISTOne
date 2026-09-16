// Helpers shared by the seed data modules and the seed runners.
//
// Seed data modules export plain JavaScript objects. Date values must be JS
// `Date` instances (the runners convert them to Firestore timestamps), and
// every document must carry a stable `id` so re-running a seed updates the
// same documents instead of creating duplicates.

const DAY_MS = 24 * 60 * 60 * 1000;

/** A Date `days` from now at the given local hour (default 09:00). */
function daysFromNow(days, hour = 9, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + days);
  d.setHours(hour, minute, 0, 0);
  return d;
}

/** Midnight today. */
function today() {
  const d = new Date();
  d.setHours(0, 0, 0, 0);
  return d;
}

/** Monday 00:00 of the current week. */
function startOfWeek(date = new Date()) {
  const d = new Date(date);
  d.setHours(0, 0, 0, 0);
  const diff = (d.getDay() + 6) % 7; // Monday = 0
  return new Date(d.getTime() - diff * DAY_MS);
}

/** Lower-case, dash-separated key for cross-vendor item comparison. */
function slug(text) {
  return String(text)
    .toLowerCase()
    .replace(/&/g, ' and ')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

/** Validates that every document in every collection has a non-empty string id. */
function validateSeed(collections) {
  const problems = [];
  for (const [name, docs] of Object.entries(collections)) {
    if (!Array.isArray(docs)) {
      problems.push(`${name}: expected an array of documents`);
      continue;
    }
    const seen = new Set();
    docs.forEach((doc, index) => {
      if (!doc || typeof doc.id !== 'string' || !doc.id.trim()) {
        problems.push(`${name}[${index}]: missing string id`);
        return;
      }
      if (seen.has(doc.id)) problems.push(`${name}: duplicate id "${doc.id}"`);
      seen.add(doc.id);
    });
  }
  return problems;
}

module.exports = { DAY_MS, daysFromNow, today, startOfWeek, slug, validateSeed };
