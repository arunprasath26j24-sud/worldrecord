import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum LexivoCardVariant { surface, filled, hero }

/// Standard card container styled with Lexivo radius, border, and spacing tokens.
class LexivoCard extends StatelessWidget {
  const LexivoCard({
    super.key,
    required this.child,
    this.variant = LexivoCardVariant.surface,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
  });

  final Widget child;
  final LexivoCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final borderRadius =
        variant == LexivoCardVariant.hero ? AppSpacing.borderXl : AppSpacing.borderLg;

    final BoxDecoration decoration = switch (variant) {
      LexivoCardVariant.surface => BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: borderRadius,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      LexivoCardVariant.filled => BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceVariant
              : AppColors.lightSurfaceVariant,
          borderRadius: borderRadius,
        ),
      LexivoCardVariant.hero => BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: borderRadius,
        ),
    };

    final content = Ink(
      decoration: decoration,
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return ClipRRect(borderRadius: borderRadius, child: content);
    }

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: content,
      ),
    );
  }
}
