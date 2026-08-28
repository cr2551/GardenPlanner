import 'package:flutter/material.dart';

import '../models/lifecycle.dart';

/// Horizontal progress bar tracking a planted crop from sowing to harvest,
/// with stage markers along the track.
class LifecycleBar extends StatelessWidget {
  const LifecycleBar({super.key, required this.progress});

  final LifecycleProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ready = progress.isHarvestReady;
    final barColor = ready ? scheme.tertiary : scheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(progress.stage.emoji,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              progress.stage.label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: barColor,
              ),
            ),
            const Spacer(),
            Text(
              '${(progress.fraction * 100).round()}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SizedBox(
              height: 14,
              child: Stack(
                children: [
                  // Track
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  // Fill
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress.fraction),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              barColor.withValues(alpha: 0.7),
                              barColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                  // Stage tick marks
                  for (final stage in LifecycleStage.values)
                    if (stage.startFraction > 0 && stage.startFraction < 1)
                      Positioned(
                        left: (width - 2) * stage.startFraction,
                        top: 2,
                        bottom: 2,
                        child: Container(
                          width: 2,
                          color: scheme.surface.withValues(alpha: 0.6),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _Meta(
              label: 'Day',
              value: '${progress.daysElapsed}',
            ),
            _Meta(
              label: 'Of ~',
              value: '${progress.totalDays}',
            ),
            _Meta(
              label: ready ? 'Status' : 'Left',
              value: ready
                  ? 'Ready'
                  : '${progress.daysRemaining}d',
              highlight: ready,
            ),
            _Meta(
              label: 'Est. harvest',
              value: _shortDate(progress.expectedHarvestDate),
            ),
          ],
        ),
      ],
    );
  }

  static String _shortDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.5,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlight ? scheme.tertiary : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
