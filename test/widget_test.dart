import 'package:flutter_test/flutter_test.dart';

import 'package:casio/main.dart';

void main() {
  testWidgets('Calculator app loads with bottom navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CasioApp());

    // Verify the Basic Calculator screen loads first (the default tab),
    // and that the bottom navigation bar shows all five calculator modes.
    expect(find.text('Basic Calculator'), findsOneWidget);
    expect(find.text('Basic'), findsOneWidget);
    expect(find.text('Sci'), findsOneWidget);
    expect(find.text('Matrix'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
  });
}