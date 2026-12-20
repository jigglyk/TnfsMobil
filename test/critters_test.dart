import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zx_tr/i18n.dart';
import 'package:zx_tr/widgets/critters.dart';

void main() {
  testWidgets('dokunulan yaratık yakalanır ve sayaç artar', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SizedBox(
        width: 400,
        height: 700,
        child: CritterWorld(
            zoneHeight: 200, lang: 'tr', translations: translations['tr']!),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('YAKALANAN: 0'), findsOneWidget);

    final critter = find.byType(CustomPaint).at(1);
    final gesture = await tester.startGesture(tester.getCenter(critter));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('YAKALANAN: 1'), findsOneWidget);
    expect(find.text('YAKALANDI!'), findsOneWidget);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('YAKALANDI!'), findsNothing);
    expect(find.text('YAKALANAN: 1'), findsOneWidget);
  });
}
