/// Root application widget.
///
/// Builds the [MaterialApp.router] with theme, router, and localizations.
/// PROTECTED file — the pre-tool guard blocks edits without explicit approval.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/core/router/app_router.dart';
import 'package:flutter_starter/design_system/theme/app_theme.dart';

/// Provides the active [AppConfig].
///
/// Overridden in `main_<flavor>.dart` via [ProviderScope.overrides].
final appConfigProvider = Provider<AppConfig>((_) {
  throw StateError('appConfigProvider must be overridden in main_<flavor>.dart');
});

/// Root widget.
class App extends ConsumerWidget {
  /// Construct the root [App].
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.enableDebugTools,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
