/// Home screen — placeholder demonstrating the project conventions.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/design_system/components/primary_button.dart';
import 'package:flutter_starter/design_system/responsive/responsive.dart';
import 'package:flutter_starter/design_system/tokens/spacing.dart';

/// The first screen shown after launch.
///
/// Replace this with your actual home/landing screen, but keep the
/// responsive scaffold pattern as a reference.
class HomeScreen extends ConsumerWidget {
  /// Construct the [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(config.appName),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.responsive.pick(
                compact: 480,
                medium: 600,
                expanded: 720,
                large: 840,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Welcome to ${config.appName}',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Flavor: ${config.flavor.name} · Backend: ${config.backend.name}',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: 'Get started',
                    icon: Icons.rocket_launch,
                    expand: context.responsive.isCompact,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
