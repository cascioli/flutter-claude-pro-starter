/// Test helpers for widget and golden tests.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/design_system/theme/app_theme.dart';

/// Wrap a widget in MaterialApp + ProviderScope with the chosen theme.
///
/// Use in golden tests to render components consistently.
Widget wrapForGolden(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection textDirection = TextDirection.ltr,
  List<Override> overrides = const [],
  Size? size,
}) {
  final theme = brightness == Brightness.light
      ? AppTheme.light()
      : AppTheme.dark();

  Widget body = Theme(
    data: theme,
    child: Directionality(
      textDirection: textDirection,
      child: Material(child: child),
    ),
  );

  if (size != null) {
    body = MediaQuery(
      data: MediaQueryData(size: size),
      child: body,
    );
  }

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: theme,
      darkTheme: AppTheme.dark(),
      home: body,
      debugShowCheckedModeBanner: false,
    ),
  );
}
