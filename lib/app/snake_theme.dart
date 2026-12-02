import 'package:flutter/material.dart';

const snakeBackground = Color(0xff08090b);
const snakeBlue = Color(0xff3970f5);
const snakeSurface = Color(0xff12151a);
const snakeInk = Color(0xfff2f4f8);
const snakeMuted = Color(0xffa0a8b6);

ThemeData snakeTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Vazirmatn',
    colorScheme: const ColorScheme.dark(
      primary: Color(0xff9eb9ff),
      onPrimary: snakeBackground,
      secondary: Color(0xff9eb9ff),
      surface: snakeSurface,
      onSurface: snakeInk,
      onSurfaceVariant: snakeMuted,
      outline: Color(0xff343842),
    ),
    scaffoldBackgroundColor: snakeBackground,
  );

  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: snakeBlue,
        foregroundColor: snakeBackground,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: snakeMuted,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        minimumSize: const Size(40, 48),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: snakeInk,
        backgroundColor: snakeSurface,
        minimumSize: const Size.square(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

bool usesDesktopLayout(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.linux ||
    TargetPlatform.windows ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}
