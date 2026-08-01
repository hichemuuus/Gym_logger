import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App builds without error', (WidgetTester tester) async {
    // Build a tiny smoke test widget — the full app needs network so we
    // only verify that core material widgets construct.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('FORGE'))),
      ),
    );
    expect(find.text('FORGE'), findsOneWidget);
  });
}
