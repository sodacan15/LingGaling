import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pill-shaped chip used for token classes, mapping labels and status details.
class PillChip extends StatelessWidget {
  final String label;
  final bool emphasized;
  final Color? color;
  final TextStyle? style;

  const PillChip(
    this.label, {
    super.key,
    this.emphasized = false,
    this.color,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final tone = color ?? (emphasized ? colors.primary : colors.outline);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          width: 1.5,
          color: tone.withValues(alpha: emphasized ? 1 : 0.7),
        ),
        color: emphasized ? tone.withValues(alpha: 0.12) : null,
      ),
      child: Text(
        label,
        style: (style ?? Theme.of(context).textTheme.labelMedium)?.copyWith(
          color: emphasized ? tone : colors.textMuted,
        ),
      ),
    );
  }
}
