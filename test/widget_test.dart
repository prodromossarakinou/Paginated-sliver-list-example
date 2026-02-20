import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test124/main.dart';

void main() {
  testWidgets('renders paginated users screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Users'), findsWidgets);
    expect(find.text('Compact'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
