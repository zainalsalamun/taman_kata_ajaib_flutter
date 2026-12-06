import 'package:flutter/material.dart';

enum FeatureIcon {
  trophies(Icons.emoji_events_rounded, Color(0xFF92400E), 'Piala'),
  dictionary(Icons.menu_book_rounded, Color(0xFF075985), 'Kamus'),
  settings(Icons.settings_rounded, Color(0xFF7E22CE), 'Pengaturan');

  const FeatureIcon(this.symbol, this.color, this.label);

  final IconData symbol;
  final Color color;
  final String label;

  Icon buildIcon(double size, {bool showSemanticLabel = false}) => Icon(
    symbol,
    color: color,
    size: size,
    semanticLabel: showSemanticLabel ? label : null,
  );
}
