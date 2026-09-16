# CHRISTOne Firestore data model

Firebase Auth UID is the identity. Firestore is the single source of truth.
Public catalogue collections are read-only for clients and seeded with
`scripts/seed_firestore.js` (Admin SDK) or `scripts/seed_with_firebase_cli.js`
(Firebase CLI login). Private data lives under `users/{uid}/...` and is isolated
by security rules.

## Public catalogue

| Collection | Document shape |
|---|---|
| `vendors/{vendorId}` | `id, name, location, campus, description, openHours, isOpen, tags[], rating, imageUrl?, createdAt` |
| `meals/{mealId}` | `id, name, description, itemKey, vendorId, vendorName, vendorLocation, price, discountedPrice?, offerLabel?, mealTypes[] (breakfast/lunch/dinner/snack/beverage), isVeg, isJainFriendly, isHealthy, isBudgetFriendly, tags[], rating, ratingCount, imageUrl?, isAvailable, createdAt` |
| `combos/{comboId}` | `id, name, description, mealType, mealIds[], mealNames[], vendorIds[], vendorNames[], comboPrice, originalPrice, isVeg, isHealthy, isBudgetFriendly, tags[], isAvailable, createdAt` |
| `offers/{offerId}` | `id, title, description, vendorId, vendorName, mealId?, comboId?, discountPercent?, validFrom, validUntil, isActive, createdAt` |
| `projects/{projectId}` | `id, title, description, department, category, requiredSkills[], eligibility {minYear, maxYear?, departments[], description}, teamSize, currentMembers, startDate, endDate, applicationDeadline, status (open/inProgress/closed), selectionMode (instant/review), stipend {amount, type (monthly/oneTime/none)}, coordinatorName, coordinatorEmail, createdAt` |
| `events/{eventId}` | `id, title, description, organizer, category (workshop/seminar/cultural/hackathon/sports/communityLunch), eventDate, endDate?, timeLabel, venue, campus, maxParticipants?, currentParticipants, entryFee, isRegistrationOpen, registrationDeadline?, isCommunityLunch, imageUrl?, createdAt` |

`itemKey` is a normalised slug of the base dish (for example `masala-dosa`) so
the same dish sold by several vendors can be compared on price.

## Private data (`users/{uid}`)

| Path | Document shape |
|---|---|
| `users/{uid}` | `email, displayName, preferredName, photoUrl, phoneNumber, registerNumber, department, yearOfStudy, campus, residentType, mealPreference (Veg/Non-Veg/Jain), monthlyBudget, weeklyMealBudget, preferredCurrency, preferredTheme, notificationPrefs {push, budgetAlerts, mealReminders, campusUpdates}, isOnboarded, onboardedAt, fcmToken?, createdAt, lastLoginAt, updatedAt` |
| `users/{uid}/transactions/{id}` | `id, userId, type (income/expense), amount, category, title, notes, date, createdAt, updatedAt, source (manual/projectIncome/eventFee), sourceRefId?, currency (INR)` |
| `users/{uid}/mealPlans/{weekKey}` | `weekKey (yyyy-MM-dd of Monday), weekStart, userId, days {mon..sun: {breakfast, lunch, dinner}} where each slot is `{mealId, name, vendorName, price}` or null, weeklyBudget, plannedCost, createdAt, updatedAt` |
| `users/{uid}/applications/{projectId}` | `id, projectId, projectTitle, userId, applicantName, registerNumber, message, skills[], status (pending/accepted/rejected/withdrawn), selectionMode, stipend {amount, type}, appliedAt, updatedAt, respondedAt?, incomeTransactionId?` |
| `users/{uid}/registrations/{eventId}` | `id, eventId, eventTitle, eventDate, venue, userId, registeredAt, entryFee, feeTransactionId?, status (registered/cancelled)` |
| `users/{uid}/notifications/{id}` | `id, title, body, type (budget/meal/project/event/transaction/general), route?, metadata, isRead, createdAt` |
| `users/{uid}/savingsGoals/{id}` | `id, userId, title, description, targetAmount, currentAmount, targetDate?, createdAt, updatedAt` |

## Integrity rules

- Applications and registrations use the project/event id as the document id,
  so a student can never apply or register twice.
- Transactions generated from another record use the id
  `<source>_<sourceRefId>` (for example `projectIncome_<projectId>`), created
  inside a Firestore transaction, so stipends and fees are never recorded twice.
- Notifications use deterministic ids for alerts (for example
  `budget_warning_2026-09`) so each alert fires at most once.
- Projects and events may only have `currentMembers` / `currentParticipants`
  changed by clients, and only by ±1.
