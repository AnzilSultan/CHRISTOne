// Public dining catalogue for CHRIST University, Bengaluru: vendors, meals,
// combos and offers. Consumed by scripts/seed/index.js.
//
// Every document has a stable string id so re-seeding upserts in place.
// Dates are JS Date objects built with the util helpers, so offers are always
// valid relative to the day the seed runs. Client apps treat these
// collections as read-only.

const { daysFromNow, slug, today } = require('./util');

const createdAt = today();

// ── Vendors ─────────────────────────────────────────────────────────────────
const CENTRAL = 'Central Campus';
const BGR = 'Bannerghatta Road Campus';
const KENGERI = 'Kengeri Campus';

const vendors = [
  {
    id: 'vendor_central_canteen',
    name: 'Central Canteen',
    location: 'Block 1, Ground Floor',
    campus: CENTRAL,
    description: 'The main canteen on Hosur Road campus: thalis, rice bowls and quick snacks between classes.',
    openHours: '7:30 AM – 8:00 PM',
    isOpen: true,
    tags: ['canteen', 'thali', 'snacks', 'veg'],
    rating: 4.1,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_south_express',
    name: 'South Express',
    location: 'Near Birds Park',
    campus: CENTRAL,
    description: 'South Indian tiffin counter famous for crisp dosas, soft idlis and filter coffee.',
    openHours: '7:00 AM – 6:00 PM',
    isOpen: true,
    tags: ['south indian', 'breakfast', 'veg', 'coffee'],
    rating: 4.5,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_north_square',
    name: 'North Square Food Court',
    location: 'Block 4, Basement',
    campus: CENTRAL,
    description: 'North Indian curries, biryanis, wraps and Indo-Chinese with plenty of non-veg choices.',
    openHours: '11:00 AM – 9:00 PM',
    isOpen: true,
    tags: ['north indian', 'biryani', 'non-veg', 'chinese'],
    rating: 4.2,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_juice_junction',
    name: 'Juice Junction',
    location: 'Behind the Auditorium',
    campus: CENTRAL,
    description: 'Fresh juices, smoothies, fruit bowls and light bites for a quick, healthy break.',
    openHours: '8:00 AM – 7:00 PM',
    isOpen: true,
    tags: ['juice', 'healthy', 'snacks', 'veg'],
    rating: 4.4,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_bgr_food_court',
    name: 'BGR Food Court',
    location: 'Block A, Ground Floor',
    campus: BGR,
    description: 'Multi-cuisine food court on the Bannerghatta Road campus with veg and non-veg meals all day.',
    openHours: '8:00 AM – 8:30 PM',
    isOpen: true,
    tags: ['food court', 'thali', 'biryani', 'non-veg'],
    rating: 4.0,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_cafe_nine',
    name: 'Café Nine',
    location: 'Library Block',
    campus: BGR,
    description: 'Coffee, sandwiches and dessert corner next to the library for long study sessions.',
    openHours: '8:30 AM – 9:00 PM',
    isOpen: true,
    tags: ['cafe', 'coffee', 'sandwich', 'dessert'],
    rating: 4.3,
    imageUrl: null,
    createdAt,
  },
  {
    id: 'vendor_kengeri_canteen',
    name: 'Kengeri Canteen',
    location: 'Academic Block, Ground Floor',
    campus: KENGERI,
    description: 'Wallet-friendly canteen on the Kengeri campus serving homely South Indian meals.',
    openHours: '7:30 AM – 7:30 PM',
    isOpen: true,
    tags: ['canteen', 'south indian', 'budget', 'veg'],
    rating: 3.9,
    imageUrl: null,
    createdAt,
  },
];

const vendorById = Object.fromEntries(vendors.map((v) => [v.id, v]));

