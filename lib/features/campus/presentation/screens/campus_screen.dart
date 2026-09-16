import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';

class CampusScreen extends ConsumerStatefulWidget {
  const CampusScreen({super.key});

  @override
  ConsumerState<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends ConsumerState<CampusScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref.read(selectedTabProvider.notifier).state = _tabController.index;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // selectedTab is managed by the TabController listener above.
    // We don't need to watch it here because TabBarView is driven by _tabController directly.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Connect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lunch_dining_rounded),
            tooltip: 'Community Lunch',
            onPressed: () => context.pushNamed(RouteNames.communityLunch),
          ),
          IconButton(
            icon: const Icon(Icons.assignment_turned_in_outlined),
            tooltip: 'My Applications',
            onPressed: () => context.pushNamed(RouteNames.myApplications),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Projects'),
            Tab(text: 'Events'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: AppSpacing.edgeInsetsAllNormal,
            child: AppTextField(
              label: 'Search',
              hint: 'Search...',
              prefixIcon: Icons.search,
              onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _ProjectsView(),
                _EventsView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectsView extends ConsumerWidget {
  const _ProjectsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(projectCategoryProvider);
    final projectsAsync = ref.watch(projectsByCategoryProvider(category));
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.edgeInsetsHNormal,
          child: Row(
            children: ['All', 'academic', 'technical', 'cultural', 'social'].map((c) {
              final isSelected = category == c || (category == null && c == 'All');
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(c.toUpperCase()),
                  selected: isSelected,
                  onSelected: (selected) {
                    ref.read(projectCategoryProvider.notifier).state = c == 'All' ? null : c;
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.normal),
        Expanded(
          child: projectsAsync.when(
            data: (projects) {
              final filtered = projects.where((p) => p.title.toLowerCase().contains(searchQuery)).toList();
              
              if (filtered.isEmpty) {
                return const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'No Projects Found',
                  message: 'Try adjusting your filters or search query.',
                );
              }

              return ListView.separated(
                padding: AppSpacing.edgeInsetsAllNormal,
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.normal),
                itemBuilder: (context, index) {
                  final project = filtered[index];
                  return Card(
                    elevation: 0,
                    color: context.colorScheme.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      side: BorderSide(color: context.colorScheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        context.pushNamed(
                          RouteNames.projectDetail, 
                          pathParameters: {'id': project.id},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    project.title,
                                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                StatusBadge(
                                  label: project.status.name.toUpperCase(),
                                  status: project.status.name == 'open' ? BadgeStatus.open : BadgeStatus.closed,
                                ),
                              ],
                            ),
                        const SizedBox(height: AppSpacing.small),
                        Text(
                          project.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.normal),
                        Row(
                          children: [
                            Icon(Icons.group_outlined, size: 16, color: context.colorScheme.primary),
                            const SizedBox(width: AppSpacing.tiny),
                            Text('${project.currentMembers}/${project.teamSize} members'),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: context.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(AppRadius.small),
                              ),
                              child: Text(
                                project.category.toUpperCase(),
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: context.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: AppAnimations.normal).slideY(begin: 0.1, end: 0, curve: AppAnimations.entranceCurve);
                },
              );
            },
            loading: () => ListView.builder(
              padding: AppSpacing.edgeInsetsAllNormal,
              itemCount: 3,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.normal),
                child: ShimmerLoading.card(),
              ),
            ),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ],
    );
  }
}

class _EventsView extends ConsumerWidget {
  const _EventsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(eventCategoryProvider);
    final eventsAsync = ref.watch(eventsByCategoryProvider(category));
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.edgeInsetsHNormal,
          child: Row(
            children: ['All', 'workshop', 'seminar', 'cultural', 'hackathon'].map((c) {
              final isSelected = category == c || (category == null && c == 'All');
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(c.toUpperCase()),
                  selected: isSelected,
                  onSelected: (selected) {
                    ref.read(eventCategoryProvider.notifier).state = c == 'All' ? null : c;
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.normal),
        Expanded(
          child: eventsAsync.when(
            data: (events) {
              final filtered = events.where((e) => e.title.toLowerCase().contains(searchQuery)).toList();
              
              if (filtered.isEmpty) {
                return const EmptyState(
                  icon: Icons.event_outlined,
                  title: 'No Events Found',
                  message: 'Try adjusting your filters or search query.',
                );
              }

              return ListView.separated(
                padding: AppSpacing.edgeInsetsAllNormal,
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.normal),
                itemBuilder: (context, index) {
                  final event = filtered[index];
                  return Card(
                    elevation: 0,
                    color: context.colorScheme.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      side: BorderSide(color: context.colorScheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        context.pushNamed(
                          RouteNames.eventDetail, 
                          pathParameters: {'id': event.id},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                          width: 60,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: context.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.normal),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${event.eventDate.day}',
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: context.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _getMonth(event.eventDate.month),
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: context.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.normal),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined, size: 14, color: context.colorScheme.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      event.venue,
                                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  StatusBadge(
                                    label: event.isRegistrationOpen ? 'OPEN' : 'CLOSED',
                                    status: event.isRegistrationOpen ? BadgeStatus.open : BadgeStatus.closed,
                                  ),
                                  const Spacer(),
                                  if (event.entryFee != null && event.entryFee! > 0)
                                    Text(
                                      '\$${event.entryFee}',
                                      style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                                    )
                                  else
                                    Text(
                                      'FREE',
                                      style: context.textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: context.appColors.success,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: AppAnimations.normal).slideX(begin: 0.1, end: 0, curve: AppAnimations.entranceCurve);
                },
              );
            },
            loading: () => ListView.builder(
              padding: AppSpacing.edgeInsetsAllNormal,
              itemCount: 3,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.normal),
                child: ShimmerLoading.card(),
              ),
            ),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ],
    );
  }
  
  String _getMonth(int month) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[month - 1];
  }
}
