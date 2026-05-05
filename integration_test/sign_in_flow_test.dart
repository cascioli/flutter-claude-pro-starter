/// Patrol E2E test: sign-in happy path.
///
/// Run on a real device or emulator with:
/// ```bash
/// patrol test --target integration_test/sign_in_flow_test.dart \
///   --flavor staging --dart-define-from-file=config/staging/app_config.json
/// ```
///
/// IMPORTANT: This test hits the real backend configured in the active
/// flavor. Use a dedicated test account whose credentials live in
/// `config/<flavor>/app_config.json` (NEVER hardcoded here).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_starter/main_dev.dart' as app;
import 'package:patrol/patrol.dart';

void main() {
  patrolTest('user can sign in with valid credentials',
      ($) async {
    // Test credentials are read from --dart-define values so they never
    // appear in source. See config/<flavor>/app_config.example.json.
    const testEmail = String.fromEnvironment('TEST_USER_EMAIL');
    const testPassword = String.fromEnvironment('TEST_USER_PASSWORD');

    if (testEmail.isEmpty || testPassword.isEmpty) {
      // Skip if not configured
      // ignore: avoid_print -- test diagnostic
      print('Skipping: TEST_USER_EMAIL / TEST_USER_PASSWORD not set');
      return;
    }

    await app.main();
    await $.pumpAndSettle();

    // Navigate to sign-in (assumes a "Sign in" button on home).
    await $('Sign in').tap();
    await $.pumpAndSettle();

    await $(TextField).at(0).enterText(testEmail);
    await $(TextField).at(1).enterText(testPassword);
    await $('Sign in').tap();

    // Wait for the home screen to appear after auth.
    await $.waitUntilVisible(find.text('Welcome'));
  });
}