// ── Meals ───────────────────────────────────────────────────────────────────
// itemKey is the normalised slug of the base dish so the same dish at several
// vendors can be compared. Pass `itemKey` explicitly when the display name
// differs from the base dish.
function meal(vendorId, name, opts) {
  const vendor = vendorById[vendorId];
  if (!vendor) throw new Error(`Unknown vendor ${vendorId} for meal "${name}"`);
  const vendorSlug = vendorId.replace(/^vendor_/, '');
  const price = opts.price;
  return {
    id: `meal_${vendorSlug}_${slug(name).replace(/-/g, '_')}`,
    name,
    description: opts.description || '',
    itemKey: opts.itemKey || slug(name),
    vendorId,
    vendorName: vendor.name,
    vendorLocation: vendor.location,
    price,
    discountedPrice: opts.discountedPrice ?? null,
    offerLabel: opts.offerLabel ?? null,
    mealTypes: opts.mealTypes,
    isVeg: opts.isVeg ?? true,
    isJainFriendly: opts.jain ?? false,
    isHealthy: opts.healthy ?? false,
    isBudgetFriendly: opts.budget ?? price <= 50,
    tags: opts.tags || [],
    rating: opts.rating ?? 4.0,
    ratingCount: opts.ratingCount ?? 40,
    imageUrl: null,
    isAvailable: opts.available ?? true,
    createdAt,
  };
}

