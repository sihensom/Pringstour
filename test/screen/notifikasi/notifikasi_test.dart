import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pringstour/screen/notifikasi/notifikasi.dart';

void main() {
  testWidgets('NotificationPage renders correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NotificationPage(),
      ),
    );

    // Should show loading indicator initially
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
