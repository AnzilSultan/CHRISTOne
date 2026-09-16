import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';

enum ShimmerType { card, list, detail }

class ShimmerLoading extends StatelessWidget {
  final ShimmerType type;
  final int count;

  const ShimmerLoading._({
    required this.type,
    this.count = 1,
  });

  factory ShimmerLoading.card() {
    return const ShimmerLoading._(type: ShimmerType.card);
  }

  factory ShimmerLoading.list({int count = 3}) {
    return ShimmerLoading._(type: ShimmerType.list, count: count);
  }

  factory ShimmerLoading.detail() {
    return const ShimmerLoading._(type: ShimmerType.detail);
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = context.colorScheme.surfaceContainerHigh;
    final highlightColor = context.colorScheme.surfaceContainerHighest;

    Widget content;
    switch (type) {
      case ShimmerType.card:
        content = _buildCardPlaceholder();
        break;
      case ShimmerType.list:
        content = ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, __) => _buildCardPlaceholder(),
        );
        break;
      case ShimmerType.detail:
        content = _buildDetailPlaceholder();
        break;
    }

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: content,
    );
  }

  Widget _buildCardPlaceholder() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }

  Widget _buildDetailPlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: 200,
          height: 24,
          color: Colors.white,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          height: 16,
          color: Colors.white,
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          height: 16,
          color: Colors.white,
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 150,
          height: 16,
          color: Colors.white,
        ),
      ],
    );
  }
}
