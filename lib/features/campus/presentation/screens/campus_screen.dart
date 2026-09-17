import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/category_chips.dart';
import 'package:christone/features/campus/presentation/widgets/community_lunch_banner.dart';
import 'package:christone/features/campus/presentation/widgets/event_card.dart';
import 'package:christone/features/campus/presentation/widgets/project_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CampusScreen extends ConsumerStatefulWidget {
  const CampusScreen({super.key});

  @override
  ConsumerState<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends ConsumerState<CampusScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController = TextEditingController(
      text: ref.read(campusSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(campusSearchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(campusSearchQueryProvider);
    final openCount = ref.watch(openProjectsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_turned_in_outlined),
            tooltip: 'My applications',
            onPressed: () => context.pushNamed(RouteNames.myApplications),
          ),
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined),
            tooltip: 'My registrations',
            onPressed: () => context.pushNamed(RouteNames.myRegistrations),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: openCount > 0 ? 'Projects ($openCount open)' : 'Projects',
            ),
            const Tab(text: 'Events'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: AppTextField(
                label: 'Search',
                hint: 'Search projects and events',
                controller: _searchController,
                prefixIcon: Icons.search_rounded,
                textInputAction: TextInputAction.search,
                suffixIcon:
                    query.isEmpty
                        ? null
                        : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                        ),
                onChanged:
                    (value) =>
                        ref.read(campusSearchQueryProvider.notifier).state =
                            value,
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [_ProjectsTab(), _EventsTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectsTab extends ConsumerWidget {
  const _ProjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(projectCategoryFilterProvider);
    final projects = ref.watch(projectsProvider);
    final hasFilter =
        category != null ||
        ref.watch(campusSearchQueryProvider).trim().isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: CategoryChips<ProjectCategory>(
            items: ProjectCategory.values,
            label: (c) => c.displayName,
            selected: category,
            onSelected:
                (value) =>
                    ref.read(projectCategoryFilterProvider.notifier).state =
                        value,
          ),
        ),
        Expanded(
          child: projects.when(
            loading:
                () => Padding(
                  padding: AppSpacing.paddingAllLg,
                  child: ShimmerLoading.list(),
                ),
            error:
                (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(allProjectsProvider),
                ),
            data: (items) {
              if (items.isEmpty) {
                return EmptyState(
                  icon: Icons.work_outline_rounded,
                  title: hasFilter ? 'No matching projects' : 'No projects yet',
                  message:
                      hasFilter
                          ? 'Try another category or a different search.'
                          : 'Projects and in-house jobs will appear here once departments post them.',
                  actionLabel: hasFilter ? 'Clear filters' : null,
                  onAction:
                      hasFilter
                          ? () {
                            ref
                                .read(projectCategoryFilterProvider.notifier)
                                .state = null;
                            ref.read(campusSearchQueryProvider.notifier).state =
                                '';
                          }
                          : null,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                itemCount: items.length,
                separatorBuilder:
                    (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder:
                    (context, index) => ProjectCard(project: items[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EventsTab extends ConsumerWidget {
  const _EventsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(eventCategoryFilterProvider);
    final events = ref.watch(filteredUpcomingEventsProvider);
    final hasFilter =
        category != null ||
        ref.watch(campusSearchQueryProvider).trim().isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: CategoryChips<EventCategory>(
            items: EventCategory.filterable,
            label: (c) => c.displayName,
            selected: category,
            onSelected:
                (value) =>
                    ref.read(eventCategoryFilterProvider.notifier).state =
                        value,
          ),
        ),
        Expanded(
          child: events.when(
            loading:
                () => Padding(
                  padding: AppSpacing.paddingAllLg,
                  child: ShimmerLoading.list(),
                ),
            error:
                (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(upcomingEventsProvider),
                ),
            data: (items) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: [
                  if (category == null) ...[
                    const CommunityLunchBanner(),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxl),
                      child: EmptyState(
                        icon: Icons.event_busy_outlined,
                        title:
                            hasFilter
                                ? 'No matching events'
                                : 'No upcoming events',
                        message:
                            hasFilter
                                ? 'Try another category or a different search.'
                                : 'Upcoming workshops, seminars and fests will appear here.',
                        actionLabel: hasFilter ? 'Clear filters' : null,
                        onAction:
                            hasFilter
                                ? () {
                                  ref
                                      .read(
                                        eventCategoryFilterProvider.notifier,
                                      )
                                      .state = null;
                                  ref
                                      .read(campusSearchQueryProvider.notifier)
                                      .state = '';
                                }
                                : null,
                      ),
                    )
                  else ...[
                    Text(
                      '${items.length} upcoming',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < items.length; i++) ...[
                      EventCard(event: items[i]),
                      if (i < items.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
