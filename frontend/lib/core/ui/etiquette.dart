import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Ton d’une étiquette, comme StatusTag sur le site.
enum TonEtiquette {
  /// Ouvert, brouillon.
  neutre(BrandColors.brume, BrandColors.encre),

  /// En cours, programmé.
  actif(BrandColors.ciel, BrandColors.cobaltFonce),

  /// Bloqué, en échec, rebond.
  alerte(BrandColors.cuivre, BrandColors.blanc),

  /// Envoyé, vérifié.
  succes(BrandColors.succes, BrandColors.blanc),

  /// Terminé, archivé, annulé.
  discret(Color(0x0D041428), Color(0xBF041428));

  const TonEtiquette(this.fond, this.texte);
  final Color fond;
  final Color texte;
}

/// Petite étiquette de statut en pilule, 24 px de haut, sans pastille.
class Etiquette extends StatelessWidget {
  const Etiquette(this.libelle, {super.key, this.ton = TonEtiquette.neutre});

  final String libelle;
  final TonEtiquette ton;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        color: ton.fond,
        shape: const StadiumBorder(),
      ),
      child: Text(
        libelle,
        maxLines: 1,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1,
          color: ton.texte,
        ),
      ),
    );
  }
}
