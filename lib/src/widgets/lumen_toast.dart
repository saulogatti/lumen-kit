import 'dart:async';

import 'package:lumen_kit/src/foundation/lumen_decorations.dart';
import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:lumen_kit/src/widgets/lumen_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Vertical position of the toast on the screen.
enum LumenToastPosition {
  /// Toast aligned close to the top, respecting safe padding.
  top,

  /// Toast aligned close to the base, respecting safe padding.
  bottom,
}

/// Displays a floating toast over the app via `Overlay`, without depending on
/// `ScaffoldMessenger`.
///
/// Useful for quick feedback on screens without `Scaffold` (e.g. splash,
/// onboarding).
/// Returns a [Future] that completes when the toast leaves the screen.
///
/// [tone] uses the caller's palette for the accent. The panel resolves its
/// palette, style, and typography from the root overlay's context.
/// [position] chooses the vertical edge. [margin] is measured from that
/// edge's safe area and from the left and right overlay edges.
Future<void> showLumenToast({
  required BuildContext context,
  required String message,
  LumenStatusTone tone = LumenStatusTone.info,
  IconData? icon,
  Duration duration = const Duration(seconds: 3),
  LumenToastPosition position = LumenToastPosition.bottom,
  double margin = 24,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final p = LumenThemeExt.of(context).palette;
  final done = Completer<void>();

  late final OverlayEntry entry;
  var removed = false;
  void finish() {
    // `entry.mounted` becomes false when the Overlay leaves the tree, but the entry
    // still needs `remove()` before `dispose()`.
    if (removed) {
      return;
    }
    removed = true;
    entry
      ..remove()
      ..dispose();
    if (!done.isCompleted) {
      done.complete();
    }
  }

  entry = OverlayEntry(
    builder: (ctx) => _LumenToastWidget(
      message: message,
      icon: icon ?? tone.icon,
      accent: tone.colorOf(p),
      duration: duration,
      position: position,
      margin: margin,
      onDone: finish,
    ),
  );

  overlay.insert(entry);
  return done.future;
}

class _LumenToastWidget extends StatefulWidget {
  const _LumenToastWidget({
    required this.message,
    required this.icon,
    required this.accent,
    required this.duration,
    required this.position,
    required this.margin,
    required this.onDone,
  });

  final String message;
  final IconData icon;
  final Color accent;
  final Duration duration;
  final LumenToastPosition position;
  final double margin;
  final VoidCallback onDone;

  @override
  State<_LumenToastWidget> createState() => _LumenToastWidgetState();
}

class _LumenToastWidgetState extends State<_LumenToastWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: kLumenMediumDuration,
  );
  late final CurvedAnimation _anim = CurvedAnimation(
    parent: _ctrl,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.position == LumenToastPosition.top ? -0.3 : 0.3),
    end: Offset.zero,
  ).animate(_anim);
  Timer? _timer;
  bool _notified = false;

  void _notifyDone() {
    if (_notified) {
      return;
    }
    _notified = true;
    widget.onDone();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ctrl.duration = LumenMotion.duration(context, kLumenMediumDuration);
    if (_ctrl.isDismissed && _timer == null) {
      _ctrl.forward();
      _timer = Timer(widget.duration, _hide);
    }
  }

  Future<void> _hide() async {
    if (!mounted) {
      return;
    }
    await _ctrl.reverse();
    // Remove the OverlayEntry outside the build frame.
    _notifyDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    // Disposed before the exit animation ends (the Overlay left the tree):
    // `reverse()` never completes, so complete the toast Future here, outside
    // finalizeTree.
    if (!_notified) {
      scheduleMicrotask(_notifyDone);
    }
    _anim.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = widget.position == LumenToastPosition.top;
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final safe = MediaQuery.paddingOf(context);

    return Positioned(
      left: widget.margin,
      right: widget.margin,
      top: top ? widget.margin + safe.top : null,
      bottom: top ? null : widget.margin + safe.bottom,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _anim,
          child: SlideTransition(
            position: _slide,
            child: Center(
              // liveRegion: screen readers announce the toast when it appears.
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: style.frost(
                    borderRadius: style.radius(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: LumenDecorations.panel(
                        p,
                        style,
                        accent: widget.accent,
                        radius: 999,
                        glowAlpha: 0.35,
                        glowOffset: const Offset(0, 8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: <Widget>[
                          Icon(widget.icon, color: lumenVisibleIcon(widget.accent, p), size: 18),
                          Flexible(
                            child: Text(
                              widget.message,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: p.textPrimary),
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
