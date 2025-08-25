import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Memory Game loads cards', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MemoryGameApp());

    // Verify that card icons appear (hidden state shows help icon)
    expect(find.byIcon(Icons.help), findsNWidgets(12)); // 6 pairs * 2

    // Tap the first card
    await tester.tap(find.byIcon(Icons.help).first);
    await tester.pump();

    // The first card should now show an emoji instead of the help icon
    expect(find.byIcon(Icons.help), findsNWidgets(11));
  });
}
