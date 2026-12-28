import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum AppAlertTone {
  info,
  success,
  error,
}

/// Top-positioned floating alert banner that sits cleanly below the top app bar
/// so it never collides with the back button, bottom navigation bar, or FAB.
abstract final class AppAlert {
  static OverlayEntry? _activeEntry;

  static void dismiss() {
    final entry = _activeEntry;
    _activeEntry = null;
    if (entry != null) {
      try {
        entry.remove();
      } catch (_) {
        // Ignore if overlay was already torn down.
      }
    }
  }

  static void show(
    BuildContext context,
    String message, {
    AppAlertTone tone = AppAlertTone.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _TopAlertBanner(
        message: message,
        tone: tone,
        duration: duration,
        onDismiss: () {
          if (_activeEntry == entry) {
            dismiss();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void info(BuildContext context, String message) =>
      show(context, message, tone: AppAlertTone.info);

  static void success(BuildContext context, String message) =>
      show(context, message, tone: AppAlertTone.success);

  static void error(BuildContext context, String message) => show(
        context,
        message,
        tone: AppAlertTone.error,
        duration: const Duration(seconds: 4),
      );
}

class _TopAlertBanner extends StatefulWidget {
  const _TopAlertBanner({
    required this.message,
    required this.tone,
    required this.duration,
    required this.onDismiss,
  });

  final String message;
  final AppAlertTone tone;
  final Duration duration;
  final VoidCallback onDismiss;

  @override
  State<_TopAlertBanner> createState() => _TopAlertBannerState();
}

class _TopAlertBannerState extends State<_TopAlertBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
    _autoDismissTimer = Timer(widget.duration, () {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;

    final (Color bg, Color border, Color fg, IconData icon) =
        switch (widget.tone) {
      AppAlertTone.success => (
          palette.savingsSoft,
          palette.savings.withValues(alpha: 0.4),
          palette.savings,
          Icons.check_circle_outline_rounded,
        ),
      AppAlertTone.error => (
          palette.expenseSoft,
          palette.expense.withValues(alpha: 0.42),
          palette.expense,
          Icons.error_outline_rounded,
        ),
      AppAlertTone.info => (
          palette.ledgerSheet,
          palette.hairline,
          palette.inkPrimary,
          Icons.info_outline_rounded,
        ),
    };

    return Positioned(
      top: topPadding + 10,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: bg,
                    elevation: 6,
                    shadowColor: Colors.black.withValues(alpha: 0.22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: border, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Icon(icon, size: 20, color: fg),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.message,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: fg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
