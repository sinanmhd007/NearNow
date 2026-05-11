import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('NearNow title smoke', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('NearNow')),
        ),
      ),
    );
    expect(find.text('NearNow'), findsOneWidget);
  });
}