const meals = [
  // ── South Express (Central) ──
  meal('vendor_south_express', 'Masala Dosa', {
    price: 55, discountedPrice: 50, offerLabel: '10% off this month',
    description: 'Crisp golden dosa with spiced potato filling, sambar and two chutneys.',
    mealTypes: ['breakfast', 'dinner'], tags: ['south indian', 'dosa'], rating: 4.7, ratingCount: 310,
  }),
  meal('vendor_south_express', 'Idli Sambar', {
    price: 35, description: 'Three soft steamed idlis with sambar and coconut chutney.',
    mealTypes: ['breakfast'], healthy: true, tags: ['south indian', 'steamed'], rating: 4.5, ratingCount: 260,
  }),
  meal('vendor_south_express', 'Medu Vada', {
    price: 30, description: 'Two crunchy urad dal vadas with sambar and chutney.',
    mealTypes: ['breakfast', 'snack'], tags: ['south indian', 'fried'], rating: 4.3, ratingCount: 140,
  }),
  meal('vendor_south_express', 'Ven Pongal', {
    price: 45, description: 'Comforting rice and moong dal pongal with ghee, pepper and cashews.',
    mealTypes: ['breakfast'], jain: true, healthy: true, tags: ['south indian', 'ghee'], rating: 4.4, ratingCount: 95,
  }),
  meal('vendor_south_express', 'Poori Bhaji', {
    price: 45, description: 'Four puffed pooris with potato bhaji.',
    mealTypes: ['breakfast'], tags: ['north indian', 'fried'], rating: 4.2, ratingCount: 88,
  }),
  meal('vendor_south_express', 'Curd Rice', {
    price: 40, description: 'Cooling curd rice tempered with mustard and curry leaves, with pickle.',
    mealTypes: ['lunch', 'dinner'], jain: true, healthy: true, tags: ['south indian', 'light'], rating: 4.3, ratingCount: 150,
  }),
  meal('vendor_south_express', 'Bisi Bele Bath', {
    price: 55, description: 'Karnataka-style spiced rice and lentil bath with boondi.',
    mealTypes: ['lunch'], tags: ['karnataka', 'rice'], rating: 4.5, ratingCount: 170,
  }),
  meal('vendor_south_express', 'Filter Coffee', {
    price: 20, description: 'Strong South Indian filter coffee with frothy milk.',
    mealTypes: ['beverage'], jain: true, tags: ['coffee', 'hot'], rating: 4.8, ratingCount: 420,
  }),

  // ── Central Canteen (Central) ──
  meal('vendor_central_canteen', 'Masala Dosa', {
    price: 60, description: 'Classic masala dosa served with sambar and chutney.',
    mealTypes: ['breakfast', 'dinner'], tags: ['south indian', 'dosa'], rating: 4.1, ratingCount: 180,
  }),
  meal('vendor_central_canteen', 'Idli Sambar', {
    price: 40, description: 'Three idlis with sambar and chutney.',
    mealTypes: ['breakfast'], healthy: true, tags: ['south indian', 'steamed'], rating: 4.0, ratingCount: 130,
  }),
  meal('vendor_central_canteen', 'Veg Thali', {
    price: 80, description: 'Rice, two rotis, dal, sabzi, curd, pickle and papad. Unlimited rice.',
    mealTypes: ['lunch', 'dinner'], healthy: true, budget: true, tags: ['thali', 'unlimited'], rating: 4.3, ratingCount: 340,
  }),
  meal('vendor_central_canteen', 'Jain Thali', {
    price: 85, description: 'Thali prepared without onion, garlic or root vegetables.',
    mealTypes: ['lunch', 'dinner'], jain: true, healthy: true, tags: ['thali', 'jain'], rating: 4.2, ratingCount: 60,
  }),
  meal('vendor_central_canteen', 'Chapati Curry', {
    price: 50, description: 'Three chapatis with the curry of the day.',
    mealTypes: ['lunch', 'dinner'], healthy: true, tags: ['roti', 'curry'], rating: 4.0, ratingCount: 110,
  }),
  meal('vendor_central_canteen', 'Curd Rice', {
    price: 45, description: 'Curd rice with pickle and a papad.',
    mealTypes: ['lunch', 'dinner'], jain: true, healthy: true, tags: ['south indian', 'light'], rating: 4.0, ratingCount: 90,
  }),
  meal('vendor_central_canteen', 'Veg Fried Rice', {
    price: 70, description: 'Wok-tossed rice with mixed vegetables and soy.',
    mealTypes: ['lunch', 'dinner'], tags: ['chinese', 'rice'], rating: 4.0, ratingCount: 150,
  }),
  meal('vendor_central_canteen', 'Samosa', {
    price: 15, discountedPrice: 12, offerLabel: 'Snack hour deal',
    description: 'Crispy potato and pea samosa with mint chutney.',
    mealTypes: ['snack'], tags: ['fried', 'tea time'], rating: 4.4, ratingCount: 500,
  }),
  meal('vendor_central_canteen', 'Masala Chai', {
    price: 15, description: 'Hot spiced milk tea.',
    mealTypes: ['beverage'], jain: true, tags: ['tea', 'hot'], rating: 4.5, ratingCount: 610,
  }),
  meal('vendor_central_canteen', 'Buttermilk', {
    price: 15, description: 'Chilled spiced buttermilk (majjige).',
    mealTypes: ['beverage'], jain: true, healthy: true, tags: ['cold', 'light'], rating: 4.3, ratingCount: 210,
  }),

  // ── North Square Food Court (Central) ──
  meal('vendor_north_square', 'Chicken Biryani', {
    price: 140, description: 'Dum-cooked basmati biryani with chicken, raita and salan.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['biryani', 'non-veg'], rating: 4.6, ratingCount: 480,
  }),
  meal('vendor_north_square', 'Paneer Butter Masala with Roti', {
    itemKey: 'paneer-butter-masala-roti', price: 110,
    description: 'Creamy paneer butter masala with three butter rotis.',
    mealTypes: ['lunch', 'dinner'], tags: ['north indian', 'paneer'], rating: 4.4, ratingCount: 220,
  }),
  meal('vendor_north_square', 'Chole Bhature', {
    price: 80, description: 'Spicy chickpea curry with two fluffy bhaturas and onions.',
    mealTypes: ['lunch'], tags: ['north indian', 'fried'], rating: 4.3, ratingCount: 190,
  }),
  meal('vendor_north_square', 'Rajma Chawal', {
    price: 75, description: 'Kidney bean curry over steamed rice.',
    mealTypes: ['lunch', 'dinner'], healthy: true, tags: ['north indian', 'rice'], rating: 4.2, ratingCount: 140,
  }),
  meal('vendor_north_square', 'Veg Fried Rice', {
    price: 80, description: 'Indo-Chinese fried rice with vegetables and a dash of chilli.',
    mealTypes: ['lunch', 'dinner'], tags: ['chinese', 'rice'], rating: 4.1, ratingCount: 100,
  }),
  meal('vendor_north_square', 'Egg Fried Rice', {
    price: 90, description: 'Fried rice tossed with scrambled egg and spring onion.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['chinese', 'egg'], rating: 4.2, ratingCount: 130,
  }),
  meal('vendor_north_square', 'Chicken Fried Rice', {
    price: 110, description: 'Fried rice with shredded chicken and vegetables.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['chinese', 'non-veg'], rating: 4.3, ratingCount: 170,
  }),
  meal('vendor_north_square', 'Chicken Wrap', {
    price: 95, description: 'Grilled chicken, lettuce and mint mayo in a whole-wheat wrap.',
    mealTypes: ['lunch', 'dinner', 'snack'], isVeg: false, healthy: true, tags: ['wrap', 'protein'], rating: 4.4, ratingCount: 150,
  }),
  meal('vendor_north_square', 'Sweet Lassi', {
    price: 35, description: 'Thick sweet yoghurt lassi.',
    mealTypes: ['beverage'], jain: true, tags: ['cold', 'dairy'], rating: 4.5, ratingCount: 200,
  }),

  // ── Juice Junction (Central) ──
  meal('vendor_juice_junction', 'Fresh Lime Juice', {
    price: 25, description: 'Nimbu pani, sweet or salted.',
    mealTypes: ['beverage'], jain: true, healthy: true, tags: ['juice', 'cold'], rating: 4.5, ratingCount: 260,
  }),
  meal('vendor_juice_junction', 'Watermelon Juice', {
    price: 40, description: 'Freshly pressed watermelon, no added sugar.',
    mealTypes: ['beverage'], jain: true, healthy: true, tags: ['juice', 'fruit'], rating: 4.6, ratingCount: 190,
  }),
  meal('vendor_juice_junction', 'Banana Milkshake', {
    price: 50, description: 'Thick banana shake with a pinch of cardamom.',
    mealTypes: ['beverage', 'snack'], jain: true, healthy: true, tags: ['shake', 'dairy'], rating: 4.4, ratingCount: 140,
  }),
  meal('vendor_juice_junction', 'Protein Smoothie', {
    price: 90, description: 'Banana, oats, peanut butter and whey blended with milk.',
    mealTypes: ['beverage', 'breakfast'], healthy: true, tags: ['smoothie', 'protein', 'gym'], rating: 4.3, ratingCount: 80,
  }),
  meal('vendor_juice_junction', 'Fruit Bowl', {
    price: 60, description: 'Seasonal cut fruit with a squeeze of lime and chaat masala on request.',
    mealTypes: ['breakfast', 'snack'], jain: true, healthy: true, tags: ['fruit', 'light'], rating: 4.5, ratingCount: 120,
  }),
  meal('vendor_juice_junction', 'Oats Bowl', {
    price: 55, description: 'Warm oats with milk, honey, banana and nuts.',
    mealTypes: ['breakfast'], jain: true, healthy: true, tags: ['oats', 'light'], rating: 4.2, ratingCount: 75,
  }),
  meal('vendor_juice_junction', 'Veg Sandwich', {
    price: 50, description: 'Toasted sandwich with cucumber, tomato, beetroot and mint chutney.',
    mealTypes: ['breakfast', 'snack'], healthy: true, tags: ['sandwich'], rating: 4.2, ratingCount: 160,
  }),
  meal('vendor_juice_junction', 'Filter Coffee', {
    price: 25, description: 'Filter coffee brewed in a traditional decoction.',
    mealTypes: ['beverage'], jain: true, tags: ['coffee', 'hot'], rating: 4.3, ratingCount: 150,
  }),

  // ── BGR Food Court (Bannerghatta Road) ──
  meal('vendor_bgr_food_court', 'Masala Dosa', {
    price: 65, description: 'Masala dosa with sambar and three chutneys.',
    mealTypes: ['breakfast', 'dinner'], tags: ['south indian', 'dosa'], rating: 4.2, ratingCount: 140,
  }),
  meal('vendor_bgr_food_court', 'Veg Thali', {
    price: 90, description: 'North Indian thali with rice, rotis, dal makhani, sabzi, raita and sweet.',
    mealTypes: ['lunch', 'dinner'], healthy: true, tags: ['thali'], rating: 4.2, ratingCount: 210,
  }),
  meal('vendor_bgr_food_court', 'Chicken Biryani', {
    price: 150, discountedPrice: 135, offerLabel: 'Biryani Fridays',
    description: 'Hyderabadi-style chicken biryani with mirchi ka salan.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['biryani', 'non-veg'], rating: 4.4, ratingCount: 260,
  }),
  meal('vendor_bgr_food_court', 'Veg Fried Rice', {
    price: 75, description: 'Fried rice with vegetables and a side of manchurian gravy.',
    mealTypes: ['lunch', 'dinner'], tags: ['chinese', 'rice'], rating: 4.0, ratingCount: 95,
  }),
  meal('vendor_bgr_food_court', 'Egg Fried Rice', {
    price: 95, description: 'Egg fried rice with spring onion.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['chinese', 'egg'], rating: 4.1, ratingCount: 80,
  }),
  meal('vendor_bgr_food_court', 'Chicken Fried Rice', {
    price: 115, description: 'Chicken fried rice with a chilli-garlic kick.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['chinese', 'non-veg'], rating: 4.2, ratingCount: 120,
  }),
  meal('vendor_bgr_food_court', 'Paneer Butter Masala with Roti', {
    itemKey: 'paneer-butter-masala-roti', price: 120,
    description: 'Paneer butter masala with three tandoori rotis.',
    mealTypes: ['lunch', 'dinner'], tags: ['north indian', 'paneer'], rating: 4.3, ratingCount: 150,
  }),
  meal('vendor_bgr_food_court', 'Fish Curry Meal', {
    price: 160, description: 'Kerala-style fish curry with rice, thoran and pappadam.',
    mealTypes: ['lunch'], isVeg: false, tags: ['kerala', 'fish'], rating: 4.5, ratingCount: 90, available: false,
  }),
  meal('vendor_bgr_food_court', 'Pav Bhaji', {
    price: 70, description: 'Buttery bhaji with two toasted pavs, onions and lime.',
    mealTypes: ['snack', 'dinner'], tags: ['street food'], rating: 4.3, ratingCount: 130,
  }),

  // ── Café Nine (Bannerghatta Road) ──
  meal('vendor_cafe_nine', 'Filter Coffee', {
    price: 30, description: 'Single-origin filter coffee.',
    mealTypes: ['beverage'], jain: true, tags: ['coffee', 'hot'], rating: 4.4, ratingCount: 210,
  }),
  meal('vendor_cafe_nine', 'Cold Coffee', {
    price: 70, description: 'Blended cold coffee with ice cream.',
    mealTypes: ['beverage'], jain: true, tags: ['coffee', 'cold'], rating: 4.6, ratingCount: 330,
  }),
  meal('vendor_cafe_nine', 'Veg Sandwich', {
    price: 60, description: 'Grilled sandwich with cheese, capsicum and corn.',
    mealTypes: ['breakfast', 'snack'], tags: ['sandwich', 'cheese'], rating: 4.3, ratingCount: 140,
  }),
  meal('vendor_cafe_nine', 'Bread Omelette', {
    price: 45, description: 'Two-egg masala omelette between toasted bread.',
    mealTypes: ['breakfast', 'snack'], isVeg: false, healthy: true, tags: ['egg', 'protein'], rating: 4.3, ratingCount: 180,
  }),
  meal('vendor_cafe_nine', 'Masala Maggi', {
    price: 40, description: 'Instant noodles cooked with vegetables and masala.',
    mealTypes: ['snack', 'dinner'], tags: ['noodles', 'late night'], rating: 4.1, ratingCount: 240,
  }),
  meal('vendor_cafe_nine', 'Chocolate Brownie', {
    price: 65, description: 'Warm walnut brownie.',
    mealTypes: ['snack'], jain: true, tags: ['dessert'], rating: 4.7, ratingCount: 150, available: false,
  }),

  // ── Kengeri Canteen (Kengeri) ──
  meal('vendor_kengeri_canteen', 'Masala Dosa', {
    price: 50, description: 'Masala dosa with sambar and chutney.',
    mealTypes: ['breakfast', 'dinner'], tags: ['south indian', 'dosa'], rating: 4.0, ratingCount: 120,
  }),
  meal('vendor_kengeri_canteen', 'Idli Sambar', {
    price: 30, description: 'Three idlis with sambar and chutney.',
    mealTypes: ['breakfast'], healthy: true, tags: ['south indian', 'steamed'], rating: 4.1, ratingCount: 140,
  }),
  meal('vendor_kengeri_canteen', 'Set Dosa', {
    price: 45, description: 'Three spongy set dosas with vegetable sagu.',
    mealTypes: ['breakfast'], tags: ['karnataka', 'dosa'], rating: 4.2, ratingCount: 85,
  }),
  meal('vendor_kengeri_canteen', 'Veg Thali', {
    price: 75, discountedPrice: 65, offerLabel: 'Semester special',
    description: 'Rice, sambar, rasam, palya, curd, pickle and papad. Unlimited rice.',
    mealTypes: ['lunch', 'dinner'], healthy: true, budget: true, tags: ['thali', 'unlimited'], rating: 4.1, ratingCount: 200,
  }),
  meal('vendor_kengeri_canteen', 'Chicken Biryani', {
    price: 130, description: 'Donne biryani with raita.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['biryani', 'non-veg'], rating: 4.2, ratingCount: 110,
  }),
  meal('vendor_kengeri_canteen', 'Chapati Curry', {
    price: 45, description: 'Three chapatis with the vegetable curry of the day.',
    mealTypes: ['lunch', 'dinner'], healthy: true, tags: ['roti', 'curry'], rating: 3.9, ratingCount: 80,
  }),
  meal('vendor_kengeri_canteen', 'Curd Rice', {
    price: 35, description: 'Curd rice with pickle.',
    mealTypes: ['lunch', 'dinner'], jain: true, healthy: true, tags: ['south indian', 'light'], rating: 4.0, ratingCount: 70,
  }),
  meal('vendor_kengeri_canteen', 'Egg Curry Rice', {
    price: 70, description: 'Two boiled eggs in a spicy gravy over rice.',
    mealTypes: ['lunch', 'dinner'], isVeg: false, tags: ['egg', 'rice'], rating: 4.1, ratingCount: 60,
  }),
  meal('vendor_kengeri_canteen', 'Samosa', {
    price: 15, description: 'Hot samosa with green chutney.',
    mealTypes: ['snack'], tags: ['fried', 'tea time'], rating: 4.0, ratingCount: 150,
  }),
  meal('vendor_kengeri_canteen', 'Masala Chai', {
    price: 12, description: 'Cutting chai.',
    mealTypes: ['beverage'], jain: true, tags: ['tea', 'hot'], rating: 4.3, ratingCount: 300,
  }),
];

