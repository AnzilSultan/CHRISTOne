import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/config/theme/theme_extensions.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/home/domain/services/home_greeting.dart';
import 'package:christone/features/home/presentation/screens/home_screen.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const AppUser _user = AppUser(
  uid: 'u1',
  email: 'asha@christuniversity.in',
  displayName: 'Asha Menon',
  department: 'Computer Science',
  yearOfStudy: 2,
  campus: 'Central Campus',
  isOnboarded: true,
);

List<Override> _overrides({
  AppUser? user = _user,
  double? monthlyBudget,
  double? weeklyMealBudget,
  List<Transaction> transactions = const [],
  MealPlan? plan,
  List<Meal> meals = const [],
  List<Event> events = const [],
  List<Project> projects = const [],
  List<AppNotification> notifications = const [],
  bool failTransactions = false,
  bool failEvents = false,
}) {
  return [
    currentUserProvider.overrideWithValue(user),
    currentUidProvider.overrideWithValue(user?.uid),
    monthlyBudgetProvider.overrideWithValue(monthlyBudget),
    weeklyMealBudgetProvider.overrideWithValue(weeklyMealBudget),
    transactionsProvider.overrideWith(
      (ref) => failTransactions
          ? Stream<List<Transaction>>.error(Exception('transactions unavailable'))
          : Stream.value(transactions),
    ),
    currentWeekMealPlanProvider.overrideWith((ref) => Stream.value(plan)),
    mealsProvider.overrideWith((ref) => Stream.value(meals)),
    combosProvider.overrideWith((ref) => Stream.value(const <MealCombo>[])),
    upcomingEventsProvider.overrideWith(
      (ref) => failEvents ? Stream<List<Event>>.error(Exception('events unavailable')) : Stream.value(events),
    ),
    allProjectsProvider.overrideWith((ref) => Stream.value(projects)),
    notificationsProvider.overrideWith((ref) => Stream.value(notifications)),
  ];
}

Widget _host(List<Override> overrides) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: AppColors.lightColorScheme,
        extensions: [ChristOneColors.light()],
      ),
      home: const HomeScreen(),
    ),
  );
}

/// The outer vertical list; the page also holds horizontal scrollables.
Finder get _page => find.byType(Scrollable).first;

/// The page list is lazy, so drag until [finder] has been built, then use
/// `ensureVisible` (an animated, exact scroll) to bring it fully into view.
/// `ensureVisible` needs the element to already exist, and a raw coarse drag
/// loop is more reliable for that first step on a lazily-built sliver list.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 12 && finder.evaluate().isEmpty; i++) {
    await tester.drag(_page, const Offset(0, -250));
    await tester.pumpAndSettle();
  }
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _pumpAt360(WidgetTester tester, List<Override> overrides) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(overrides));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Meal _meal(String id, {double price = 60, bool isVeg = true}) => Meal(
      id: id,
      name: 'Meal $id',
      description: '',
      itemKey: id,
      vendorId: 'v1',
      vendorName: 'South Express',
      vendorLocation: 'Block A',
      price: price,
      mealTypes: const [MealType.lunch],
      isVeg: isVeg,
      rating: 4.2,
      ratingCount: 30,
    );

