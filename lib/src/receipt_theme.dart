import 'package:flutter/material.dart';

import 'receipt.dart';

/// Colors and type for a [ReceiptView].
class ReceiptTheme {
  /// Creates a theme.
  const ReceiptTheme({
    required this.paper,
    required this.ink,
    required this.muted,
    required this.stamp,
    this.fontFamily = 'JetBrainsMono',
  });

  /// Cream thermal-paper look, dark ink.
  static const thermal = ReceiptTheme(
    paper: Color(0xFFF6F1E3),
    ink: Color(0xFF1A1814),
    muted: Color(0xFF6B6458),
    stamp: Color(0xFFC23B2E),
  );

  /// Paper background.
  final Color paper;

  /// Primary text / rules.
  final Color ink;

  /// Secondary text (dates, notes).
  final Color muted;

  /// PAID stamp color.
  final Color stamp;

  /// Monospace family used for amounts.
  final String fontFamily;

  /// Logical width of the ticket for [paperSize].
  static double widthFor(ReceiptPaperSize paperSize) {
    return switch (paperSize) {
      ReceiptPaperSize.mm58 => 280,
      ReceiptPaperSize.mm80 => 372,
    };
  }
}
