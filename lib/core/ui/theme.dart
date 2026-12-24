import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const _text = TextStyle(fontFamily: Hy.font, fontSize: Hy.text, color: Hy.ink);

const _words = TextTheme(
  bodyLarge: _text,
  bodyMedium: _text,
  bodySmall: TextStyle(
    fontFamily: Hy.font,
    fontSize: Hy.textSmall,
    color: Hy.ink2,
  ),
  titleLarge: TextStyle(
    fontFamily: Hy.font,
    fontSize: Hy.title,
    color: Hy.ink,
    fontWeight: FontWeight.w700,
  ),
  titleMedium: TextStyle(
    fontFamily: Hy.font,
    fontSize: Hy.text,
    color: Hy.ink,
    fontWeight: FontWeight.w700,
  ),
);

const _border = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(Hy.radius)),
  borderSide: BorderSide(color: Hy.fieldLine),
);

const _fields = InputDecorationTheme(
  filled: true,
  fillColor: Hy.surface,
  border: _border,
  enabledBorder: _border,
  labelStyle: TextStyle(fontFamily: Hy.font, fontSize: Hy.text, color: Hy.ink2),
  contentPadding: EdgeInsets.all(Hy.s4),
);

/// Light by default: pale text on dark is the first to be lost in the sun.
ThemeData hydraTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Hy.brand,
      primary: Hy.brand,
      surface: Hy.surface,
      onSurface: Hy.ink,
      error: Hy.bad,
    ),
    scaffoldBackgroundColor: Hy.ground,
    visualDensity: VisualDensity.standard,
    textTheme: _words,
    appBarTheme: const AppBarTheme(
      backgroundColor: Hy.ground,
      foregroundColor: Hy.ink,
      // The same ground when the page scrolls: a grey bar looks switched off.
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: Hy.font,
        fontSize: Hy.title,
        color: Hy.ink,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: _fields,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Hy.ink,
      contentTextStyle: TextStyle(
        fontFamily: Hy.font,
        fontSize: Hy.text,
        color: Hy.onBrand,
      ),
      actionTextColor: Hy.waitSoft,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Hy.surface,
      height: Hy.mainButton,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: Hy.font,
          fontSize: Hy.textSmall,
          color: Hy.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
