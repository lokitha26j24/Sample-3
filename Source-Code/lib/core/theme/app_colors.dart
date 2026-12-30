import 'package:material_ui/material_ui.dart';

/// Color palette for Servora's modern government-services theme.
/// Designed for strong readability, high contrast, and institutional clarity.
abstract final class AppColors {
  // Brand & Civic Accent
  static const Color primary = Color(0xFF1B365D);
  static const Color primaryDark = Color(0xFF10243E);
  static const Color primaryContainer = Color(0xFFE6ECF5);
  static const Color secondary = Color(0xFF006B6B);
  static const Color secondaryContainer = Color(0xFFE0F2F1);

  // Neutrals & Surfaces
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEDF1F6);
  static const Color textPrimary = Color(0xFF141C2B);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color border = Color(0xFFD0D8E4);
  static const Color divider = Color(0xFFDCE3EC);

  // Semantic Status Colors
  static const Color success = Color(0xFF1D6F42);
  static const Color successContainer = Color(0xFFE6F4EC);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningContainer = Color(0xFFFDF3E1);
  static const Color error = Color(0xFFB3261E);
  static const Color errorContainer = Color(0xFFFBEAE9);
}