const mealById = Object.fromEntries(meals.map((m) => [m.id, m]));

// ── Combos ──────────────────────────────────────────────────────────────────
function combo(id, name, mealIds, opts) {
  const items = mealIds.map((mealId) => {
    const m = mealById[mealId];
    if (!m) throw new Error(`Combo ${id} references unknown meal ${mealId}`);
    return m;
  });
  const originalPrice = items.reduce((sum, m) => sum + m.price, 0);
  if (opts.comboPrice > originalPrice) {
    throw new Error(`Combo ${id} costs more than its items (${opts.comboPrice} > ${originalPrice})`);
  }
  return {
    id,
    name,
    description: opts.description || '',
    mealType: opts.mealType,
    mealIds,
    mealNames: items.map((m) => m.name),
    vendorIds: items.map((m) => m.vendorId),
    vendorNames: items.map((m) => m.vendorName),
    comboPrice: opts.comboPrice,
    originalPrice,
    isVeg: items.every((m) => m.isVeg),
    isHealthy: opts.healthy ?? items.every((m) => m.isHealthy),
    isBudgetFriendly: opts.budget ?? opts.comboPrice <= 70,
    tags: opts.tags || [],
    isAvailable: opts.available ?? items.every((m) => m.isAvailable),
    createdAt,
  };
}

