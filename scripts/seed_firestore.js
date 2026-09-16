// Firestore Seed Data for CHRISTOne
// Run this from a Node.js script or paste into Firebase Console > Extensions
//
// Usage with Firebase Admin SDK:
//   node scripts/seed_firestore.js
//
// Or manually paste the JSON objects into Firestore Console.

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function seed() {
  console.log('🌱 Seeding CHRISTOne Firestore...\n');

  // ═══════════════════════════════════════════
  // MEALS
  // ═══════════════════════════════════════════
  const meals = [
    {
      name: 'Masala Dosa',
      description: 'Crispy rice and lentil crepe stuffed with spiced potato filling. Served with sambar and coconut chutney.',
      vendorName: 'South Express Canteen',
      vendorLocation: 'Main Campus Block 1',
      price: 60,
      discountedPrice: 45,
      category: 'breakfast',
      tags: ['veg', 'south-indian', 'popular'],
      imageUrl: null,
      rating: 4.5,
      ratingCount: 128,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Chicken Biryani',
      description: 'Fragrant basmati rice layered with tender chicken pieces, slow-cooked with aromatic spices.',
      vendorName: 'Royal Kitchen',
      vendorLocation: 'Food Court Block 3',
      price: 150,
      discountedPrice: null,
      category: 'lunch',
      tags: ['non-veg', 'north-indian', 'bestseller'],
      imageUrl: null,
      rating: 4.7,
      ratingCount: 245,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Paneer Butter Masala + Roti',
      description: 'Rich and creamy paneer curry with freshly made butter roti. Comfort food at its best.',
      vendorName: 'Royal Kitchen',
      vendorLocation: 'Food Court Block 3',
      price: 120,
      discountedPrice: 99,
      category: 'lunch',
      tags: ['veg', 'north-indian', 'combo'],
      imageUrl: null,
      rating: 4.3,
      ratingCount: 89,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Cold Coffee',
      description: 'Chilled coffee blended with milk and a scoop of vanilla ice cream.',
      vendorName: 'Brew House',
      vendorLocation: 'Library Basement',
      price: 80,
      discountedPrice: null,
      category: 'beverage',
      tags: ['veg', 'refreshing'],
      imageUrl: null,
      rating: 4.1,
      ratingCount: 67,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Veg Sandwich',
      description: 'Grilled sandwich with fresh vegetables, cheese, and mint chutney.',
      vendorName: 'Quick Bites',
      vendorLocation: 'Main Campus Gate',
      price: 50,
      discountedPrice: 35,
      category: 'snack',
      tags: ['veg', 'quick', 'budget-friendly'],
      imageUrl: null,
      rating: 3.9,
      ratingCount: 53,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Fried Rice + Manchurian',
      description: 'Indo-Chinese combo with vegetable fried rice and crispy gobi manchurian.',
      vendorName: 'Dragon Bowl',
      vendorLocation: 'Food Court Block 3',
      price: 110,
      discountedPrice: 89,
      category: 'dinner',
      tags: ['veg', 'indo-chinese', 'combo'],
      imageUrl: null,
      rating: 4.0,
      ratingCount: 71,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Idli Vada Combo',
      description: 'Soft steamed idlis with crispy medu vada. Served with sambar and three chutneys.',
      vendorName: 'South Express Canteen',
      vendorLocation: 'Main Campus Block 1',
      price: 45,
      discountedPrice: null,
      category: 'breakfast',
      tags: ['veg', 'south-indian', 'healthy'],
      imageUrl: null,
      rating: 4.2,
      ratingCount: 95,
      isAvailable: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      name: 'Fresh Fruit Juice',
      description: 'Seasonal fresh fruit juice with no added sugar.',
      vendorName: 'Juice Junction',
      vendorLocation: 'Sports Complex',
      price: 60,
      discountedPrice: null,
      category: 'beverage',
      tags: ['veg', 'healthy', 'no-sugar'],
      imageUrl: null,
      rating: 4.4,
      ratingCount: 42,
      isAvailable: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
  ];

  console.log('📦 Seeding meals...');
  for (const meal of meals) {
    await db.collection('meals').add(meal);
  }
  console.log(`  ✅ ${meals.length} meals added\n`);

  // ═══════════════════════════════════════════
  // PROJECTS
  // ═══════════════════════════════════════════
  const projects = [
    {
      title: 'AI-Powered Campus Navigation',
      description: 'Build an indoor navigation system using BLE beacons and ML pathfinding for the CHRIST University campus. Looking for Flutter developers and ML engineers.',
      creatorId: 'seed-user-001',
      creatorName: 'Rahul Sharma',
      category: 'technical',
      requiredSkills: ['Flutter', 'Machine Learning', 'BLE', 'Firebase'],
      teamSize: 5,
      currentMembers: 2,
      startDate: admin.firestore.Timestamp.fromDate(new Date('2026-08-01')),
      endDate: admin.firestore.Timestamp.fromDate(new Date('2026-12-15')),
      status: 'open',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      title: 'CHRIST University Yearbook 2026',
      description: 'Design and compile the annual yearbook. Need designers, writers, and photographers to capture campus memories.',
      creatorId: 'seed-user-002',
      creatorName: 'Priya Menon',
      category: 'cultural',
      requiredSkills: ['Graphic Design', 'Photography', 'Writing', 'Adobe Suite'],
      teamSize: 8,
      currentMembers: 5,
      startDate: admin.firestore.Timestamp.fromDate(new Date('2026-07-15')),
      endDate: admin.firestore.Timestamp.fromDate(new Date('2026-11-30')),
      status: 'inProgress',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      title: 'Sustainability Audit Dashboard',
      description: 'Create a web dashboard to track the campus carbon footprint, energy usage, and recycling metrics. Data science + web dev project.',
      creatorId: 'seed-user-003',
      creatorName: 'Ananya Reddy',
      category: 'academic',
      requiredSkills: ['React', 'Python', 'Data Analysis', 'D3.js'],
      teamSize: 4,
      currentMembers: 1,
      startDate: admin.firestore.Timestamp.fromDate(new Date('2026-08-15')),
      endDate: null,
      status: 'open',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
  ];

  console.log('📦 Seeding projects...');
  for (const project of projects) {
    await db.collection('projects').add(project);
  }
  console.log(`  ✅ ${projects.length} projects added\n`);

  // ═══════════════════════════════════════════
  // EVENTS
  // ═══════════════════════════════════════════
  const events = [
    {
      title: 'Flutter Forward Workshop',
      description: 'Hands-on workshop on Flutter 3.x features, Riverpod state management, and Firebase integration. Bring your laptop!',
      organizer: 'Google Developer Student Club',
      category: 'workshop',
      eventDate: admin.firestore.Timestamp.fromDate(new Date('2026-08-10T10:00:00')),
      time: '10:00 AM - 4:00 PM',
      venue: 'Auditorium Block 5',
      maxParticipants: 100,
      currentParticipants: 42,
      entryFee: 0,
      isRegistrationOpen: true,
      imageUrl: null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      title: 'Inter-Department Hackathon',
      description: '24-hour hackathon with themes around sustainability, fintech, and edtech. Form teams of 3-4 and build something amazing!',
      organizer: 'Department of Computer Science',
      category: 'hackathon',
      eventDate: admin.firestore.Timestamp.fromDate(new Date('2026-09-05T09:00:00')),
      time: '9:00 AM (Sep 5) - 9:00 AM (Sep 6)',
      venue: 'Innovation Lab Block 2',
      maxParticipants: 200,
      currentParticipants: 78,
      entryFee: 200,
      isRegistrationOpen: true,
      imageUrl: null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    {
      title: 'Annual Cultural Fest - Blossoms',
      description: 'Three days of music, dance, drama, and art. Featuring performances, competitions, and food stalls.',
      organizer: 'Student Council',
      category: 'cultural',
      eventDate: admin.firestore.Timestamp.fromDate(new Date('2026-10-15T09:00:00')),
      time: 'Oct 15-17, 9:00 AM onwards',
      venue: 'Central Grounds',
      maxParticipants: null,
      currentParticipants: 0,
      entryFee: 0,
      isRegistrationOpen: false,
      imageUrl: null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    },
  ];

  console.log('📦 Seeding events...');
  for (const event of events) {
    await db.collection('events').add(event);
  }
  console.log(`  ✅ ${events.length} events added\n`);

  console.log('🎉 Seeding complete!');
  console.log('   8 meals, 3 projects, 3 events');
  process.exit(0);
}

seed().catch((err) => {
  console.error('❌ Seed failed:', err);
  process.exit(1);
});
