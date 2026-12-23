import 'package:flutter/material.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';

extension StatutContactLibelle on StatutContact {
  String libelle(AppLocalizations l10n) => switch (this) {
    StatutContact.actif => l10n.statutActif,
    StatutContact.desabonne => l10n.statutDesabonne,
    StatutContact.rebond => l10n.statutRebond,
    StatutContact.plainte => l10n.statutPlainte,
  };

  TonEtiquette get ton => switch (this) {
    StatutContact.actif => TonEtiquette.actif,
    StatutContact.desabonne => TonEtiquette.discret,
    StatutContact.rebond || StatutContact.plainte => TonEtiquette.alerte,
  };
}

extension EtatConsentementLibelle on EtatConsentement {
  String libelle(AppLocalizations l10n) => switch (this) {
    EtatConsentement.recu => l10n.consentementRecu,
    EtatConsentement.aConfirmer => l10n.consentementAConfirmer,
    EtatConsentement.exception => l10n.consentementException,
    EtatConsentement.manquant => l10n.consentementManquant,
    EtatConsentement.retire => l10n.consentementRetire,
  };
}

extension BaseLegaleLibelle on BaseLegale {
  String libelle(AppLocalizations l10n) => switch (this) {
    BaseLegale.consentement => l10n.consentement,
    BaseLegale.clientExistant => l10n.exceptionClient,
    BaseLegale.adresseImpersonnelle => l10n.exceptionImpersonnelle,
  };
}

/// Pastille avec les initiales du contact, décorative.
class Initiales extends StatelessWidget {
  const Initiales(this.nom, {super.key, this.rayon = 20});

  final String nom;
  final double rayon;

  @override
  Widget build(BuildContext context) {
    final mots = nom.split(' ').where((mot) => mot.isNotEmpty).take(2);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: rayon,
        backgroundColor: BrandColors.ciel,
        child: Text(
          mots.map((mot) => mot.characters.first.toUpperCase()).join(),
          style: Theme.of(context).textTheme.labelLarge!
              .copyWith(color: BrandColors.cobaltFonce, fontSize: rayon * 0.7),
        ),
      ),
    );
  }
}
