import 'package:flutter/material.dart';

/// Convenience extensions on [BuildContext] for common operations.
extension ContextExtensions on BuildContext {
  // ── MediaQuery shortcuts ───────────────────────────────

  /// Width of the current screen.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Height of the current screen.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Current [EdgeInsets] for padding (safe area, keyboard, etc.).
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  /// Current keyboard height (0 if keyboard is hidden).
  double get keyboardHeight => MediaQuery.viewInsetsOf(this).bottom;

  /// Whether the keyboard is currently visible.
  bool get isKeyboardVisible => keyboardHeight > 0;

  // ── Theme shortcuts ────────────────────────────────────

  /// The current [TextTheme].
  TextTheme get textTheme => Theme.textTheme(this);

  /// The current [ColorScheme].
  ColorScheme get colorScheme => Theme.colorScheme(this);

  /// Whether the current theme is dark.
  bool get isDarkMode => Theme.brightness(this) == Brightness.dark;

  // ── SnackBar ───────────────────────────────────────────

  /// Shows a [SnackBar] with the given [message].
  ///
  /// Set [isError] to `true` to display the message in red.
  void showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(this)?.hideCurrentSnackBar();
    ScaffoldMessenger.maybeOf(this)?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: Duration(
          milliseconds: isError ? 4000 : 2500,
        ),
      ),
    );
  }

  // ── Loading Dialog ─────────────────────────────────────

  /// Shows a modal loading dialog with a circular progress indicator.
  void showLoadingDialog({String? message}) {
    if (!mounted) return;
    showDialog(
      context: this,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator.adaptive(),
                  if (message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      message,
                      style: Theme.of(this).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Hides the loading dialog (if visible).
  void hideLoadingDialog() {
    if (!mounted) return;
    Navigator.of(this, rootNavigator: true).popUntil((route) {
      // Pop only dialog routes; stop at the first non-dialog route.
      return !route.isFirst && route is! DialogRoute;
    });
    // If the top-most route IS a dialog, pop it once.
    final navigator = Navigator.of(this, rootNavigator: true);
    if (navigator.canPop()) {
      final currentRoute = ModalRoute.of(this);
      if (currentRoute is DialogRoute) {
        navigator.pop();
      }
    }
  }
}
