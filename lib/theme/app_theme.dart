import 'package:flutter/material.dart';

import 'colors.dart';
import 'text_styles.dart';

/// Material theme for one palette (light or dark).
///
/// The palette itself is attached as a theme extension, so any widget can read it with
/// `context.colors`. The rest of the theme covers what Flutter draws on its own
/// (default text colour, text fields, switches, snack bars, dialogs).
ThemeData buildKappTheme(KappColors c, Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    extensions: [c],
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.brand,
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      surface: c.surface,
      onSurface: c.text,
      error: c.danger,
    ),
    scaffoldBackgroundColor: c.background,
    fontFamily: 'DM Sans',
    textTheme: TextTheme(
      bodyMedium: KappText.body.copyWith(color: c.text),
      bodyLarge: KappText.body.copyWith(color: c.text),
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.text,
      contentTextStyle: KappText.label.copyWith(color: c.background),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      titleTextStyle: KappText.title.copyWith(color: c.text),
      contentTextStyle: KappText.body.copyWith(color: c.muted),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.brand, selectionHandleColor: c.brand),
  );
}
