import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Expandable tile with surface header, icon with animated rotation and border
/// accent when opened.
class LumenExpansionTile extends StatefulWidget {
  /// Creates an expandable tile with [children] revealed when opened.
  ///
  /// [title] is the header text; [subtitle] and [leading] optionally add
  /// supporting text and a widget before it. [initiallyExpanded] defaults to
  /// `false` and sets the initial internal state, not a controlled value.
  /// Toggling the header calls [onExpansionChanged], if supplied, with the
  /// new state. Collapsed children are excluded from focus and semantics.
  /// [accentColor] defaults to the current palette's primary color.
  /// [key] identifies the widget in the tree.
  const LumenExpansionTile({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.leading,
    this.initiallyExpanded = false,
    this.accentColor,
    this.onExpansionChanged,
  });

  /// Title displayed in the header.
  final String title;

  /// Auxiliary text displayed below [title].
  final String? subtitle;

  /// Optional widget displayed before text.
  final Widget? leading;

  /// Content displayed when the tile is expanded.
  final List<Widget> children;

  /// Whether to start the expanded tile.
  final bool initiallyExpanded;

  /// Highlight color override.
  ///
  /// Default: `palette.primary`.
  final Color? accentColor;

  /// Callback called whenever the expanded state changes.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<LumenExpansionTile> createState() => _LumenExpansionTileState();
}

class _LumenExpansionTileState extends State<LumenExpansionTile>
    with SingleTickerProviderStateMixin {
  late bool _expanded = widget.initiallyExpanded;
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: kLumenMediumDuration,
    value: _expanded ? 1 : 0,
  );
  // Create once: creating these during build leaked a listener per frame.
  late final CurvedAnimation _size = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  late final Animation<double> _turns = _ctrl.drive(Tween<double>(begin: 0, end: 0.5));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ctrl.duration = LumenMotion.duration(context, kLumenMediumDuration);
  }

  @override
  void dispose() {
    _size.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
    }
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final accent = widget.accentColor ?? p.primary;

    return AnimatedContainer(
      duration: LumenMotion.duration(context, kLumenMediumDuration),
      decoration: BoxDecoration(
        borderRadius: style.radius(14),
        color: p.surface.withValues(alpha: style.surfaceAlpha(0.55)),
        border: _expanded
            ? lumenAccentBorder(accent.withValues(alpha: 0.6), style: style, palette: p, width: 1)
            : style.borderAll(color: p.surfaceOutline.outlineAlpha(0.45)),
        boxShadow: style.shadows(
          _expanded
              ? <BoxShadow>[
                  BoxShadow(color: accent.withValues(alpha: 0.2), blurRadius: 14, spreadRadius: -3),
                ]
              : null,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            expanded: _expanded,
            child: InkWell(
              onTap: _toggle,
              borderRadius: style.radius(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  spacing: 12,
                  children: <Widget>[
                    ?widget.leading,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600),
                          ),
                          if (widget.subtitle case final String subtitle)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                subtitle,
                                style: TextStyle(color: p.textMuted, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    RotationTransition(
                      turns: _turns,
                      child: Icon(Icons.expand_more_rounded, color: lumenVisibleIcon(accent, p)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _size,
            // When collapsed, hide content from focus traversal and screen readers too.
            child: ExcludeFocus(
              excluding: !_expanded,
              child: ExcludeSemantics(
                excluding: !_expanded,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.children,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
