import 'package:flutter/material.dart';

import 'cinema_palette.dart';

ThemeData buildCinemaTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: CinemaPalette.background,
    colorScheme: const ColorScheme.dark(
      primary: CinemaPalette.gold,
      surface: CinemaPalette.surface,
      onSurface: CinemaPalette.textPrimary,
    ),
  );
}
