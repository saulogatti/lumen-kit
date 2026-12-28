import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_kit/lumen_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Material uses the custom accents and contrasting foregrounds', () {
    for (final brightness in Brightness.values) {
      final theme = AppTheme.fromSeed(
        primary: const Color(0xFFFF6F00),
        secondary: Colors.black,
        tertiary: const Color(0xFF008000),
        danger: Colors.white,
        brightness: brightness,
      );
      final scheme = theme.colorScheme;
      expect(scheme.tertiary, const Color(0xFF008000));
      for (final (fill, foreground) in [
        (scheme.primary, scheme.onPrimary),
        (scheme.secondary, scheme.onSecondary),
        (scheme.tertiary, scheme.onTertiary),
        (scheme.error, scheme.onError),
      ]) {
        final a = fill.computeLuminance() + 0.05;
        final b = foreground.computeLuminance() + 0.05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
      }
    }
  });

  group('LumenPalette', () {
    test('defaultDark mantém exatamente os tokens de AppColors', () {
      final p = LumenPalette.defaultDark();
      expect(p.primary, AppColors.accentCyan);
      expect(p.secondary, AppColors.accentMagenta);
      expect(p.tertiary, AppColors.accentBlue);
      expect(p.accentGradient, AppColors.accentGradient);
      expect(p.backgroundGradient, AppColors.backgroundGradient);
    });

    test('fromSeed deriva accents e gradientes da cor informada', () {
      const green = Color(0xFF39FF14);
      final p = LumenPalette.fromSeed(primary: green);
      expect(p.primary, green);
      expect(p.secondary, isNot(green));
      expect(p.accentGradient.colors, <Color>[p.primary, p.tertiary, p.secondary]);
      expect(p.backgroundDeep.computeLuminance(), lessThan(0.01));

      final light = LumenPalette.fromSeed(primary: green, brightness: Brightness.light);
      expect(light.backgroundDeep.computeLuminance(), greaterThan(0.8));
      expect(light.textPrimary.computeLuminance(), lessThan(0.05));
    });

    test('fromSeed escurece o laranja e respeita a secundária explícita', () {
      const orange = Color(0xFFFF6F00);
      for (final brightness in Brightness.values) {
        final theme = AppTheme.fromSeed(primary: orange, brightness: brightness);
        final palette = theme.extension<LumenThemeExt>()!.palette;
        expect(palette.secondary.toARGB32(), 0xFFCC5900);
        expect(palette.tertiary.toARGB32(), 0xFFE66400);
      }

      const blue = Color(0xFF0000FF);
      final custom = LumenPalette.fromSeed(primary: orange, secondary: blue);
      expect(custom.secondary.toARGB32(), blue.toARGB32());
    });

    test('copyWith recalcula o gradiente quando um accent muda', () {
      final p = LumenPalette.defaultDark().copyWith(primary: const Color(0xFFFF8A00));
      expect(p.accentGradient.colors.first, const Color(0xFFFF8A00));
      expect(p.backgroundGradient, AppColors.backgroundGradient);
    });

    // Os aliases depreciados (accentCyan…) ficam em lumen_deprecated_aliases_test.dart.

    test('copyWith sem trocar accent nem fundo preserva gradientes customizados', () {
      const accent = LinearGradient(colors: <Color>[Color(0xFF000001), Color(0xFF000002)]);
      const background = LinearGradient(colors: <Color>[Color(0xFF000003), Color(0xFF000004)]);
      final p = LumenPalette.defaultDark()
          .copyWith(accentGradient: accent, backgroundGradient: background)
          .copyWith(surface: const Color(0xFF101010));
      expect(p.surface, const Color(0xFF101010));
      expect(p.primary, AppColors.accentCyan);
      expect(p.accentGradient, accent);
      expect(p.backgroundGradient, background);
    });

    test('light() usa contorno translúcido e fundo claro', () {
      final p = LumenPalette.light();
      expect(p.surfaceOutline.a, lessThan(0.2));
      expect(p.backgroundGradient.colors.first.computeLuminance(), greaterThan(0.8));
    });
  });

  testWidgets('widgets seguem a paleta do tema, não AppColors', (tester) async {
    const orange = Color(0xFFFF8A00);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromSeed(primary: orange),
        home: const Scaffold(
          body: LumenAnimatedGridBackground(
            child: Column(
              children: <Widget>[
                LumenStatusChip(label: 'info', tone: LumenStatusTone.info),
                LumenCard(child: Text('card')),
                LumenTextField(label: 'nome', icon: Icons.person, onChanged: _ignore),
              ],
            ),
          ),
        ),
      ),
    );

    final chipLabel = tester.widget<Text>(find.text('info'));
    expect(chipLabel.style?.color, orange);
    final fieldIcon = tester.widget<Icon>(find.byIcon(Icons.person));
    expect(fieldIcon.color, orange);
  });
  group('LumenPalette.fromSeed with danger color', () {
    Color hsl(double hue, double saturation, double lightness, [double alpha = 1]) =>
        HSLColor.fromAHSL(alpha, hue, saturation, lightness).toColor();

    Color boosted(Color danger) {
      final parsed = HSLColor.fromColor(danger);
      return parsed.withSaturation(parsed.saturation * 1.2).toColor();
    }

    test('keeps the default semantic colors when none are provided', () {
      final p = LumenPalette.fromSeed(primary: const Color(0xFF000000));
      expect(p.danger, AppColors.danger);
      expect(p.success, AppColors.success);
      expect(p.warning, AppColors.warning);
      final p2 = LumenPalette.fromSeed(
        primary: const Color(0xFF000000),
        brightness: Brightness.light,
      );
      expect(p2.danger, AppColors.dangerLight);
      expect(p2.success, AppColors.successLight);
      expect(p2.warning, AppColors.warningLight);
    });

    test('default light danger reaches AA contrast on the light surface', () {
      double contrast(Color a, Color b) {
        final la = a.computeLuminance();
        final lb = b.computeLuminance();
        return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
      }

      final light = LumenPalette.light();
      expect(light.danger, AppColors.dangerLight);
      expect(contrast(light.danger, light.surface), greaterThanOrEqualTo(4.5));
      for (final hue in <double>[0, 60, 120, 180, 240, 300]) {
        final p = LumenPalette.fromSeed(primary: hsl(hue, 0.9, 0.5), brightness: Brightness.light);
        expect(contrast(p.danger, p.surface), greaterThanOrEqualTo(4.5), reason: 'hue $hue');
      }
      expect(LumenPalette.defaultDark().danger, AppColors.danger);
    });

    test('keeps a custom danger as given in light mode', () {
      final custom = hsl(200, 0.9, 0.7);
      final p = LumenPalette.fromSeed(
        primary: hsl(0, 0.9, 0.5),
        brightness: Brightness.light,
        danger: custom,
      );
      expect(p.danger, custom);
    });

    test('AppTheme.fromSeed passes the semantic colors to the palette', () {
      final success = hsl(120, 0.7, 0.4);
      final warning = hsl(40, 0.9, 0.4);
      final danger = hsl(0, 0.9, 0.4);
      final theme = AppTheme.fromSeed(
        primary: hsl(200, 0.8, 0.5),
        brightness: Brightness.light,
        success: success,
        warning: warning,
        danger: danger,
      );
      final p = theme.extension<LumenThemeExt>()!.palette;
      expect(p.success, success);
      expect(p.warning, warning);
      expect(p.danger, danger);
      expect(theme.colorScheme.error, danger);
    });

    test('does not boost the default danger when primary sits on the same hue', () {
      final primary = hsl(HSLColor.fromColor(AppColors.danger).hue, 0.8, 0.5);
      expect(LumenPalette.fromSeed(primary: primary).danger, AppColors.danger);
    });

    test('boosts a dull danger within 30 degrees of primary by 20%', () {
      final primary = hsl(200, 0.8, 0.5);
      final danger = hsl(220, 0.4, 0.45, 0.9);
      final success = hsl(120, 0.7, 0.5, 0.6);
      final warning = hsl(40, 0.7, 0.5, 0.6);
      final p = LumenPalette.fromSeed(
        primary: primary,
        danger: danger,
        success: success,
        warning: warning,
      );
      expect(p.danger, boosted(danger));
      expect(p.success, success);
      expect(p.warning, warning);
    });

    test('leaves danger at or above 50% saturation unchanged', () {
      final primary = hsl(200, 0.8, 0.5);
      final atHalf = hsl(210, 0.5, 0.45);
      final vivid = hsl(210, 0.8, 0.45, 0.6);
      expect(LumenPalette.fromSeed(primary: primary, danger: atHalf).danger, atHalf);
      expect(LumenPalette.fromSeed(primary: primary, danger: vivid).danger, vivid);
    });

    test('leaves a dull danger outside the 30 degree arc unchanged', () {
      final primary = hsl(0, 0.8, 0.5);
      final opposite = hsl(240, 0.2, 0.45);
      final justOutside = hsl(30, 0.2, 0.45);
      expect(LumenPalette.fromSeed(primary: primary, danger: opposite).danger, opposite);
      expect(LumenPalette.fromSeed(primary: primary, danger: justOutside).danger, justOutside);
    });

    test('measures the shorter hue arc across the 0 degree boundary', () {
      final primary = hsl(350, 0.8, 0.5);
      final across = hsl(10, 0.25, 0.4);
      final otherWay = hsl(330, 0.25, 0.4);
      final far = hsl(200, 0.25, 0.4);
      expect(LumenPalette.fromSeed(primary: primary, danger: across).danger, boosted(across));
      expect(LumenPalette.fromSeed(primary: primary, danger: otherWay).danger, boosted(otherWay));
      expect(LumenPalette.fromSeed(primary: primary, danger: far).danger, far);
    });
  });
  group('resolução do tema', () {
    setUp(_seen.clear);

    testWidgets('sem nada registrado, tema escuro cai na paleta escura padrão', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const _Probe(),
        ),
      );
      expect(_seen.last, LumenPalette.defaultDark().primary);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.light),
          home: const _Probe(),
        ),
      );
      expect(_seen.last, LumenPalette.light().primary);
    });

    testWidgets('LumenScope só reconstrói dependentes quando paleta ou estilo mudam', (
      tester,
    ) async {
      final teal = LumenPalette.fromSeed(primary: const Color(0xFF009688));
      final pink = LumenPalette.fromSeed(primary: const Color(0xFFE91E63));
      Widget scoped(LumenPalette p, [LumenStyle s = LumenStyle.neon]) => MaterialApp(
        home: LumenScope(palette: p, style: s, child: const _Probe()),
      );

      await tester.pumpWidget(scoped(teal));
      expect(_seen, <Color>[teal.primary]);

      await tester.pumpWidget(scoped(teal));
      expect(_seen, hasLength(1), reason: 'mesma paleta e estilo: não notifica');

      await tester.pumpWidget(scoped(pink));
      expect(_seen.last, pink.primary);

      await tester.pumpWidget(scoped(pink, LumenStyle.flat));
      expect(_seen, hasLength(3));
    });

    test('LumenThemeExt.copyWith troca só o que foi pedido', () {
      final base = LumenThemeExt(palette: LumenPalette.defaultDark());
      final flat = base.copyWith(style: LumenStyle.flat);
      expect(flat.palette, same(base.palette));
      expect(flat.style, LumenStyle.flat);

      final light = base.copyWith(palette: LumenPalette.light());
      expect(light.style, same(base.style));
      expect(light.palette.primary, LumenPalette.light().primary);
    });

    test('AppTheme.dark e AppTheme.light registram a paleta padrão', () {
      final dark = AppTheme.dark;
      expect(dark.brightness, Brightness.dark);
      expect(dark.extension<LumenThemeExt>()!.palette.primary, LumenPalette.defaultDark().primary);

      final light = AppTheme.light;
      expect(light.brightness, Brightness.light);
      expect(light.extension<LumenThemeExt>()!.palette.primary, LumenPalette.light().primary);
    });
  });
}

/// Cores que [_Probe] leu a cada build.
final List<Color> _seen = <Color>[];

void _ignore(String _) {}

/// Reads the context palette; `const` limits rebuilds to dependency changes.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    _seen.add(LumenThemeExt.of(context).palette.primary);
    return const SizedBox();
  }
}
