import 'package:flutter/material.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Shared professional states: skeleton shimmer while loading,
/// illustrated empty state, and error state with Retry.
/// Built-in animation only (no extra package).

class ShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  const ShimmerBox({super.key, this.width, this.height = 16, this.radius = 8});
  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.surfaceMuted;
    final hi = AppColors.white;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(-1 + 2 * _c.value, 0),
            end: Alignment(1 + 2 * _c.value, 0),
            colors: [base, hi, base],
          ),
        ),
      ),
    );
  }
}

/// Skeleton placeholder for list screens (summary band + tiles).
class SkeletonList extends StatelessWidget {
  final int tiles;
  const SkeletonList({super.key, this.tiles = 5});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerBox(height: 96, radius: 20),
            const SizedBox(height: 16),
            const ShimmerBox(width: 160, height: 20),
            const SizedBox(height: 12),
            for (var i = 0; i < tiles; i++) ...[
              Row(
                children: [
                  const ShimmerBox(width: 48, height: 48, radius: 14),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        ShimmerBox(width: 180, height: 14),
                        SizedBox(height: 8),
                        ShimmerBox(width: 120, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

/// Illustrated empty state with optional action button.
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final String? actionLabel;
  final VoidCallback? onAction;
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.actionLabel,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: GlassEmptyState(
            icon: icon,
            title: title,
            subtitle: subtitle,
            color: color,
          ),
        ),
        if (actionLabel != null && onAction != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(actionLabel!),
            ),
          ),
      ],
    );
  }
}

/// Error state with a Retry button (48px tap target via theme).
class AppErrorState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onRetry;
  const AppErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.subtitle = 'Please check your connection and try again.',
    required this.onRetry,
  });
  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.cloud_off_rounded,
      title: title,
      subtitle: subtitle,
      color: AppColors.danger,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}
