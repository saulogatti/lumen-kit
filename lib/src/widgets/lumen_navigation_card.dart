import 'package:lumen_kit/src/foundation/lumen_decorations.dart';
import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable main screen navigation card.
///
/// The app supplies the content and tap callback; the card handles presentation.
class LumenNavigationCard extends StatefulWidget {
  /// Title of the module or target.
  final String title;

  /// Short description displayed below the title.
  final String subtitle;

  /// Icon used in the card's visual badge.
  final IconData icon;

  /// Card highlight color.
  final Color accent;

  /// Callback executed when touching the card.
  final VoidCallback onTap;

  /// Optional tag displayed in the top right corner.
  final String? tag;

  /// Call text at the footer of the card.
  final String actionLabel;

  /// Creates a navigation card with visual highlighting and hover.
  ///
  /// [title] and [subtitle] describe the destination, [icon] appears in the
  /// badge, and [accent] colors the card's highlights. [onTap] activates the
  /// card. An optional [tag] appears at the top; [actionLabel] is the footer
  /// text and defaults to `OPEN MODULE`. [key] identifies the widget.
  const LumenNavigationCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    super.key,
    this.tag,
    this.actionLabel = 'OPEN MODULE',
  });

  @override
  State<LumenNavigationCard> createState() => _LumenNavigationCardState();
}

class _IconBadge extends StatelessWidget {
  final IconData icon;

  final Color accent;
  const _IconBadge({required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    final style = LumenStyle.of(context);
    return Container(
      width: 56,
      height: 56,
      decoration: LumenDecorations.iconBox(style, accent: accent, radius: 14),
      child: Icon(
        icon,
        color: lumenReadableAccent(
          accent,
          LumenThemeExt.of(context).palette,
          fill: accent.withValues(alpha: 0.12),
        ),
        size: 28,
      ),
    );
  }
}

class _LumenNavigationCardState extends State<LumenNavigationCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = widget.accent;
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);

    final action = lumenReadableAccent(accent, p);

    // Hover and keyboard focus raise the card in the same way.
    void highlight({required bool on}) {
      if (_hovering != on) {
        setState(() => _hovering = on);
      }
    }

    return AnimatedContainer(
      duration: LumenMotion.duration(context, kLumenMediumDuration),
      curve: Curves.easeOut,
      transform: Matrix4.identity()..translateByDouble(0, _hovering ? -4.0 : 0.0, 0, 1),
      decoration: BoxDecoration(
        borderRadius: style.radius(20),
        boxShadow: style.shadows(<BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: _hovering ? 0.35 : 0.12),
            blurRadius: _hovering ? 36 : 18,
            spreadRadius: _hovering ? 1 : 0,
            offset: const Offset(0, 12),
          ),
        ]),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: style.radius(20),
        child: InkWell(
          onTap: widget.onTap,
          onHover: (on) => highlight(on: on),
          onFocusChange: (on) => highlight(on: on),
          borderRadius: style.radius(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: style.radius(20),
              gradient: style.fill(
                LumenDecorations.diagonal(
                  p.surface.withValues(alpha: style.surfaceAlpha(0.95)),
                  p.backgroundMid.withValues(alpha: style.surfaceAlpha(0.85)),
                ),
              ),
              border: lumenAccentBorder(
                accent.withValues(alpha: _hovering ? 0.7 : 0.35),
                style: style,
                palette: p,
                // Hover raises the target, so the change stays visible.
                container: !_hovering,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _IconBadge(icon: widget.icon, accent: accent),
                    const Spacer(),
                    if (widget.tag case final String tag) _Tag(label: tag, accent: accent),
                  ],
                ),
                const SizedBox(height: 28),
                Text(widget.title, style: text.headlineMedium),
                const SizedBox(height: 10),
                Text(widget.subtitle, style: text.bodyMedium),
                const SizedBox(height: 24),
                Row(
                  spacing: 8,
                  children: <Widget>[
                    Text(widget.actionLabel, style: text.labelLarge?.copyWith(color: action)),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: action),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;

  final Color accent;
  const _Tag({required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final tint = accent.withValues(alpha: 0.12);
    final fg = lumenReadableAccent(accent, p, fill: tint);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: style.radius(999),
        border: lumenAccentBorder(
          accent.withValues(alpha: 0.4),
          style: style,
          palette: p,
          width: 1,
          container: true,
        ),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg)),
    );
  }
}
