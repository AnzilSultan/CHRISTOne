import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Renders one dashboard section from an [AsyncValue]: shimmer while loading,
/// a compact retryable error (which re-subscribes the transaction stream),
/// otherwise [data].
class AsyncSection<T> extends ConsumerWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget? loading;

  const AsyncSection({
    super.key,
    required this.value,
    required this.data,
    this.loading,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return value.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: data,
      loading: () => loading ?? ShimmerLoading.card(),
      error: (error, _) => ErrorState(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(transactionsProvider),
      ),
    );
  }
}
