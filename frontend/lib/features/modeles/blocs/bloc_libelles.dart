import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'bloc_message.dart';

extension TypeBlocLibelle on TypeBloc {
  String libelle(AppLocalizations l10n) => switch (this) {
    TypeBloc.titre => l10n.titre,
    TypeBloc.texte => l10n.texte,
    TypeBloc.image => l10n.image,
    TypeBloc.duo => l10n.imageEtTexte,
    TypeBloc.bouton => l10n.bouton,
    TypeBloc.document => l10n.document,
    TypeBloc.separateur => l10n.separateur,
    TypeBloc.espace => l10n.espace,
  };

  IconData get icone => switch (this) {
    TypeBloc.titre => Icons.title,
    TypeBloc.texte => Icons.notes,
    TypeBloc.image => Icons.image_outlined,
    TypeBloc.duo => Icons.art_track,
    TypeBloc.bouton => Icons.smart_button_outlined,
    TypeBloc.document => Icons.lock_outline,
    TypeBloc.separateur => Icons.horizontal_rule,
    TypeBloc.espace => Icons.expand,
  };
}

extension ErreurBlocLibelle on ErreurBloc {
  String libelle(AppLocalizations l10n) => switch (this) {
    ErreurBloc.variable => l10n.variableIncorrecte,
    ErreurBloc.lien => l10n.lienInvalide,
    ErreurBloc.texte => l10n.texteBoutonManquant,
    ErreurBloc.document => l10n.documentAChoisir,
  };
}
