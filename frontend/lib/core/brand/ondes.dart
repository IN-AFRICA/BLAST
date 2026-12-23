import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Les ondes du logo, en grand, depuis un coin.
class Ondes extends CustomPainter {
  const Ondes({
    this.coin = Alignment.bottomRight,
    this.rayons = const [120, 210, 300],
    this.trait = 36,
    this.avance = const AlwaysStoppedAnimation(1),
  }) : super(repaint: avance);

  final Alignment coin;
  final List<double> rayons;
  final double trait;

  /// De 0, rien, à 1, les ondes en place.
  final Animation<double> avance;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final part = avance.value;
    final pinceau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = trait
      ..color = BrandColors.cobalt.withValues(alpha: 0.45 * part.clamp(0, 1));
    for (final rayon in rayons) {
      canvas.drawCircle(coin.alongSize(size), rayon * part, pinceau);
    }
  }

  @override
  bool shouldRepaint(Ondes ancienne) =>
      ancienne.coin != coin ||
      ancienne.trait != trait ||
      ancienne.avance != avance;
}
