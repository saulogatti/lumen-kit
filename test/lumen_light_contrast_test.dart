import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_kit/lumen_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets/_harness.dart';

const Map<String, Color> _seeds = <String, Color>{
  'azul': Color(0xFF2196F3),
  'verde': Color(0xFF4CAF50),
  'laranja': Color(0xFFFF9800),
  'roxo': Color(0xFF9C27B0),
  'vermelho': Color(0xFFF44336),
  'índigo': Color(0xFF3F51B5),
  'amarelo': Color(0xFFFFEB3B),
};

const Map<String, LumenStyle> _styles = <String, LumenStyle>{
  'neon': LumenStyle.neon,
  'flat': LumenStyle.flat,
};

final Map<String, LumenPalette> _light = <String, LumenPalette>{
  'light()': LumenPalette.light(),
  for (final MapEntry(:key, :value) in _seeds.entries)
    '$key claro': LumenPalette.fromSeed(primary: value, brightness: Brightness.light),
};

final Map<String, LumenPalette> _dark = <String, LumenPalette>{
  'defaultDark()': LumenPalette.defaultDark(),
  for (final MapEntry(:key, :value) in _seeds.entries)
    '$key escuro': LumenPalette.fromSeed(primary: value),
  // The middle of this gradient is darker than both ends.
  'vermelho e verde': LumenPalette.fromSeed(
    primary: const Color(0xFFFF0000),
    secondary: const Color(0xFF009900),
  ),
};

