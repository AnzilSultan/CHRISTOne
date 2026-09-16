// Aggregates every seed data module into one { collectionName: [docs] } map.
//
// Public catalogue only: vendors, meals, combos, offers, projects, events.
// No user data is ever seeded; every account starts with an empty ledger.

const { validateSeed } = require('./util');

function loadSeed() {
  const meals = require('./meals');
  const campus = require('./campus');

  const collections = {
    ...(meals.collections || {}),
    ...(campus.collections || {}),
  };

  const problems = validateSeed(collections);
  if (problems.length) {
    throw new Error(`Invalid seed data:\n  - ${problems.join('\n  - ')}`);
  }
  return collections;
}

module.exports = { loadSeed };
