import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';
import 'package:mousa_store/core/utils/error_sanitizer.dart';

enum CustomSnackBarType { success, error, warning, info }

class CustomSnackBar {
  static OverlayEntry? _currentEntry;
  static VoidCallback? _dismissCurrent;

  static void show(
    BuildContext context,
    String message, {
    CustomSnackBarType? type,
    Duration duration = const Duration(seconds: 3),
  }) {
    final safeMessage = sanitizeErrorMessage(
      message,
      languageCode: Localizations.maybeLocaleOf(context)?.languageCode,
    );
    final resolvedType = type ?? _inferType(safeMessage);

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(safeMessage), duration: duration),
        );
      return;
    }

    // Dismiss any existing toast immediately without leaking entries.
    _removeCurrentImmediately();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _TopToastOverlay(
        message: safeMessage,
        type: resolvedType,
        duration: duration,
        onRegisterDismiss: (dismiss) {
          if (identical(_currentEntry, entry)) {
            _dismissCurrent = dismiss;
          }
        },
        onDismissed: () {
          if (identical(_currentEntry, entry)) {
            _currentEntry = null;
            _dismissCurrent = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    _dismissCurrent?.call();
  }

  static void _removeCurrentImmediately() {
    _dismissCurrent = null;
    final previous = _currentEntry;
    _currentEntry = null;
    if (previous != null && previous.mounted) {
      previous.remove();
    }
  }

  static CustomSnackBarType _inferType(String message) {
    final lower = message.toLowerCase();

    const errorKeywords = [
      'خطأ',
      'فشل',
      'تعذر',
      'غير متوفر',
      'غير صحيح',
      'غير صالح',
      'error',
      'failed',
      'fail',
      'invalid',
      'out of stock',
      'cannot',
    ];
    for (final keyword in errorKeywords) {
      if (lower.contains(keyword)) return CustomSnackBarType.error;
    }

    const warningKeywords = [
      'يرجى',
      'يجب',
      'اختر',
      'أدخل',
      'تنبيه',
      'تحذير',
      'please',
      'select',
      'required',
      'warning',
    ];
    for (final keyword in warningKeywords) {
      if (lower.contains(keyword)) return CustomSnackBarType.warning;
    }

    const successKeywords = [
      'تم ',
      'تمت',
      'بنجاح',
      'أُضيف',
      'مضاف',
      'added',
      'success',
      'updated',
      'removed',
      'saved',
      'sent',
    ];
    for (final keyword in successKeywords) {
      if (lower.contains(keyword)) return CustomSnackBarType.success;
    }

    return CustomSnackBarType.info;
  }
}

class _TopToastOverlay extends StatefulWidget {
  const _TopToastOverlay({
    required this.message,
    required this.type,
    required this.duration,
    required this.onRegisterDismiss,
    required this.onDismissed,
  });

  final String message;
  final CustomSnackBarType type;
  final Duration duration;
  final ValueChanged<VoidCallback> onRegisterDismiss;
  final VoidCallback onDismissed;

  @override
  State<_TopToastOverlay> createState() => _TopToastOverlayState();
}

class _TopToastOverlayState extends State<_TopToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoDismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 180),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.1),
      end: Offset.zero,
    ).animate(curved);
    _fadeAnimation = curved;

    widget.onRegisterDismiss(_dismiss);
    unawaited(_controller.forward());
    _autoDismissTimer = Timer(widget.duration, _dismiss);
  }

  void _dismiss() {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    unawaited(
      _controller.reverse().whenComplete(() {
        widget.onDismissed();
      }),
    );
  }

  void _dismissImmediately() {
    if (_isDismissing) return;
    _isDismissing = true;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    widget.onDismissed();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    final (accentColor, icon) = switch (widget.type) {
      CustomSnackBarType.success => (colors.success, Icons.check_circle_rounded),
      CustomSnackBarType.error => (colors.error, Icons.error_rounded),
      CustomSnackBarType.warning => (colors.warning, Icons.warning_rounded),
      CustomSnackBarType.info => (colors.info, Icons.info_rounded),
    };

    final topInset = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topInset + 12,
      left: 16,
      right: 16,
      child: RepaintBoundary(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Dismissible(
                  key: ObjectKey(widget),
                  direction: DismissDirection.up,
                  onDismissed: (_) => _dismissImmediately(),
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: _dismiss,
                      behavior: HitTestBehavior.opaque,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surfaceStrong
                              : colors.background,
                          borderRadius: context.radius.mdBorder,
                          border: Border.all(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.45 : 0.35,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.35 : 0.12,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    icon,
                                    color: accentColor,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.typography.body.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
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
        ),
      ),
    );
  }
}