/// Contrast of [color] painted over an opaque [background].
double _contrast(Color color, Color background) {
  final a = Color.alphaBlend(color, background).computeLuminance() + 0.05;
  final b = background.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

BoxDecoration _decorationIn(WidgetTester tester, Finder widget) =>
    tester
            .widget<AnimatedContainer>(
              find.descendant(of: widget, matching: find.byType(AnimatedContainer)).first,
            )
            .decoration!
        as BoxDecoration;

/// Lowest contrast along the whole gradient, not only on its two stops.
double _worst(Color foreground, BoxDecoration fill) {
  final colors = fill.gradient!.colors;
  expect(colors, hasLength(2));
  return <double>[
    for (var i = 0; i <= 50; i++)
      _contrast(foreground, Color.lerp(colors.first, colors.last, i / 50)!),
  ].reduce((a, b) => a < b ? a : b);
}

void main() {
  for (final MapEntry(key: styleName, value: style) in _styles.entries) {
    for (final MapEntry(key: name, value: palette) in _light.entries) {
      testWidgets('$name em $styleName: contornos em repouso chegam a 3:1', (tester) async {
        await pumpBare(
          tester,
          LumenScope(
            palette: palette,
            style: style,
            child: Column(
              children: <Widget>[
                LumenCheckbox(value: false, onChanged: (_) {}),
                LumenRadio<int>(value: 1, groupValue: 0, onChanged: (_) {}),
                LumenSwitch(value: false, onChanged: (_) {}),
                LumenTextField(label: 'nome', onChanged: (_) {}),
                LumenSearchBar(onChanged: (_) {}),
                LumenDropdown<int>(
                  value: 1,
                  items: const <LumenDropdownItem<int>>[LumenDropdownItem(value: 1, label: 'um')],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        );

        for (final type in <Type>[LumenCheckbox, LumenRadio<int>, LumenSwitch]) {
          final color = (_decorationIn(tester, find.byType(type)).border! as Border).top.color;
          expect(_contrast(color, palette.surface), greaterThanOrEqualTo(3), reason: '$type');
          expect(color.a, lessThanOrEqualTo(0.5 + 0.001), reason: '$type não vira preto sólido');
          expect(HSLColor.fromColor(color).saturation, lessThan(0.15), reason: '$type neutro');
        }

        final fields = tester.widgetList<InputDecorator>(find.byType(InputDecorator)).toList();
        expect(fields, hasLength(3));
        for (final field in fields) {
          for (final border in <InputBorder>[
            field.decoration.enabledBorder!,
            field.decoration.focusedBorder!,
          ]) {
            expect(_contrast(border.borderSide.color, palette.surface), greaterThanOrEqualTo(3));
          }
        }
      });
    }

    for (final MapEntry(key: name, value: palette) in <String, LumenPalette>{
      ..._light,
      ..._dark,
    }.entries) {
      testWidgets('$name em $styleName: marca legível sobre o accent', (tester) async {
        await pumpBare(
          tester,
          LumenScope(
            palette: palette,
            style: style,
            child: Column(
              children: <Widget>[
                LumenCheckbox(value: true, onChanged: (_) {}),
                LumenCheckbox(
                  key: const ValueKey<String>('mixed'),
                  value: null,
                  tristate: true,
                  onChanged: (_) {},
                ),
                LumenSegmentedControl(
                  items: const <LumenTabItem>[
                    LumenTabItem(label: 'Dia', icon: Icons.today),
                    LumenTabItem(label: 'Mês'),
                  ],
                  selectedIndex: 0,
                  onChanged: (_) {},
                ),
                const LumenStepper(
                  steps: <LumenStep>[
                    LumenStep(title: 'A'),
                    LumenStep(title: 'B'),
                    LumenStep(title: 'C'),
                  ],
                  currentStep: 1,
                ),
              ],
            ),
          ),
        );

        final checkbox = find.byType(LumenCheckbox).first;
        final check = tester.widget<Icon>(
          find.descendant(of: checkbox, matching: find.byIcon(Icons.check_rounded)),
        );
        expect(_worst(check.color!, _decorationIn(tester, checkbox)), greaterThanOrEqualTo(3));

        final mixed = find.byKey(const ValueKey<String>('mixed'));
        final bar = tester.widget<Container>(
          find.descendant(
            of: find.descendant(of: mixed, matching: find.byType(Center)),
            matching: find.byType(Container),
          ),
        );
        expect(_worst(bar.color!, _decorationIn(tester, mixed)), greaterThanOrEqualTo(3));

        final segments = find.byType(LumenSegmentedControl);
        final segmentFill = _decorationIn(tester, segments);
        expect(
          _worst(tester.widget<Text>(find.text('Dia')).style!.color!, segmentFill),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _worst(tester.widget<Icon>(find.byIcon(Icons.today)).color!, segmentFill),
          greaterThanOrEqualTo(3),
        );

        final stepper = find.byType(LumenStepper);
        final stepFill = _decorationIn(tester, stepper);
        final stepCheck = tester.widget<Icon>(
          find.descendant(of: stepper, matching: find.byIcon(Icons.check_rounded)),
        );
        expect(_worst(stepCheck.color!, stepFill), greaterThanOrEqualTo(3));
        expect(
          _worst(tester.widget<Text>(find.text('2')).style!.color!, stepFill),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  }

  for (final MapEntry(key: styleName, value: style) in LumenStyle.presets.entries) {
    for (final MapEntry(key: name, value: palette) in _light.entries) {
      testWidgets('$name em $styleName: accent em borda e texto fica visível', (tester) async {
        await pumpBare(
          tester,
          LumenScope(
            palette: palette,
            style: style,
            child: ListView(
              children: <Widget>[
                LumenButton.outline(label: 'contorno', onPressed: () {}),
                LumenButton.ghost(label: 'fantasma', onPressed: () {}),
                LumenIconButton(icon: Icons.edit, onPressed: () {}),
                LumenChip(label: 'solto', selected: false, onSelected: (_) {}),
                LumenChip(label: 'marcado', selected: true, onSelected: (_) {}),
                LumenQuantityStepper(value: 1, onChanged: (_) {}),
                for (final tone in LumenStatusTone.values)
                  LumenStatusChip(label: tone.name, tone: tone),
                const LumenTag(label: 'tag'),
                const LumenCard(child: Text('cartão')),
                const LumenPanel(child: Text('painel')),
              ],
            ),
          ),
        );

        Color textColor(String label) => tester.widget<Text>(find.text(label)).style!.color!;

        // First box with a border painted by the widget.
        BoxDecoration box(Finder widget) => tester
            .widgetList<DecoratedBox>(
              find.descendant(of: widget, matching: find.byType(DecoratedBox)),
            )
            .map((b) => b.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((d) => d.border != null);

        void expectBorder(Finder widget, double minimum) {
          final side = (box(widget).border! as Border).top;
          if (style.borderScale == 0) {
            expect(side.style, BorderStyle.none);
            return;
          }
          expect(
            _contrast(side.color, palette.surface),
            greaterThanOrEqualTo(minimum),
            reason: '$widget',
          );
        }

        for (final label in <String>['contorno', 'fantasma']) {
          expect(_contrast(textColor(label), palette.surface), greaterThanOrEqualTo(4.5));
          expect(_contrast(textColor(label), palette.backgroundDeep), greaterThanOrEqualTo(4.5));
        }
        for (final (Type type, String label) in <(Type, String)>[
          (LumenChip, 'marcado'),
          for (final tone in LumenStatusTone.values) (LumenStatusChip, tone.name),
          (LumenTag, 'tag'),
        ]) {
          final widget = find.ancestor(of: find.text(label), matching: find.byType(type));
          final fill = Color.alphaBlend(box(widget).color!, palette.surface);
          expect(_contrast(textColor(label), fill), greaterThanOrEqualTo(4.5), reason: label);
        }

        expectBorder(find.widgetWithText(LumenButton, 'contorno'), 3);
        expectBorder(find.widgetWithIcon(LumenIconButton, Icons.edit), 3);
        expectBorder(find.widgetWithText(LumenChip, 'solto'), 3);
        expectBorder(find.widgetWithText(LumenChip, 'marcado'), 3);
        expectBorder(find.byType(LumenQuantityStepper), 3);
        for (final type in <Type>[LumenTag, LumenCard, LumenPanel]) {
          expectBorder(find.byType(type), 2);
        }
      });

      testWidgets('$name em $styleName: ícones, menus e selecionados ficam visíveis', (
        tester,
      ) async {
        await pumpBare(
          tester,
          LumenScope(
            palette: palette,
            style: style,
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  LumenSearchBar(onChanged: (_) {}),
                  LumenTextField(label: 'nome', icon: Icons.person, onChanged: (_) {}),
                  LumenListTile(title: 'linha', selected: true, onTap: () {}),
                  SizedBox(
                    height: 120,
                    child: LumenGridTile(
                      title: 'grade',
                      leading: const Icon(Icons.star),
                      selected: true,
                      onTap: () {},
                    ),
                  ),
                  const LumenExpansionTile(
                    title: 'expansão',
                    initiallyExpanded: true,
                    children: <Widget>[Text('conteúdo')],
                  ),
                  LumenBottomNavBar(
                    items: const <LumenNavItem>[
                      LumenNavItem(icon: Icons.home, label: 'Início'),
                      LumenNavItem(icon: Icons.settings, label: 'Ajustes'),
                    ],
                    selectedIndex: 0,
                    onChanged: (_) {},
                  ),
                  for (final tone in LumenStatusTone.values)
                    LumenBanner(message: tone.name, tone: tone, icon: Icons.flag),
                  LumenCheckbox(value: true, onChanged: (_) {}),
                  LumenSwitch(value: true, onChanged: (_) {}),
                  Builder(
                    builder: (context) => LumenButton(
                      label: 'menu',
                      onPressed: () => showLumenMenu<int>(
                        context: context,
                        initialValue: 1,
                        items: const <LumenMenuEntry<int>>[
                          LumenMenuItem(value: 1, label: 'atual', icon: Icons.edit),
                        ],
                      ),
                    ),
                  ),
                  Builder(
                    builder: (context) => LumenButton(
                      label: 'diálogo',
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => LumenScope(
                          palette: palette,
                          style: style,
                          child: const LumenDialog(
                            title: 'título',
                            icon: Icons.logout,
                            content: Text('corpo'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // Color painted by the icon, after IconTheme is applied.
        void expectIcon(Finder icon, {double fill = 0}) {
          final text = find.descendant(of: icon, matching: find.byType(RichText)).first;
          final color = tester.widget<RichText>(text).text.style!.color!;
          final behind = Color.alphaBlend(palette.primary.withValues(alpha: fill), palette.surface);
          expect(_contrast(color, behind), greaterThanOrEqualTo(3), reason: '$icon');
        }

        void expectBorder(Finder widget, double minimum) {
          final sides = tester
              .widgetList<DecoratedBox>(
                find.descendant(of: widget, matching: find.byType(DecoratedBox)),
              )
              .map((b) => b.decoration)
              .whereType<BoxDecoration>()
              .where((d) => d.border is Border)
              .map((d) => (d.border! as Border).top)
              .where((side) => side.style != BorderStyle.none && side.color.a > 0);
          if (style.borderScale == 0) {
            expect(sides, isEmpty, reason: '$widget');
            return;
          }
          expect(
            _contrast(sides.first.color, palette.surface),
            greaterThanOrEqualTo(minimum),
            reason: '$widget',
          );
        }

        expectIcon(find.byIcon(Icons.search_rounded));
        expectIcon(find.byIcon(Icons.person));
        expectIcon(find.byIcon(Icons.star), fill: 0.14);
        expectIcon(find.byIcon(Icons.expand_more_rounded));
        expectIcon(find.byIcon(Icons.home), fill: 0.16);
        for (final tone in LumenStatusTone.values) {
          final banner = find.widgetWithText(LumenBanner, tone.name);
          expectIcon(find.descendant(of: banner, matching: find.byIcon(Icons.flag)));
          expectBorder(banner, 2);
        }
        for (final type in <Type>[
          LumenListTile,
          LumenGridTile,
          LumenExpansionTile,
          LumenCheckbox,
          LumenSwitch,
        ]) {
          expectBorder(find.byType(type), 3);
        }

        await tester.ensureVisible(find.text('menu'));
        await tester.tap(find.text('menu'));
        await tester.pumpAndSettle();
        expectIcon(find.byIcon(Icons.edit));
        expect(
          _contrast(tester.widget<Text>(find.text('atual')).style!.color!, palette.surface),
          greaterThanOrEqualTo(4.5),
        );
        final shape = tester
            .widgetList<Material>(
              find.ancestor(of: find.text('atual'), matching: find.byType(Material)),
            )
            .map((m) => m.shape)
            .whereType<RoundedRectangleBorder>()
            .first;
        if (style.borderScale > 0) {
          expect(_contrast(shape.side.color, palette.surface), greaterThanOrEqualTo(2));
        }
        await tester.tap(find.text('atual'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('diálogo'));
        await tester.tap(find.text('diálogo'));
        await tester.pumpAndSettle();
        expectIcon(find.byIcon(Icons.logout), fill: 0.12);
        expectBorder(find.byType(LumenDialog), 2);
      });
    }
  }

  test('panel e selectable: escuro e borderAlpha explícito mantêm o accent', () {
    const accent = Color(0xFF00E5FF);
    final dark = LumenPalette.defaultDark();
    final light = LumenPalette.light();
    Color panel(LumenPalette p, [double? alpha]) =>
        (LumenDecorations.panel(p, LumenStyle.neon, accent: accent, borderAlpha: alpha).border!
                as Border)
            .top
            .color;
    Color selectable(LumenPalette p, {bool selected = true, double? alpha}) =>
        (LumenDecorations.selectable(
                  p,
                  LumenStyle.neon,
                  accent: accent,
                  selected: selected,
                  borderAlpha: alpha,
                ).border!
                as Border)
            .top
            .color;

    expect(panel(dark), accent.withValues(alpha: 0.55));
    expect(selectable(dark), accent.withValues(alpha: 0.55));
    expect(panel(light, 0.2), accent.withValues(alpha: 0.2));
    expect(selectable(light, alpha: 0.2), accent.withValues(alpha: 0.2));
    expect(selectable(light, selected: false).a, 0);
    expect(selectable(light), isNot(accent.withValues(alpha: 0.55)));
  });

  testWidgets('escuro mantém o accent puro e borderOpacity explícito é respeitado', (tester) async {
    Future<Color> cardBorder(LumenPalette palette, double? opacity) async {
      await pumpBare(
        tester,
        LumenScope(
          palette: palette,
          child: LumenCard(borderOpacity: opacity, child: const Text('x')),
        ),
      );
      final box = tester.widget<Container>(
        find.descendant(of: find.byType(LumenCard), matching: find.byType(Container)).first,
      );
      return ((box.decoration! as BoxDecoration).border! as Border).top.color;
    }

    final dark = LumenPalette.defaultDark();
    expect(await cardBorder(dark, null), dark.primary.withValues(alpha: 0.35));
    final light = LumenPalette.light();
    expect(await cardBorder(light, 0.1), light.primary.withValues(alpha: 0.1));

    await pumpBare(
      tester,
      LumenScope(
        palette: dark,
        child: LumenButton.outline(label: 'ok', onPressed: () {}),
      ),
    );
    expect(tester.widget<LumenActionContent>(find.byType(LumenActionContent)).color, dark.primary);
  });

  test('success e warning claros chegam a 4.5:1 e os escuros não mudam', () {
    for (final MapEntry(key: name, value: palette) in _light.entries) {
      for (final color in <Color>[palette.success, palette.warning]) {
        expect(_contrast(color, palette.surface), greaterThanOrEqualTo(4.5), reason: name);
      }
    }
    for (final palette in _dark.values) {
      expect(palette.success, AppColors.success);
      expect(palette.warning, AppColors.warning);
    }
  });

  test('borda de campo: escuro mantém o accent e alpha explícito é respeitado', () {
    const accent = Color(0xFF00E5FF);
    final dark = LumenDecorations.input(
      LumenPalette.defaultDark(),
      LumenStyle.neon,
      accent: accent,
    );
    expect(dark.enabledBorder!.borderSide.color, accent.withValues(alpha: 0.35));
    expect(dark.focusedBorder!.borderSide.color, accent);

    final explicit = LumenDecorations.input(
      LumenPalette.light(),
      LumenStyle.neon,
      accent: accent,
      enabledBorderAlpha: 0.2,
    );
    expect(explicit.enabledBorder!.borderSide.color, accent.withValues(alpha: 0.2));
  });

  test('borderAll não escurece além do minOpacity nem reforça cor mais fraca', () {
    const half = Color(0x80000000);
    Color flat(Color color, double min) =>
        LumenStyle.flat.borderAll(color: color, minOpacity: min).top.color;
    expect(flat(half, 0).a, closeTo(half.a * 0.6, 0.001));
    expect(flat(half, 0.45).a, closeTo(0.45, 0.001));
    expect(flat(const Color(0x1A000000), 0.45).a, closeTo(0x1A / 255, 0.001));
    expect(LumenStyle.soft.borderAll(minOpacity: 0.45), const Border());
  });
}
