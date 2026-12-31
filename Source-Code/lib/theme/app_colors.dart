import 'package:material_ui/material_ui.dart';

/// Semantic and brand color tokens for the Lexivo design system.
abstract final class AppColors {
  // Brand accents
  static const Color primary = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryLight = Color(0xFF818CF8); // Indigo 400
  static const Color primaryDark = Color(0xFF3730A3); // Indigo 800
  static const Color secondary = Color(0xFF0D9488); // Teal 600
  static const Color tertiary = Color(0xFF7C3AED); // Violet 600

  // Semantic feedback
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Light neutrals
  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF0F7);
  static const Color lightBorder = Color(0xFFE2E6F0);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0F111A);
  static const Color darkSurface = Color(0xFF171A26);
  static const Color darkSurfaceVariant = Color(0xFF222638);
  static const Color darkBorder = Color(0xFF2E3349);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  // Signature hero gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, tertiary],
  );
}
