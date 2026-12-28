import 'package:lumen_kit/src/foundation/lumen_action_content.dart';
import 'package:lumen_kit/src/foundation/lumen_pressable.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Visual variants of [LumenIconButton].
enum LumenIconButtonVariant {
  /// Filled with neon gradient.
  solid,

  /// Neon border with translucent background.
  outline,

  /// Only icon in accent color, without background or border.
  ghost,
}

/// Circular/square button containing just one icon, in neon style.
class LumenIconButton extends StatelessWidget {
  /// Creates an icon button in the [variant] variant.
  ///
  /// [icon] is required; a null [onPressed] disables the button. [variant]
  /// defaults to [LumenIconButtonVariant.outline]. [busy] defaults to `false`;
  /// when true it replaces the icon with a spinner and blocks presses.
  ///
  /// [accentColor] defaults to the palette's primary color for outline and
  /// ghost buttons, or its secondary shadow color for solid buttons, whose
  /// fill uses the palette's accent gradient. [size] defaults to 44,
  /// [iconSize] to 20, and [shape] to [LumenIconButtonShape.circle].
  /// [tooltip], if supplied, provides the tooltip and accessibility label;
  /// otherwise [semanticLabel] can label the button. [key] identifies it.
  const LumenIconButton({
    required this.icon,
    required this.onPressed,
    super.key,
    this.variant = LumenIconButtonVariant.outline,
    this.tooltip,
    this.busy = false,
    this.accentColor,
    this.size = 44,
    this.iconSize = 20,
    this.shape = LumenIconButtonShape.circle,
    this.semanticLabel,
  });

  /// Shortcut for [LumenIconButtonVariant.solid].
  ///
  /// [icon] is required; a null [onPressed] disables the button. [busy]
  /// defaults to `false` and shows a spinner while blocking presses when true.
  /// The fill uses the palette's accent gradient; [accentColor] overrides
  /// the shadow color, which defaults to the palette's secondary color.
  /// [size] defaults to 44, [iconSize] to 20, and [shape] to
  /// [LumenIconButtonShape.circle]. [tooltip], if supplied, provides the
  /// tooltip and accessibility label; otherwise [semanticLabel] can label
  /// the button. [key] identifies it in the tree.
  const LumenIconButton.solid({
    required this.icon,
    required this.onPressed,
    super.key,
    this.tooltip,
    this.busy = false,
    this.accentColor,
    this.size = 44,
    this.iconSize = 20,
    this.shape = LumenIconButtonShape.circle,
    this.semanticLabel,
  }) : variant = LumenIconButtonVariant.solid;

  /// Shortcut for [LumenIconButtonVariant.ghost].
  ///
  /// [icon] is required; a null [onPressed] disables the button. [busy]
  /// defaults to `false` and shows a spinner while blocking presses when true.
  /// [accentColor] colors the icon and defaults to the palette's primary
  /// color. [size] defaults to 44, [iconSize] to 20, and [shape] to
  /// [LumenIconButtonShape.circle]. [tooltip], if supplied, provides the
  /// tooltip and accessibility label; otherwise [semanticLabel] can label
  /// the button. [key] identifies it in the tree.
  const LumenIconButton.ghost({
    required this.icon,
    required this.onPressed,
    super.key,
    this.tooltip,
    this.busy = false,
    this.accentColor,
    this.size = 44,
    this.iconSize = 20,
    this.shape = LumenIconButtonShape.circle,
    this.semanticLabel,
  }) : variant = LumenIconButtonVariant.ghost;

  /// Icon displayed on the button.
  final IconData icon;

  /// Callback executed when touching the button.
  /// When `null`, the button is visually disabled.
  final VoidCallback? onPressed;

  /// Visual variant applied to the button.
  final LumenIconButtonVariant variant;

  /// Optional message displayed on a [Tooltip].
  final String? tooltip;

  /// Whether to show a progress indicator and disable the button.
  final bool busy;

  /// Accent override for the outline, ghost icon, or solid shadow.
  ///
  /// Outline and ghost buttons default to the primary palette color. Solid
  /// buttons default to the secondary shadow color and take their fill from
  /// the palette's accent gradient and the active style.
  ///
  /// On light palettes, outline and ghost colors are darkened when needed to
  /// stay readable.
  final Color? accentColor;

  /// Size of the total area (width = height).
  final double size;

  /// Icon or progress indicator size.
  final double iconSize;

  /// Button shape: circle or rounded square.
  final LumenIconButtonShape shape;

  /// Label for screen readers when there is no [tooltip].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final enabled = onPressed != null && !busy;
    final accent = accentColor ?? palette.primary;

    final radius = switch (shape) {
      LumenIconButtonShape.circle => style.radius(size / 2),
      LumenIconButtonShape.rounded => style.radius(12),
    };

    final fill = variant == LumenIconButtonVariant.solid
        ? style.fill(palette.accentGradient)
        : null;
    final fg = fill == null
        ? lumenReadableAccent(accent, palette)
        : lumenContrastingForeground(fill.colors, backdrop: palette.surface, palette: palette);

    final Widget content = Center(
      child: LumenActionContent(
        color: fg,
        icon: icon,
        busy: busy,
        iconSize: iconSize,
        spinnerSize: iconSize,
      ),
    );

    final body = switch (variant) {
      LumenIconButtonVariant.solid => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: fill,
          borderRadius: radius,
          boxShadow: style.shadows(
            enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: (accentColor ?? palette.secondary).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
        ),
        child: content,
      ),
      LumenIconButtonVariant.outline => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: style.surfaceAlpha(0.35)),
          borderRadius: radius,
          border: lumenAccentBorder(accent.withValues(alpha: 0.85), style: style, palette: palette),
          boxShadow: style.shadows(
            enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
        ),
        child: content,
      ),
      LumenIconButtonVariant.ghost => SizedBox(width: size, height: size, child: content),
    };

    final Widget interactive = LumenPressable(
      onTap: onPressed,
      enabled: !busy,
      borderRadius: radius,
      // When a tooltip is present, Tooltip already announces the message.
      semanticLabel: tooltip == null ? semanticLabel : null,
      child: body,
    );

    return tooltip == null ? interactive : Tooltip(message: tooltip, child: interactive);
  }
}

/// [LumenIconButton] format.
enum LumenIconButtonShape {
  /// Uses half the button size as the base radius before style scaling.
  circle,

  /// Square button with rounded corners.
  rounded,
}
