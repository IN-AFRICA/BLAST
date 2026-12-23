import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_service.dart';
import '../auth/role.dart';
import '../routing/routes.dart';

/// Sections de Blast, dans l’ordre de la barre latérale.
///
/// L’ordre est aussi celui des branches du routeur (voir router.dart).
/// Une section demande un droit, sauf l’accueil et les paramètres. L’API reste
/// seule juge : ici, on évite de montrer ce qui serait refusé.
enum Section {
  accueil(Routes.accueil, Icons.home_outlined, Icons.home, enBas: true),
  contacts(
    Routes.contacts,
    Icons.people_outline,
    Icons.people,
    enBas: true,
    droit: Droit.gererContacts,
  ),
  segments(
    Routes.segments,
    Icons.filter_alt_outlined,
    Icons.filter_alt,
    droit: Droit.gererCampagnes,
  ),
  campagnes(
    Routes.campagnes,
    Icons.campaign_outlined,
    Icons.campaign,
    enBas: true,
    droit: Droit.gererCampagnes,
  ),
  modeles(
    Routes.modeles,
    Icons.article_outlined,
    Icons.article,
    droit: Droit.gererCampagnes,
  ),
  documents(
    Routes.documents,
    Icons.lock_outline,
    Icons.lock,
    droit: Droit.gererCampagnes,
  ),
  statistiques(
    Routes.statistiques,
    Icons.bar_chart_outlined,
    Icons.bar_chart,
    enBas: true,
    droit: Droit.voirStatistiques,
  ),
  administration(
    Routes.administration,
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings,
    droit: Droit.administrer,
  ),
  parametres(
    Routes.parametres,
    Icons.settings_outlined,
    Icons.settings,
    enBas: true,
  );

  const Section(
    this.route,
    this.icone,
    this.iconeActive, {
    this.enBas = false,
    this.droit,
  });

  final String route;
  final IconData icone;
  final IconData iconeActive;

  /// Présente dans la barre du bas sur téléphone ; les autres s’ouvrent en
  /// plein écran depuis le menu du haut.
  final bool enBas;

  /// Null : ouverte à toute personne connectée.
  final Droit? droit;

  bool ouverteA(Session? session) =>
      droit == null || (session?.peut(droit!) ?? false);

  /// Section qui contient cette adresse, ou null.
  static Section? de(String adresse) => values
      .where((s) => adresse == s.route || adresse.startsWith('${s.route}/'))
      .firstOrNull;

  String libelle(AppLocalizations l10n) => switch (this) {
    accueil => l10n.accueil,
    contacts => l10n.contacts,
    segments => l10n.segments,
    campagnes => l10n.campagnes,
    modeles => l10n.modeles,
    documents => l10n.documents,
    statistiques => l10n.statistiques,
    administration => l10n.administration,
    parametres => l10n.parametres,
  };
}
