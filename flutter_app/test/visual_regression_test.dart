import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadan_kanakku/premium_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('premium splash matches its golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: PremiumSplash()));
    await tester.pump();

    await expectLater(
      find.byType(PremiumSplash),
      matchesGoldenFile('golden/premium_splash.png'),
    );
  });
}
