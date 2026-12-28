import 'package:lumen_kit/src/foundation/lumen_tokens.dart';
import 'package:lumen_kit/src/theme/lumen_contrast.dart';
import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:lumen_kit/src/widgets/lumen_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Numeric input "− 1 +" for cart and settings.
///
/// Not to be confused with `LumenStepper`, which shows steps in a flow.
/// ```dart
/// LumenQuantityStepper(
///   value: _quantity,
///   min: 1,
///   max: 10,
///   onChanged: (int v) => setState(() => _quantity = v),
/// )
/// ```
class LumenQuantityStepper extends StatelessWidget {
  /// Current value.
  final int value;

  /// Called with the new value, already limited to [min]..[max].
  final ValueChanged<int>? onChanged;

  /// Lower value.
  ///
  /// At the very least, the "−" is disabled.
  final int min;

  /// Greater value.
  ///
  /// `null` = no limit.
  final int? max;

  /// How much each touch adds or subtracts.
  final int step;

  /// Accent override.
  ///
  /// Default: `palette.primary`.
  final Color? accentColor;

  /// Side of the − and + buttons.
  final double buttonSize;

  /// Label for screen readers (e.g.
  ///
  /// "Quantity").
  final String? semanticLabel;

  /// Formats the displayed value (e.g.: `(v) => '$v units'`).
  final String Function(int value)? format;

  /// Creates the stepper.
  ///
  /// [value] is displayed clamped to [min] and [max]; [onChanged] receives
  /// the clamped result of each adjustment. Passing `null` disables the
  /// control; the caller must update [value]. [min] defaults to 0, [max]
  /// defaults to no upper limit, and [step] defaults to 1 and must be positive.
  /// If supplied, [max] must be at least [min].
  ///
  /// [buttonSize] defaults to 36 logical pixels and [accentColor] to the
  /// palette's primary color. [format] customizes the displayed and semantic
  /// values; [semanticLabel] optionally labels the control for screen
  /// readers. [key] identifies the widget.
  const LumenQuantityStepper({
    required this.value,
    required this.onChanged,
    super.key,
    this.min = 0,
    this.max,
    this.step = 1,
    this.accentColor,
    this.buttonSize = 36,
    this.semanticLabel,
    this.format,
  }) : assert(step > 0, 'Step must be greater than 0'),
       assert(max == null || max >= min, 'Max must be greater than or equal to min');

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final s = LumenStyle.of(context);
    final accent = accentColor ?? p.primary;
    final current = _clamp(value);
    final enabled = onChanged != null;
    final canDec = enabled && current > min;
    final canInc = enabled && (max == null || current < max!);
    final dec = canDec ? () => onChanged!(_clamp(current - step)) : null;
    final inc = canInc ? () => onChanged!(_clamp(current + step)) : null;
    final text = format?.call(current) ?? '$current';

    return Semantics(
      container: true,
      enabled: enabled,
      label: semanticLabel,
      value: text,
      increasedValue: canInc
          ? (format?.call(_clamp(current + step)) ?? '${_clamp(current + step)}')
          : null,
      decreasedValue: canDec
          ? (format?.call(_clamp(current - step)) ?? '${_clamp(current - step)}')
          : null,
      onIncrease: inc,
      onDecrease: dec,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: s.radius(buttonSize / 2 + 3),
            color: p.surface.withValues(alpha: s.surfaceAlpha(0.6)),
            border: enabled
                ? lumenAccentBorder(accent.withValues(alpha: 0.5), style: s, palette: p)
                : s.borderAll(color: accent.withValues(alpha: 0.25), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LumenIconButton.ghost(
                icon: Icons.remove_rounded,
                onPressed: dec,
                accentColor: accent,
                size: buttonSize,
                iconSize: 18,
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: buttonSize),
                child: AnimatedSwitcher(
                  duration: LumenMotion.duration(context, kLumenFastDuration),
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: Tween<double>(begin: 0.7, end: 1).animate(a),
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: Text(
                    text,
                    key: ValueKey<int>(current),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: enabled ? p.textPrimary : p.textMuted,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              LumenIconButton.ghost(
                icon: Icons.add_rounded,
                onPressed: inc,
                accentColor: accent,
                size: buttonSize,
                iconSize: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _clamp(int v) {
    final low = v < min ? min : v;
    return max != null && low > max! ? max! : low;
  }
}
