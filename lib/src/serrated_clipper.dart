import 'package:flutter/widgets.dart';

/// Clips a rectangle into a torn thermal-paper silhouette.
class SerratedClipper extends CustomClipper<Path> {
  /// Creates a clipper.
  const SerratedClipper({this.tooth = 7});

  /// Zig-zag amplitude on the top and bottom edges.
  final double tooth;

  @override
  Path getClip(Size size) {
    final path = Path();
    var x = 0.0;
    var peak = true;

    path.moveTo(0, tooth);
    while (x < size.width) {
      final next = (x + tooth).clamp(0, size.width).toDouble();
      path.lineTo(next, peak ? 0 : tooth);
      x = next;
      peak = !peak;
    }

    path.lineTo(size.width, size.height - tooth);

    x = size.width;
    peak = true;
    while (x > 0) {
      final next = (x - tooth).clamp(0, size.width).toDouble();
      path.lineTo(next, peak ? size.height : size.height - tooth);
      x = next;
      peak = !peak;
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(SerratedClipper oldClipper) => tooth != oldClipper.tooth;
}
