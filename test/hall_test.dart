import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_screen/user_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('welcome opens the shelf, cupboards, and door', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Roll Card'), findsOneWidget);
    expect(find.text('Load a roll'), findsOneWidget);
    expect(find.text('SKIP'), findsOneWidget);

    await tester.tap(find.text('Load a roll'));
    await tester.pumpAndSettle();

    expect(find.text('this week’s bath'), findsOneWidget);
    expect(find.text('THE TINS'), findsOneWidget);
    expect(find.text('No rolls in the tin yet.'), findsOneWidget);
    expect(find.text('log a roll >'), findsOneWidget);
    expect(find.text('IN THE TANK'), findsOneWidget);
    expect(find.textContaining('Saturday'), findsOneWidget);

    await tester.tap(find.text('TIN'));
    await tester.pumpAndSettle();
    expect(find.text('No tins yet'), findsOneWidget);
    expect(
      find.text('Start a color tin, a black tin, or a slide tin.'),
      findsOneWidget,
    );

    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing starred'), findsOneWidget);

    await tester.tap(find.text('BATH'));
    await tester.pumpAndSettle();
    expect(find.text('The bath is clear'), findsOneWidget);

    await tester.tap(find.text('DARK'));
    await tester.pumpAndSettle();
    expect(find.text('Day paper'), findsOneWidget);
    expect(find.text('Night lamp'), findsOneWidget);
    expect(find.text('Match the phone'), findsOneWidget);
    expect(find.text('Export rolls'), findsOneWidget);
    expect(find.text('Restore rolls'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Version 1.0.0  ·  Offline darkroom log'),
      120,
    );
    expect(find.text('Version 1.0.0  ·  Offline darkroom log'), findsOneWidget);
    expect(find.text('No account. No tracking. Local only.'), findsOneWidget);
  });

  testWidgets('a cupboard can hold a jar on the week', (tester) async {
    tester.view.physicalSize = const Size(430, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ new tin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Portra');
    await tester.tap(find.text('save this tin >'));
    await tester.pumpAndSettle();

    expect(find.text('Portra'), findsWidgets);

    await tester.tap(find.text('log a roll >'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Portra 400');
    await tester.tap(find.text('save this roll >'));
    await tester.pumpAndSettle();

    expect(find.text('Portra 400'), findsOneWidget);
    expect(find.text('No rolls in the tin yet.'), findsNothing);
  });
}
