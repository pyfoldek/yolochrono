import 'package:clock_app/theme/font.dart';
import 'package:flutter/material.dart';

/// Titles of the Material look, without the wide font.
TextTheme plainTitles(TextTheme base) => base.copyWith(
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: 'Rubik',
        fontSize: 28,
        fontVariations: FontVariations.semiBold,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontFamily: 'Rubik',
        fontSize: 22,
        fontVariations: FontVariations.semiBold,
      ),
    );

TextTheme textTheme = const TextTheme(
  titleLarge: TextStyle(
    fontFamily: 'Unbounded',
    fontSize: 24,
    fontVariations: FontVariations.bold,
  ),
  titleMedium: TextStyle(
    fontFamily: 'Unbounded',
    fontSize: 18,
    fontVariations: FontVariations.bold,
  ),
  titleSmall: TextStyle(
    fontSize: 13,
    fontVariations: FontVariations.semiBold,
  ),
  displayLarge: TextStyle(
    fontSize: 60,
    fontVariations: FontVariations.bold,
  ),
  displayMedium: TextStyle(
    fontSize: 30,
    fontVariations: FontVariations.bold,
  ),
  displaySmall: TextStyle(
    fontSize: 17,
    fontVariations: FontVariations.bold,
  ),
  bodyLarge: TextStyle(
    fontSize: 17,
    fontVariations: FontVariations.regular,
  ),
  bodyMedium: TextStyle(
    fontSize: 14,
    fontVariations: FontVariations.regular,
  ),
  bodySmall: TextStyle(
    fontSize: 12,
    fontVariations: FontVariations.regular,
  ),
  labelLarge: TextStyle(
    fontSize: 18,
    fontVariations: FontVariations.medium,
  ),
  labelMedium: TextStyle(
    fontSize: 14,
    fontVariations: FontVariations.medium,
  ),
  labelSmall: TextStyle(
    fontSize: 12,
    fontVariations: FontVariations.medium,
  ),
  headlineLarge: TextStyle(
    fontSize: 28,
    fontVariations: FontVariations.semiBold,
  ),
  headlineMedium: TextStyle(
    fontSize: 17,
    fontVariations: FontVariations.semiBold,
  ),
  headlineSmall: TextStyle(
    fontSize: 13,
    fontVariations: FontVariations.semiBold,
  ),
);
