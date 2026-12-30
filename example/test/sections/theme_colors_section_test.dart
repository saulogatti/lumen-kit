import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_kit/components.dart';
import 'package:lumen_kit_example/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('custom accents drive the gallery palette and optional ones can be reset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LumenExampleApp());

    LumenPalette palette() =>
        LumenThemeExt.of(tester.element(find.text('COLORS AND STYLE'))).palette;
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await settle();
    }

    Future<void> pick(String label, String hex) async {
      await tap(find.widgetWithText(LumenColorField, label));
      await tester.enterText(
        find.descendant(of: find.byType(Dialog), matching: find.byType(EditableText)),
        hex,
      );
      await tester.pump();
      await tap(find.text('OK'));
    }

    expect(find.text('Primary'), findsNothing);
    await tap(find.text('custom'));
    expect(find.textContaining('(automatic)'), findsNWidgets(2));

    const primary = Color(0xFF3366CC);
    const secondary = Color(0xFFCC6633);
    const tertiary = Color(0xFF22AA55);
    final derived = LumenPalette.fromSeed(primary: primary, brightness: Brightness.light);

    await pick('Primary', '3366CC');
    expect(palette().primary, primary);
    expect(palette().secondary, derived.secondary);
    expect(palette().tertiary, derived.tertiary);

    await pick('Secondary (automatic)', 'CC6633');
    await pick('Tertiary (automatic)', '22AA55');
    expect(palette().secondary, secondary);
    expect(palette().tertiary, tertiary);

    await tap(find.text('brutal'));
    expect(palette().primary, primary);
    expect(
      LumenStyle.of(tester.element(find.text('COLORS AND STYLE'))).radius(14),
      BorderRadius.zero,
    );

    await tap(find.byTooltip('Use automatic color: Secondary'));
    expect(palette().secondary, derived.secondary);
    expect(palette().tertiary, tertiary);

    await tap(find.text('matrix'));
    expect(palette().primary, LumenPreset.matrix.primary);
    expect(find.byTooltip('Use automatic color: Tertiary'), findsNothing);

    await tap(find.text('custom'));
    expect(palette().primary, primary);
    expect(palette().tertiary, tertiary);
    expect(tester.takeException(), isNull);
  });
}