const combos = [
  combo('combo_south_breakfast', 'South Express Breakfast', [
    'meal_south_express_masala_dosa', 'meal_south_express_filter_coffee',
  ], {
    comboPrice: 65, mealType: 'breakfast', tags: ['south indian', 'popular'],
    description: 'Masala dosa and a hot filter coffee to start the day.',
  }),
  combo('combo_idli_vada_coffee', 'Idli Vada Coffee', [
    'meal_south_express_idli_sambar', 'meal_south_express_medu_vada', 'meal_south_express_filter_coffee',
  ], {
    comboPrice: 70, mealType: 'breakfast', tags: ['south indian', 'classic'],
    description: 'The classic trio: idli, vada and filter coffee.',
  }),
  combo('combo_central_lunch', 'Central Thali Lunch', [
    'meal_central_canteen_veg_thali', 'meal_central_canteen_buttermilk',
  ], {
    comboPrice: 85, mealType: 'lunch', tags: ['thali', 'filling'], healthy: true,
    description: 'Unlimited veg thali with a chilled buttermilk.',
  }),
  combo('combo_jain_lunch', 'Jain Thali Lunch', [
    'meal_central_canteen_jain_thali', 'meal_central_canteen_buttermilk',
  ], {
    comboPrice: 90, mealType: 'lunch', tags: ['jain', 'thali'], healthy: true,
    description: 'No onion, no garlic thali with buttermilk.',
  }),
  combo('combo_biryani_lassi', 'Biryani and Lassi', [
    'meal_north_square_chicken_biryani', 'meal_north_square_sweet_lassi',
  ], {
    comboPrice: 160, mealType: 'lunch', tags: ['biryani', 'non-veg'],
    description: 'Chicken biryani with a sweet lassi to cool it down.',
  }),
  combo('combo_snack_break', 'Chai Samosa Break', [
    'meal_central_canteen_samosa', 'meal_central_canteen_masala_chai',
  ], {
    comboPrice: 25, mealType: 'snack', tags: ['tea time', 'cheap'],
    description: 'A samosa and a cutting chai between lectures.',
  }),
  combo('combo_healthy_start', 'Healthy Start', [
    'meal_juice_junction_oats_bowl', 'meal_juice_junction_watermelon_juice',
  ], {
    comboPrice: 85, mealType: 'breakfast', tags: ['healthy', 'light'],
    description: 'Oats bowl with a fresh watermelon juice.',
  }),
  combo('combo_study_night', 'Study Night', [
    'meal_cafe_nine_veg_sandwich', 'meal_cafe_nine_cold_coffee',
  ], {
    comboPrice: 115, mealType: 'snack', tags: ['cafe', 'late night'],
    description: 'Grilled sandwich and cold coffee for the library grind.',
  }),
  combo('combo_kengeri_dinner', 'Kengeri Dinner', [
    'meal_kengeri_canteen_chapati_curry', 'meal_kengeri_canteen_curd_rice',
  ], {
    comboPrice: 70, mealType: 'dinner', tags: ['homely', 'budget'], healthy: true,
    description: 'Chapati with curry followed by curd rice.',
  }),
  // Cross-vendor combos (items from two different counters).
  combo('combo_cross_fried_rice_lime', 'Fried Rice and Lime', [
    'meal_central_canteen_veg_fried_rice', 'meal_juice_junction_fresh_lime_juice',
  ], {
    comboPrice: 85, mealType: 'lunch', tags: ['cross-vendor', 'chinese'],
    description: 'Veg fried rice from Central Canteen with a lime juice from Juice Junction.',
  }),
  combo('combo_cross_protein_fix', 'Protein Fix', [
    'meal_north_square_chicken_wrap', 'meal_juice_junction_protein_smoothie',
  ], {
    comboPrice: 165, mealType: 'lunch', tags: ['cross-vendor', 'protein', 'gym'], healthy: true,
    description: 'Chicken wrap from North Square and a protein smoothie from Juice Junction.',
  }),
  combo('combo_cross_bgr_paneer_coffee', 'BGR Paneer and Coffee', [
    'meal_bgr_food_court_paneer_butter_masala_with_roti', 'meal_cafe_nine_cold_coffee',
  ], {
    comboPrice: 165, mealType: 'dinner', tags: ['cross-vendor', 'north indian'],
    description: 'Paneer butter masala from BGR Food Court with a cold coffee from Café Nine.',
  }),
];

