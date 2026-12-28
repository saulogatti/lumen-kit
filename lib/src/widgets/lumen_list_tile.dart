import 'package:lumen_kit/src/foundation/lumen_pressable.dart';
import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Themed ListTile with translucent surface, soft accent border and state
/// selected highlighted by glow.
class LumenListTile extends StatelessWidget {
  /// Main text of the item.
  final String title;

  /// Auxiliary text displayed below [title].
  final String? subtitle;

  /// Optional widget displayed before text.
  final Widget? leading;

  /// Optional widget displayed at the end of the line.
  final Widget? trailing;

  /// Callback executed when touching the item.
  final VoidCallback? onTap;

  /// Callback executed on long press.
  final VoidCallback? onLongPress;

  /// Whether to apply visual selection highlighting.
  final bool selected;

  /// Highlight color override.
  ///
  /// Default: `palette.primary`.
  final Color? accentColor;

  /// Whether to reduce vertical spacing.
  final bool dense;

  /// Padding around the tile's surface and interactive area.
  ///
  /// Default: `EdgeInsets.zero`.
  final EdgeInsets contentPadding;

  /// Creates a neon list item.
  ///
  /// [title] is the main text. [subtitle], [leading], and [trailing] are
  /// optional supporting content. [onTap] and [onLongPress] are optional;
  /// with neither callback, the tile is informational and is dimmed when
  /// not selected.
  ///
  /// [selected] defaults to `false` and controls the highlight and selection
  /// semantics. [accentColor] defaults to the palette's primary color.
  /// [dense] defaults to `false` and reduces vertical spacing when true.
  /// [contentPadding] defaults to [EdgeInsets.zero] around the tile's
  /// surface and interactive area. [key] identifies the widget in the tree.
  const LumenListTile({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.accentColor,
    this.dense = false,
    this.contentPadding = .zero,
  });

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final accent = accentColor ?? p.primary;
    final disabled = onTap == null && onLongPress == null;

    // A tile without an action is informational: dim it less than a disabled
    // control (0.7 instead of kLumenDisabledOpacity).
    return Padding(
      padding: contentPadding,
      child: Opacity(
        opacity: disabled && !selected ? 0.7 : 1,
        child: LumenPressable(
          onTap: onTap,
          onLongPress: onLongPress,
          selected: selected,
          button: !disabled,
          dimWhenDisabled: false,
          borderRadius: style.radius(14),
          child: AnimatedContainer(
            duration: LumenMotion.duration(context, kLumenFastDuration),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 8 : 12),
            decoration: BoxDecoration(
              borderRadius: style.radius(14),
              color: selected
                  ? accent.withValues(alpha: 0.14)
                  : p.surface.withValues(alpha: style.surfaceAlpha(0.5)),
              border: selected
                  ? lumenAccentBorder(
                      accent.withValues(alpha: 0.6),
                      style: style,
                      palette: p,
                      width: 1,
                    )
                  : style.borderAll(color: p.surfaceOutline.outlineAlpha(0.45)),
              boxShadow: style.shadows(
                selected
                    ? <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.28),
                          blurRadius: 14,
                          spreadRadius: -3,
                        ),
                      ]
                    : null,
              ),
            ),
            child: Row(
              children: <Widget>[
                if (leading case final Widget leading) ...<Widget>[
                  leading,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      if (subtitle case final String subtitle) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing case final Widget trailing) ...<Widget>[
                  const SizedBox(width: 8),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
