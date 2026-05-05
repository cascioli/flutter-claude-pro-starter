/// Application router built on `go_router`.
///
/// All routes register here. This is a PROTECTED file — the
/// `pre_tool_guard` hook blocks edits without explicit user approval.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/features/home/presentation/home_screen.dart';
import 'package:go_router/go_router.dart';

/// Provides the application's [GoRouter] instance.
///
/// Add new routes here as the app grows. Keep route paths in [AppRoutes].
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.uri}'),
      ),
    ),
  );
});

/// Strongly-typed route paths.
///
/// Use these constants instead of raw strings when calling `context.go(...)`.
abstract final class AppRoutes {
  /// Home screen.
  static const String home = '/';
}
