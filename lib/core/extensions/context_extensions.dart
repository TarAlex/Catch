import 'package:flutter/material.dart';

/// Convenience extensions on [BuildContext] to reduce boilerplate in widgets.
extension ContextExtensions on BuildContext {
  // ── Theme ─────────────────────────────────────────────────────────────────

  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  // ── Screen geometry ───────────────────────────────────────────────────────

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);
  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);

  // ── Responsive breakpoints ────────────────────────────────────────────────

  /// `true` on handsets (width < 600 dp).
  bool get isPhone => screenWidth < 600;

  /// `true` on tablets and foldables (600 dp ≤ width < 840 dp).
  bool get isTablet => screenWidth >= 600 && screenWidth < 840;

  /// `true` on large tablets and desktops (width ≥ 840 dp).
  bool get isDesktop => screenWidth >= 840;

  /// `true` when the device is in landscape orientation.
  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  // ── SnackBar ──────────────────────────────────────────────────────────────

  /// Shows a floating [SnackBar] with [message].
  void showSnackBar(
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: duration,
      ),
    );
  }

  /// Shows a success (green) snackbar.
  void showSuccess(String message) => showSnackBar(
        message,
        backgroundColor: colorScheme.tertiary,
      );

  /// Shows an error (red) snackbar.
  void showError(String message) => showSnackBar(
        message,
        backgroundColor: colorScheme.error,
      );

  // ── Navigation ────────────────────────────────────────────────────────────

  /// Pops the current route.
  void pop<T>([T? result]) => Navigator.of(this).pop(result);

  /// Returns `true` when this route can be popped.
  bool get canPop => Navigator.of(this).canPop();
}
