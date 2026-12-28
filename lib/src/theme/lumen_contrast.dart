import 'dart:math' as math;
import 'dart:ui' show ColorSpace;

import 'package:lumen_kit/src/theme/lumen_palette.dart';
import 'package:lumen_kit/src/theme/lumen_style.dart';
import 'package:material_ui/material_ui.dart';

/// Contrast target for borders that identify a control. WCAG asks for 3:1; the
/// margin covers fields drawn over a background slightly darker than `surface`.
const double _controlBorderContrast = 3.2;

/// Contrast target for containers, such as cards. Their border only groups
/// content, so it may be lighter than the one of a control.
const double _containerBorderContrast = 2;

/// Whether [palette] draws on a light surface, where pale accents disappear.
bool lumenIsLight(LumenPalette palette) => palette.surface.computeLuminance() >= 0.5;

/// Returns [color] when it is readable as a control border on the surface of
/// [palette], or the closest mix with `textPrimary` that is.
///
/// Only light surfaces are corrected: pale accents disappear there, while on
/// dark ones they already stand out. The mix keeps a tint of [color].
///
/// Set [container] when the border only groups content and may be lighter.
Color lumenVisibleBorder(Color color, LumenPalette palette, {bool container = false}) =>
    _visibleOnLight(
      color,
      palette,
      palette.surface,
      container ? _containerBorderContrast : _controlBorderContrast,
    );

/// Returns [accent] when it reaches 4.5:1 as text on a light palette, or the
/// closest mix with `textPrimary` that does. Dark palettes keep [accent].
///
/// [fill] is the translucent color behind the text, painted over `surface`.
/// Without it, the text is checked against the darker page background.
Color lumenReadableAccent(Color accent, LumenPalette palette, {Color? fill}) =>
    _accentOn(accent, palette, fill, _textContrast);

/// Like [lumenReadableAccent], for an icon without text, which needs 3:1.
Color lumenVisibleIcon(Color accent, LumenPalette palette, {Color? fill}) =>
    _accentOn(accent, palette, fill, _controlBorderContrast);

Color _accentOn(Color accent, LumenPalette palette, Color? fill, double contrast) =>
    _visibleOnLight(
      accent,
      palette,
      fill == null ? palette.backgroundDeep : Color.alphaBlend(fill, palette.surface),
      contrast,
    );

/// [LumenStyle.borderAll] for an accent border, corrected on light palettes.
///
/// The contrast is checked after [style] applies its opacity: 3:1 for
/// controls, or 2:1 when it is only a [container].
Border lumenAccentBorder(
  Color color, {
  required LumenStyle style,
  required LumenPalette palette,
  double width = 1.2,
  bool container = false,
}) {
  final border = style.borderAll(color: color, width: width);
  if (style.borderScale == 0) return border;
  final painted = border.top.color;
  final visible = lumenVisibleBorder(painted, palette, container: container);
  return visible == painted ? border : Border.all(color: visible, width: border.top.width);
}

Color _visibleOnLight(Color color, LumenPalette palette, Color backdrop, double contrast) {
  // A fully transparent color hides something on purpose.
  if (color.a == 0 || !lumenIsLight(palette)) return color;

  final surface = backdrop.withValues(alpha: 1, colorSpace: ColorSpace.sRGB);
  final background = surface.computeLuminance();
  final base = color.withValues(colorSpace: ColorSpace.sRGB);
  final ink = palette.textPrimary.withValues(alpha: 1, colorSpace: ColorSpace.sRGB);
  const steps = 40;
  for (var i = 0; i < steps; i++) {
    final candidate = Color.lerp(base, ink, i / steps)!;
    final painted = Color.alphaBlend(candidate, surface).computeLuminance();
    if ((background + 0.05) / (painted + 0.05) >= contrast) {
      return i == 0 ? color : candidate;
    }
  }
  return ink;
}

/// Contrast target for text (WCAG AA).
const double _textContrast = 4.5;

/// Resolves [gradient] with [style] and picks a text color readable on it.
///
/// When no single color reaches 4.5:1 along the whole gradient, the stops move toward the
/// first one just enough for the text to be readable. A solid color always has
/// a foreground above 4.5:1, so the search ends.
({Gradient fill, Color foreground}) lumenReadableFill(
  LinearGradient gradient, {
  required LumenStyle style,
  required LumenPalette palette,
}) {
  const steps = 20;
  final first = gradient.colors.first;
  for (var i = 0; ; i++) {
    final fill = style.fill(
      i == 0
          ? gradient
          : LinearGradient(
              begin: gradient.begin,
              end: gradient.end,
              stops: gradient.stops,
              colors: <Color>[
                for (final Color stop in gradient.colors) Color.lerp(stop, first, i / steps)!,
              ],
            ),
    )!;
    final foreground = lumenContrastingForeground(
      fill.colors,
      backdrop: palette.surface,
      palette: palette,
    );
    if (i == steps ||
        _minimumContrast(foreground, _flatten(fill.colors, palette.surface)) >= _textContrast) {
      return (fill: fill, foreground: foreground);
    }
  }
}

/// Opaque colors painted over [backdrop] by a gradient with the stops [fills].
///
/// Includes colors between the stops: interpolation in sRGB can be darker than
/// both ends, as in red to green.
List<Color> _flatten(List<Color> fills, Color backdrop) {
  final surface = backdrop.withValues(colorSpace: ColorSpace.sRGB);
  final stops = <Color>[for (final fill in fills) fill.withValues(colorSpace: ColorSpace.sRGB)];
  const samples = 16;
  return <Color>[
    for (var i = 0; i < stops.length; i++) ...<Color>[
      Color.alphaBlend(stops[i], surface),
      if (i + 1 < stops.length && stops[i] != stops[i + 1])
        for (var j = 1; j < samples; j++)
          Color.alphaBlend(Color.lerp(stops[i], stops[i + 1], j / samples)!, surface),
    ],
  ];
}

/// Lowest contrast of [foreground] across opaque [backgrounds].
double _minimumContrast(Color foreground, List<Color> backgrounds) {
  final ink = foreground.withValues(colorSpace: ColorSpace.sRGB);
  var minimum = double.infinity;
  for (final background in backgrounds) {
    final bg = background.computeLuminance();
    final fg = Color.alphaBlend(ink, background).computeLuminance();
    minimum = math.min(minimum, (math.max(bg, fg) + 0.05) / (math.min(bg, fg) + 0.05));
  }
  return minimum;
}

/// Picks the foreground with the strongest minimum contrast across the fills,
/// taken as consecutive gradient stops, including the colors between them.
/// Prefers palette tones when they reach 4.5:1. Without a palette, compares
/// black and white. Translucent fills are evaluated over [backdrop].
Color lumenContrastingForeground(
  List<Color> fills, {
  required Color backdrop,
  LumenPalette? palette,
}) {
  final backgrounds = _flatten(fills, backdrop);
  double score(Color foreground) => _minimumContrast(foreground, backgrounds);

  var best = Colors.black;
  var bestScore = 0.0;
  if (palette != null) {
    final deep = score(palette.backgroundDeep);
    final text = score(palette.textPrimary);
    best = deep >= text ? palette.backgroundDeep : palette.textPrimary;
    bestScore = math.max(deep, text);
    if (bestScore >= _textContrast) return best;
  }
  for (final neutral in <Color>[Colors.black, Colors.white]) {
    final neutralScore = score(neutral);
    if (neutralScore > bestScore) {
      best = neutral;
      bestScore = neutralScore;
    }
  }
  return best;
}
