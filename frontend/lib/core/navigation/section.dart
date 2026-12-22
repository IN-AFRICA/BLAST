import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../routing/routes.dart';

/// Sections de Blast, dans l’ordre de la barre latérale.
///
/// L’ordre est aussi celui des branches du routeur (voir router.dart).
/// L’API reste seule juge des droits ; le masquage selon le rôle viendra avec
/// l’authentification.
enum Section {
  accueil(Routes.accueil, Icons.home_outlined, Icons.home, enBas: true),
  contacts(Routes.contacts, Icons.people_outline, Icons.people, enBas: true),
  segments(Routes.segments, Icons.filter_alt_outlined, Icons.filter_alt),
  campagnes(
    Routes.campagnes,
    Icons.campaign_outlined,
    Icons.campaign,
    enBas: true,
  ),
  modeles(Routes.modeles, Icons.article_outlined, Icons.article),
  statistiques(
    Routes.statistiques,
    Icons.bar_chart_outlined,
    Icons.bar_chart,
    enBas: true,
  ),
  administration(
    Routes.administration,
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings,
  ),
  parametres(Routes.parametres, Icons.settings_outlined, Icons.settings);

  const Section(this.route, this.icone, this.iconeActive, {this.enBas = false});

  final String route;
  final IconData icone;
  final IconData iconeActive;

  /// Présente dans la barre du bas sur téléphone ; les autres sont sous « Plus ».
  final bool enBas;

  String libelle(AppLocalizations l10n) => switch (this) {
    accueil => l10n.accueil,
    contacts => l10n.contacts,
    segments => l10n.segments,
    campagnes => l10n.campagnes,
    modeles => l10n.modeles,
    statistiques => l10n.statistiques,
    administration => l10n.administration,
    parametres => l10n.parametres,
  };
}
