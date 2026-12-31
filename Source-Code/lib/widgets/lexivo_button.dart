import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

enum LexivoButtonVariant { primary, tonal, secondary, ghost }

/// Standard button component styled with Lexivo design tokens.
class LexivoButton extends StatelessWidget {
  const LexivoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LexivoButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final LexivoButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = _buildContent(context);

    final Widget button = switch (variant) {
      LexivoButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          child: child,
        ),
      LexivoButtonVariant.tonal => FilledButton.tonal(
          onPressed: effectiveOnPressed,
          child: child,
        ),
      LexivoButtonVariant.secondary => OutlinedButton(
          onPressed: effectiveOnPressed,
          child: child,
        ),
      LexivoButtonVariant.ghost => TextButton(
          onPressed: effectiveOnPressed,
          child: child,
        ),
    };

    if (expand) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (icon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Text(label),
      ],
    );
  }
}
