import 'package:flutter/widgets.dart';

/// Cadre en arche, repris de l’arche du « n » du logo (arche-4-5 et arche-2-3 du site).
///
/// Le haut est un demi ovale, le bas garde des coins de 24 px.
/// `Arche(ratio: 4 / 5, child: Image.asset(…))`.
class Arche extends StatelessWidget {
  const Arche({super.key, required this.child, this.ratio = 4 / 5});

  final Widget child;

  /// Largeur sur hauteur : 4 / 5 ou 2 / 3 sur le site.
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: ratio,
      child: ClipPath(clipper: _ArcheClipper(), child: child),
    );
  }
}

class _ArcheClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // border-radius: 50% 50% 24px 24px / 40% 40% 24px 24px (ou 33 % en 2:3)
    final hautArche =
        size.height * (size.width / size.height <= 2 / 3 ? 1 / 3 : 0.4);
    final haut = Radius.elliptical(size.width / 2, hautArche);
    const bas = Radius.circular(24);
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        Offset.zero & size,
        topLeft: haut,
        topRight: haut,
        bottomLeft: bas,
        bottomRight: bas,
      ),
    );
  }

  @override
  bool shouldReclip(_ArcheClipper oldClipper) => false;
}
