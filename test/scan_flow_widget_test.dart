import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/features/scan/presentation/scan_screen.dart';
import 'package:scanner_app/main.dart';

void main() {
  testWidgets('Scan flow A~D repeats 3 times without state corruption',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    for (int i = 0; i < 3; i++) {
      expect(find.text('Step 1 of 2'), findsOneWidget);
      print('Scenario A[$i]: initial Step 1 confirmed');

      await tester.tap(find.byKey(const Key('capture_button')));
      await tester.pump();
      expect(find.text('Processing UI Flow...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Step 2 of 2'), findsOneWidget);
      print('Scenario A[$i]: moved to Step 2');

      await tester.tap(find.byKey(const Key('capture_button')));
      await tester.pump();
      expect(find.text('Processing UI Flow...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('SCAN COMPLETE'), findsOneWidget);
      expect(find.text('REMOVED VOLUME'), findsOneWidget);
      final state = tester.state(find.byType(ScanScreen)) as dynamic;
      expect((state.debugCoverage as double) >= 0.10, isTrue);
      final expectedUi = (state.debugDirtyVolumeCm3 as double).toStringAsFixed(1);
      final uiVolumeText = find.byWidgetPredicate(
        (w) => w is Text && w.data == expectedUi,
      );
      expect(uiVolumeText, findsOneWidget);
      print('Scenario B[$i]: state volume=$expectedUi and UI volume matched');
      print('Scenario B[$i]: result overlay shown');

      await tester.tap(find.text('NEW SCAN'));
      await tester.pump();

      expect(find.text('Step 1 of 2'), findsOneWidget);
      print('Scenario C[$i]: reset to Step 1');
    }

    expect(find.text('SCAN COMPLETE'), findsNothing);
    print('Scenario D: 3 iterations completed without crash/state corruption');
  });

  testWidgets('Low coverage forces result volume to 0.0',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const Key('capture_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byKey(const Key('capture_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    final state = tester.state(find.byType(ScanScreen)) as dynamic;
    state.debugOverrideCoverageAndVolume(
      coverage: 0.05,
      dirtyVolumeCm3: 4321.0,
    );
    await tester.pump();

    expect(find.text('SCAN COMPLETE'), findsOneWidget);
    expect(find.text('0.0'), findsWidgets);
    expect(find.text('4321.0'), findsNothing);
  });
}
