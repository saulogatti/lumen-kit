import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_kit/components.dart';
import 'package:material_ui/material_ui.dart';

import '_harness.dart';

const List<LumenChipItem<String>> _sizes = <LumenChipItem<String>>[
  LumenChipItem<String>(value: 'p', label: 'P'),
  LumenChipItem<String>(value: 'm', label: 'M'),
  LumenChipItem<String>(value: 'g', label: 'G', enabled: false),
];

void main() {
  testWidgets('LumenChoiceChips marca um valor por vez', (tester) async {
    String? value = 'p';
    await tester.pumpWidget(
      bareApp(
        StatefulBuilder(
          builder: (context, setState) => LumenChoiceChips<String>(
            items: _sizes,
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await tester.tap(find.text('M'));
    await tester.pump();
    expect(value, 'm');

    // Tocar no marcado não desmarca sem allowDeselect.
    await tester.tap(find.text('M'));
    await tester.pump();
    expect(value, 'm');

    // Desabilitado não muda nada.
    await tester.tap(find.text('G'));
    await tester.pump();
    expect(value, 'm');
  });

  testWidgets('allowDeselect manda null ao tocar no marcado', (tester) async {
    final calls = <String?>[];
    await pumpBare(
      tester,
      LumenChoiceChips<String>(
        items: _sizes,
        value: 'p',
        allowDeselect: true,
        onChanged: calls.add,
      ),
    );
    await tester.tap(find.text('P'));
    expect(calls, <String?>[null]);
  });

  testWidgets('LumenChipItem montado de dados respeita enabled', (tester) async {
    final calls = <String?>[];
    await pumpBare(
      tester,
      LumenChoiceChips<String>(
        items: <LumenChipItem<String>>[
          for (final (size, stock) in <(String, int)>[('P', 3), ('M', 0)])
            LumenChipItem<String>(value: size, label: size, enabled: stock > 0),
        ],
        value: null,
        onChanged: calls.add,
      ),
    );

    await tester.tap(find.text('M'));
    await tester.tap(find.text('P'));
    expect(calls, <String?>['P']);
  });

  testWidgets('LumenFilterChips alterna vários valores e mostra o check', (tester) async {
    var values = <String>{'p'};
    final original = values;
    await tester.pumpWidget(
      bareApp(
        StatefulBuilder(
          builder: (context, setState) => LumenFilterChips<String>(
            items: _sizes,
            values: values,
            onChanged: (v) => setState(() => values = v),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.text('M'));
    await tester.pump();
    expect(values, <String>{'p', 'm'});
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));

    await tester.tap(find.text('P'));
    await tester.pump();
    expect(values, <String>{'m'});
    expect(original, <String>{'p'}, reason: 'não muta o set recebido');
  });

  testWidgets('LumenChip anuncia seleção e usa o accent quando marcado', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBare(tester, LumenChip(label: 'Promoção', selected: true, onSelected: (_) {}));
    expect(
      tester.getSemantics(find.byType(LumenChip)),
      isSemantics(
        label: 'Promoção',
        isSelected: true,
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.widget<Text>(find.text('Promoção')).style?.color,
      sameHueAs(LumenPalette.light().primary),
    );
    handle.dispose();
  });
}
