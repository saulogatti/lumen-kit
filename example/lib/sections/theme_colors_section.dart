import 'package:lumen_kit/components.dart';
import 'package:material_ui/material_ui.dart';

/// Colors chosen for the gallery theme: a kit preset or custom accents.
@immutable
class GalleryColors {
  /// Preset used while [isCustom] is false.
  final LumenPreset preset;

  /// Whether the custom accents replace [preset].
  final bool isCustom;

  /// Custom primary accent.
  final Color primary;

  /// Custom secondary accent, or null to derive it from [primary].
  final Color? secondary;

  /// Custom tertiary accent, or null to derive it from the other accents.
  final Color? tertiary;

  /// Creates a color selection, which starts on the neon preset.
  const GalleryColors({
    this.preset = LumenPreset.neon,
    this.isCustom = false,
    this.primary = const Color(0xFF00BFA5),
    this.secondary,
    this.tertiary,
  });

  /// Returns the same custom accents with [preset] active.
  GalleryColors withPreset(LumenPreset preset) =>
      GalleryColors(preset: preset, primary: primary, secondary: secondary, tertiary: tertiary);

  /// Returns a custom selection with exactly these accents.
  ///
  /// A null [secondary] or [tertiary] is derived by [LumenPalette.fromSeed].
  GalleryColors withCustom({
    required Color primary,
    required Color? secondary,
    required Color? tertiary,
  }) => GalleryColors(
    preset: preset,
    isCustom: true,
    primary: primary,
    secondary: secondary,
    tertiary: tertiary,
  );

  /// Generates the palette of the active selection.
  LumenPalette palette({required Brightness brightness}) => isCustom
      ? LumenPalette.fromSeed(
          primary: primary,
          secondary: secondary,
          tertiary: tertiary,
          brightness: brightness,
        )
      : preset.palette(brightness: brightness);
}

/// Picks the gallery colors from the kit presets or from custom accents.
class ThemeColorsSection extends StatelessWidget {
  /// Current selection.
  final GalleryColors value;

  /// Called with the new selection.
  final ValueChanged<GalleryColors> onChanged;

  /// Creates the color controls.
  const ThemeColorsSection({required this.value, required this.onChanged, super.key});

  void _custom({required Color? secondary, required Color? tertiary, Color? primary}) => onChanged(
    value.withCustom(primary: primary ?? value.primary, secondary: secondary, tertiary: tertiary),
  );

  @override
  Widget build(BuildContext context) {
    final p = LumenThemeExt.of(context).palette;
    final secondary = value.secondary;
    final tertiary = value.tertiary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final LumenPreset preset in LumenPreset.values)
              LumenTag(
                label: preset.name,
                color: preset.primary,
                icon: !value.isCustom && value.preset == preset ? Icons.check_rounded : null,
                onTap: () => onChanged(value.withPreset(preset)),
              ),
            LumenTag(
              label: 'custom',
              color: value.primary,
              icon: value.isCustom ? Icons.check_rounded : Icons.palette_outlined,
              onTap: () => _custom(secondary: secondary, tertiary: tertiary),
            ),
          ],
        ),
        if (value.isCustom) ...<Widget>[
          _AccentField(
            label: 'Primary',
            value: value.primary,
            derived: p.primary,
            onChanged: (color) => _custom(primary: color, secondary: secondary, tertiary: tertiary),
          ),
          _AccentField(
            label: 'Secondary',
            value: secondary,
            derived: p.secondary,
            onChanged: (color) => _custom(secondary: color, tertiary: tertiary),
            onReset: () => _custom(secondary: null, tertiary: tertiary),
          ),
          _AccentField(
            label: 'Tertiary',
            value: tertiary,
            derived: p.tertiary,
            onChanged: (color) => _custom(secondary: secondary, tertiary: color),
            onReset: () => _custom(secondary: secondary, tertiary: null),
          ),
        ],
      ],
    );
  }
}

/// Color field that shows the derived accent until a color is picked.
class _AccentField extends StatelessWidget {
  final String label;
  final Color? value;
  final Color derived;
  final ValueChanged<Color> onChanged;
  final VoidCallback? onReset;

  const _AccentField({
    required this.label,
    required this.value,
    required this.derived,
    required this.onChanged,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: <Widget>[
      Expanded(
        child: LumenColorField(
          label: value == null ? '$label (automatic)' : label,
          title: label,
          value: value,
          // Tints the empty field and seeds the picker with the derived color.
          accentColor: derived,
          swatches: <Color>[for (final LumenPreset preset in LumenPreset.values) preset.primary],
          onChanged: onChanged,
        ),
      ),
      if (value != null && onReset != null)
        LumenIconButton.ghost(
          icon: Icons.restart_alt_rounded,
          tooltip: 'Use automatic color: $label',
          onPressed: onReset,
        ),
    ],
  );
}
