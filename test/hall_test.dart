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

    expect(find.text('Spoke Card'), findsOneWidget);
    expect(find.text('Open the shop'), findsOneWidget);
    expect(find.text('SKIP'), findsOneWidget);

    await tester.tap(find.text('Open the shop'));
    await tester.pumpAndSettle();

    expect(find.text('this week’s ride'), findsOneWidget);
    expect(find.text('THE RACKS'), findsOneWidget);
    expect(find.text('No parts on the rack yet.'), findsOneWidget);
    expect(find.text('log a part >'), findsOneWidget);
    expect(find.text('IN THE SHOP'), findsOneWidget);
    expect(find.textContaining('Saturday'), findsOneWidget);

    await tester.tap(find.text('RACK'));
    await tester.pumpAndSettle();
    expect(find.text('No racks yet'), findsOneWidget);
    expect(
      find.text('Start a chain rack, a brake rack, or a wheel rack.'),
      findsOneWidget,
    );

    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing starred'), findsOneWidget);

    await tester.tap(find.text('RIDE'));
    await tester.pumpAndSettle();
    expect(find.text('The ride is clear'), findsOneWidget);

    await tester.tap(find.text('SHED'));
    await tester.pumpAndSettle();
    expect(find.text('Day shop'), findsOneWidget);
    expect(find.text('Night shed'), findsOneWidget);
    expect(find.text('Match the phone'), findsOneWidget);
    expect(find.text('Export shop'), findsOneWidget);
    expect(find.text('Restore shop'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Version 1.0.0  ·  Offline shop log'),
      120,
    );
    expect(find.text('Version 1.0.0  ·  Offline shop log'), findsOneWidget);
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

    await tester.tap(find.text('+ new rack'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Steel');
    await tester.tap(find.text('save this rack >'));
    await tester.pumpAndSettle();

    expect(find.text('Steel'), findsWidgets);

    await tester.tap(find.text('log a part >'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'KMC chain');
    await tester.tap(find.text('save this part >'));
    await tester.pumpAndSettle();

    expect(find.text('KMC chain'), findsOneWidget);
    expect(find.text('No parts on the rack yet.'), findsNothing);
  });
}
