import 'package:material_ui/material_ui.dart';

/// Business App Color System
class AppColors {
  AppColors._();

  // Primary — Deep Indigo (distinct from customer app orange)
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF3730A3);
  static const Color primarySurface = Color(0xFFF0F0FF);

  // Accent
  static const Color accent = Color(0xFF06B6D4);
  static const Color secondary = Color(0xFF8B5CF6);

  // Status colors
  static const Color pending = Color(0xFFF59E0B);
  static const Color pendingLight = Color(0xFFFFFBEB);
  static const Color accepted = Color(0xFF3B82F6);
  static const Color acceptedLight = Color(0xFFEFF6FF);
  static const Color preparing = Color(0xFFF97316);
  static const Color preparingLight = Color(0xFFFFF7ED);
  static const Color ready = Color(0xFF8B5CF6);
  static const Color readyLight = Color(0xFFF5F3FF);
  static const Color completed = Color(0xFF10B981);
  static const Color completedLight = Color(0xFFECFDF5);
  static const Color rejected = Color(0xFFEF4444);
  static const Color rejectedLight = Color(0xFFFEF2F2);
  static const Color cancelled = Color(0xFF6B7280);
  static const Color cancelledLight = Color(0xFFF9FAFB);

  // Aliases for Order Status
  static const Color orderPending = pending;
  static const Color orderPendingLight = pendingLight;
  static const Color orderAccepted = accepted;
  static const Color orderAcceptedLight = acceptedLight;
  static const Color orderPreparing = preparing;
  static const Color orderPreparingLight = preparingLight;
  static const Color orderReady = ready;
  static const Color orderReadyLight = readyLight;
  static const Color orderCompleted = completed;
  static const Color orderCompletedLight = completedLight;
  static const Color orderCancelled = cancelled;
  static const Color orderCancelledLight = cancelledLight;
  static const Color orderRejected = rejected;
  static const Color orderRejectedLight = rejectedLight;

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFEFF6FF);

  // Backgrounds
  static const Color background = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Shimmer
  static const Color shimmerBase = Color(0xFFE2E8F0);

  // Star
  static const Color star = Color(0xFFF59E0B);

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF4F46E5),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
