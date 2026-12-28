import 'package:lumen_kit/src/foundation/lumen_decorations.dart';
import 'package:lumen_kit/src/foundation/lumen_labeled.dart';
import 'package:lumen_kit/src/foundation/lumen_pressable.dart';
import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Square checkbox with accent border and gradient marker when active.
class LumenCheckbox extends StatelessWidget {
  /// Creates a neon checkbox.
  ///
  /// [value] is controlled by the caller; [onChanged] receives the next
  /// value, or disables the checkbox when null. [tristate] defaults to false;
  /// when true, null represents the indeterminate state. [label] is optional,
  /// and [accentColor] defaults to the palette's primary color.
  /// [key] identifies the widget in the tree.
  const LumenCheckbox({
    required this.value,
    required this.onChanged,
    super.key,
    this.accentColor,
    this.label,
    this.tristate = false,
  });

  /// Current value of the checkbox.
  /// When [tristate] is `true`, `null` represents the indeterminate state.
  final bool? value;

  /// Callback called with the next value when touching the checkbox.
  /// When `null`, the checkbox is visually disabled.
  final ValueChanged<bool?>? onChanged;

  /// Highlight color override.
  ///
  /// Default: `palette.primary`.
  final Color? accentColor;

  /// Optional text displayed next to the checkbox.
  final String? label;

  /// Whether to switch between `false`, `true` and `null`.
  final bool tristate;

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final style = LumenStyle.of(context);
    final accent = accentColor ?? p.primary;
    final disabled = onChanged == null;
    final isChecked = value == true;
    final isIndeterminate = value == null && tristate;

    // false → true → null (tristate) → false.
    void toggle() => onChanged!(switch (value) {
      false => true,
      true => tristate ? null : false,
      null => false,
    });

    final fill = isChecked || isIndeterminate
        ? style.fill(LumenDecorations.accent(p, accent))
        : null;
    final markColor = fill == null
        ? p.textPrimary
        : lumenContrastingForeground(fill.colors, backdrop: p.surface, palette: p);

    final Widget box = AnimatedContainer(
      duration: LumenMotion.duration(context, kLumenFastDuration),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        borderRadius: style.radius(6),
        gradient: fill,
        color: (isChecked || isIndeterminate)
            ? null
            : p.surface.withValues(alpha: style.surfaceAlpha(0.7)),
        border: (isChecked || isIndeterminate)
            ? lumenAccentBorder(accent, style: style, palette: p)
            : style.borderAll(
                color: p.surfaceOutline.outlineAlpha(0.9),
                width: 1.2,
                minOpacity: kLumenControlBorderOpacity,
              ),
        boxShadow: style.shadows(
          (isChecked || isIndeterminate)
              ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.45),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
      ),
      child: isIndeterminate
          ? Center(child: Container(width: 10, height: 2, color: markColor))
          : isChecked
          ? Icon(Icons.check_rounded, size: 16, color: markColor)
          : null,
    );

    return LumenPressable(
      onTap: disabled ? null : toggle,
      borderRadius: style.radius(6),
      checked: isChecked,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: LumenLabeled(control: box, label: label, enabled: !disabled),
      ),
    );
  }
}
