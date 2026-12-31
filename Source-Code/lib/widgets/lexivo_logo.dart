import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Branded geometric logo mark for Lexivo.
class LexivoLogo extends StatelessWidget {
  const LexivoLogo({
    super.key,
    this.size = 88,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : null,
        gradient: inverted ? null : AppColors.heroGradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.primary)
                .withValues(alpha: inverted ? 0.18 : 0.32),
            blurRadius: size * 0.32,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.56),
          painter: _LexivoMarkPainter(
            color: inverted ? AppColors.primary : Colors.white,
            accentColor: inverted ? AppColors.secondary : const Color(0xFFA5F3FC),
          ),
        ),
      ),
    );
  }
}

class _LexivoMarkPainter extends CustomPainter {
  const _LexivoMarkPainter({
    required this.color,
    required this.accentColor,
  });

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Stylized open book / "L" lexicon glyph
    final leftPage = Path()
      ..moveTo(w * 0.16, h * 0.22)
      ..lineTo(w * 0.16, h * 0.78)
      ..lineTo(w * 0.50, h * 0.86)
      ..lineTo(w * 0.50, h * 0.30)
      ..close();

    final rightPage = Path()
      ..moveTo(w * 0.50, h * 0.30)
      ..lineTo(w * 0.84, h * 0.22)
      ..lineTo(w * 0.84, h * 0.78)
      ..lineTo(w * 0.50, h * 0.86);

    canvas.drawPath(leftPage, stroke);
    canvas.drawPath(rightPage, stroke);

    // Subtle sparkle dot representing discovery & mastery
    final sparkPaint = Paint()..color = accentColor;
    canvas.drawCircle(Offset(w * 0.68, h * 0.14), w * 0.085, sparkPaint);
  }

  @override
  bool shouldRepaint(covariant _LexivoMarkPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.accentColor != accentColor;
  }
}

/// Convenience widget combining the logo mark and wordmark horizontally.
class LexivoBrandHeader extends StatelessWidget {
  const LexivoBrandHeader({super.key, this.logoSize = 36});

  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LexivoLogo(size: logoSize),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Lexivo',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }
}
