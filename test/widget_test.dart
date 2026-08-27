// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:anti_scroll_fresh_master/main.dart';

void main() {
  testWidgets('app renders the main title', (WidgetTester tester) async {
    await tester.pumpWidget(const AntiDoomScrollApp());

    expect(find.text('Anti Scroll.AI'), findsOneWidget);
    expect(find.text('NEXT-GEN 2026 AI INTERCEPTOR'), findsOneWidget);
  });
}
