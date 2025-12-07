import 'package:flutter/material.dart';

class FavoritesStyle {
  static const Color background = Color(0xFF0D0D0D);
  static const Color card = Color(0xFF1A1A1A);
  static const Color primary = Color(0xFF00FF80);
  static const Color altColor = Color(0xFF00BFFF);
  static const Color textMain = Color(0xFFEAEAEA);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color border = Color(0xFF262626);

  static const TextStyle title = TextStyle(
    color: textMain,
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle emptyText = TextStyle(
    color: textSecondary,
    fontSize: 16,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: primary,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle itemText = TextStyle(color: textMain, fontSize: 16);

  static final BoxDecoration cardDecoration = BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border),
  );
}
