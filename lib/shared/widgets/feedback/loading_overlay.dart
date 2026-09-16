import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:christone/config/theme/app_animations.dart';

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ).animate().fadeIn(duration: AppAnimations.fast),
          ),
      ],
    );
  }
}
