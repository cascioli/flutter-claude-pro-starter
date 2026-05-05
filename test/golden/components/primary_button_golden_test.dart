/// Golden tests for [PrimaryButton].
///
/// Covers: default state, disabled, loading, dark theme, RTL.
/// Run `flutter test --update-goldens test/golden/components/primary_button_golden_test.dart`
/// after intentional design changes to regenerate baselines.
library;

import 'package:flutter/material.dart';
import 'package:flutter_starter/design_system/components/primary_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

import '../../helpers/widget_wrapper.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
  });

  group('PrimaryButton golden', () {
    testGoldens('matrix: default / disabled / loading × light / dark', (
      tester,
    ) async {
      final builder = DeviceBuilder()
        ..overrideDevicesForAllScenarios(devices: [Device.phone])
        ..addScenario(
          name: 'default-light',
          widget: wrapForGolden(
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(label: 'Continue', onPressed: () {}),
            ),
          ),
        )
        ..addScenario(
          name: 'disabled-light',
          widget: wrapForGolden(
            const Padding(
              padding: EdgeInsets.all(16),
              child: PrimaryButton(label: 'Continue', onPressed: null),
            ),
          ),
        )
        ..addScenario(
          name: 'loading-light',
          widget: wrapForGolden(
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: 'Continue',
                isLoading: true,
                onPressed: () {},
              ),
            ),
          ),
        )
        ..addScenario(
          name: 'default-dark',
          widget: wrapForGolden(
            brightness: Brightness.dark,
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(label: 'Continue', onPressed: () {}),
            ),
          ),
        )
        ..addScenario(
          name: 'rtl',
          widget: wrapForGolden(
            textDirection: TextDirection.rtl,
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: 'متابعة',
                icon: Icons.rocket_launch,
                onPressed: () {},
              ),
            ),
          ),
        );

      await tester.pumpDeviceBuilder(builder);
      await screenMatchesGolden(tester, 'primary_button_matrix');
    });
  });
}