void main() {
  group('HomeGreeting', () {
    test('picks the greeting from the hour of day', () {
      expect(HomeGreeting.forTime(DateTime(2026, 9, 17, 8)), 'Good morning');
      expect(HomeGreeting.forTime(DateTime(2026, 9, 17, 13)), 'Good afternoon');
      expect(HomeGreeting.forTime(DateTime(2026, 9, 17, 19)), 'Good evening');
      expect(HomeGreeting.forTime(DateTime(2026, 9, 17, 23)), 'Good night');
    });
  });

  group('HomeScreen', () {
    testWidgets('renders every empty state at 360px without exceptions', (tester) async {
      await _pumpAt360(tester, _overrides());

      expect(find.textContaining('Asha'), findsOneWidget);
      expect(find.text('Computer Science • Year 2'), findsOneWidget);
      expect(find.text('Set your monthly budget'), findsOneWidget);
      expect(find.byType(GradientCard), findsNothing);
      expect(find.text('Add Expense'), findsOneWidget);
      expect(find.text('Add Income'), findsOneWidget);
      expect(find.text('Meal Plan'), findsOneWidget);
      expect(find.text('Offers'), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);

      for (final message in const [
        'No meals planned for this week',
        'Set a weekly meal budget',
        'No transactions yet',
        'No upcoming events or open projects',
      ]) {
        await _scrollTo(tester, find.textContaining(message));
        expect(find.textContaining(message), findsOneWidget);
        expect(
          find.ancestor(of: find.textContaining(message), matching: find.byType(EmptyState)),
          findsOneWidget,
        );
      }
      expect(find.text('Browse campus'), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
      expect(find.byType(ShimmerLoading), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders live figures and lists when data exists', (tester) async {
      final now = DateTime.now();
      final transactions = [
        Transaction(
          id: 't1',
          userId: 'u1',
          type: TransactionType.expense,
          amount: 1200,
          category: TransactionCategory.food,
          title: 'Canteen lunch',
          date: now,
        ),
        Transaction(
          id: 't2',
          userId: 'u1',
          type: TransactionType.income,
          amount: 5000,
          category: TransactionCategory.allowance,
          title: 'Monthly allowance',
          date: now.subtract(const Duration(days: 1)),
        ),
      ];
      final plan = MealPlan.empty(userId: 'u1', date: now, weeklyBudget: 1500).withSlot(
        PlanDay.forDate(now),
        MealSlotType.breakfast,
        const PlannedMeal(mealId: 'm1', name: 'Idli Sambar', vendorName: 'South Express', price: 40),
      );
      final events = [
        Event(
          id: 'e1',
          title: 'Flutter Workshop',
          description: '',
          organizer: 'CS Dept',
          category: EventCategory.workshop,
          eventDate: now.add(const Duration(days: 3)),
          timeLabel: '10:00 AM',
          venue: 'Auditorium',
          campus: 'Central Campus',
          currentParticipants: 10,
          entryFee: 0,
          isRegistrationOpen: true,
          isCommunityLunch: false,
        ),
      ];
      final projects = [
        Project(
          id: 'p1',
          title: 'Campus App Team',
          description: '',
          department: 'Computer Science',
          category: ProjectCategory.technical,
          requiredSkills: const ['Flutter'],
          eligibility: const Eligibility(),
          teamSize: 5,
          currentMembers: 2,
          startDate: now.add(const Duration(days: 10)),
          applicationDeadline: now.add(const Duration(days: 7)),
          status: ProjectStatus.open,
          selectionMode: SelectionMode.review,
          stipend: const Stipend(amount: 3000, type: StipendType.monthly),
          coordinatorName: 'Dr. Rao',
          coordinatorEmail: 'rao@christuniversity.in',
        ),
      ];

      await _pumpAt360(
        tester,
        _overrides(
          monthlyBudget: 6000,
          weeklyMealBudget: 1500,
          transactions: transactions,
          plan: plan,
          meals: [_meal('m1', price: 40), _meal('m2', price: 55, isVeg: false), _meal('m3', price: 200)],
          events: events,
          projects: projects,
        ),
      );

      expect(find.byType(GradientCard), findsOneWidget);
      expect(find.text('Monthly budget'), findsOneWidget);
      expect(find.text('₹4,800'), findsOneWidget);
      expect(find.text('₹6,000'), findsOneWidget);
      expect(find.text('20%'), findsOneWidget);

      await _scrollTo(tester, find.text('Idli Sambar'));
      expect(find.text('Not planned'), findsNWidgets(2));
      expect(find.textContaining('This week: planned ₹40'), findsOneWidget);

      await _scrollTo(tester, find.text('Meal m1'));
      expect(find.text('Meal m1'), findsOneWidget);
      expect(find.text('Meal m2'), findsOneWidget);
      expect(find.text('Meal m3'), findsNothing);

      await _scrollTo(tester, find.text('Canteen lunch'));
      expect(find.text('−₹1,200'), findsOneWidget);
      expect(find.text('+₹5,000'), findsOneWidget);

      await _scrollTo(tester, find.text('Campus App Team'));
      expect(find.text('Flutter Workshop'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('₹3,000 per month'), findsOneWidget);
      expect(find.byType(EmptyState), findsNothing);
      expect(find.byType(ErrorState), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows retryable error states when a stream fails', (tester) async {
      await _pumpAt360(tester, _overrides(failTransactions: true, failEvents: true));

      expect(find.byType(ErrorState), findsWidgets);
      expect(find.textContaining('unavailable'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Retry'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
