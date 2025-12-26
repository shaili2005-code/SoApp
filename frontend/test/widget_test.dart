// ============================================================
// widget_test.dart - Basic Widget Test for SoApp
// ============================================================
// This is a simple test to verify the signup screen loads correctly.
// Tests are optional for beginners but good practice to learn.
// ============================================================

import 'package:flutter_test/flutter_test.dart';

// Import our app
import 'package:soapp/main.dart';

void main() {
  testWidgets('Signup screen loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SoApp());

    // Verify that the app name appears
    expect(find.text('SoApp'), findsOneWidget);

    // Verify that the heading appears
    expect(find.text('Create your account'), findsOneWidget);

    // Verify that the Sign Up button exists
    expect(find.text('Sign Up'), findsOneWidget);
  });
}