// ── Offers ──────────────────────────────────────────────────────────────────
function offer(id, title, opts) {
  const vendor = vendorById[opts.vendorId];
  if (!vendor) throw new Error(`Offer ${id} references unknown vendor ${opts.vendorId}`);
  if (opts.mealId && !mealById[opts.mealId]) throw new Error(`Offer ${id} references unknown meal ${opts.mealId}`);
  if (opts.comboId && !combos.some((c) => c.id === opts.comboId)) {
    throw new Error(`Offer ${id} references unknown combo ${opts.comboId}`);
  }
  return {
    id,
    title,
    description: opts.description || '',
    vendorId: opts.vendorId,
    vendorName: vendor.name,
    mealId: opts.mealId ?? null,
    comboId: opts.comboId ?? null,
    discountPercent: opts.discountPercent ?? null,
    validFrom: today(),
    validUntil: daysFromNow(opts.days, 23, 59),
    isActive: true,
    createdAt,
  };
}

const offers = [
  offer('offer_south_express_dosa', '10% off Masala Dosa', {
    vendorId: 'vendor_south_express', mealId: 'meal_south_express_masala_dosa', discountPercent: 10, days: 30,
    description: 'Masala dosa for ₹50 instead of ₹55 all month at South Express.',
  }),
  offer('offer_bgr_biryani_fridays', 'Biryani Fridays at BGR', {
    vendorId: 'vendor_bgr_food_court', mealId: 'meal_bgr_food_court_chicken_biryani', discountPercent: 10, days: 45,
    description: 'Chicken biryani at ₹135 instead of ₹150. Show your student ID at the counter.',
  }),
  offer('offer_kengeri_thali_special', 'Semester special thali', {
    vendorId: 'vendor_kengeri_canteen', mealId: 'meal_kengeri_canteen_veg_thali', discountPercent: 13, days: 60,
    description: 'Unlimited veg thali at ₹65 for the whole semester at Kengeri Canteen.',
  }),
  offer('offer_central_samosa_hour', 'Snack hour samosa', {
    vendorId: 'vendor_central_canteen', mealId: 'meal_central_canteen_samosa', discountPercent: 20, days: 30,
    description: 'Samosas at ₹12 between 4 and 6 PM.',
  }),
  offer('offer_combo_study_night', '15% off the Study Night combo', {
    vendorId: 'vendor_cafe_nine', comboId: 'combo_study_night', discountPercent: 15, days: 40,
    description: 'Sandwich plus cold coffee for less after 6 PM during exam weeks.',
  }),
  offer('offer_combo_south_breakfast', 'Breakfast combo for ₹65', {
    vendorId: 'vendor_south_express', comboId: 'combo_south_breakfast', discountPercent: null, days: 45,
    description: 'Masala dosa and filter coffee bundled at ₹65 (₹75 separately).',
  }),
  offer('offer_juice_junction_happy_hour', 'Juice happy hour', {
    vendorId: 'vendor_juice_junction', discountPercent: 20, days: 30,
    description: '20% off every juice and smoothie between 3 and 5 PM.',
  }),
  offer('offer_cafe_nine_library_late', 'Late library hours at Café Nine', {
    vendorId: 'vendor_cafe_nine', discountPercent: 10, days: 35,
    description: '10% off the whole menu after 7 PM for students with a library pass.',
  }),
];

module.exports = { collections: { vendors, meals, combos, offers } };
