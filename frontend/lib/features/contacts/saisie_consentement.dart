import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';

/// Réponse en cours de saisie, gardée par l’écran qui l’affiche.
class ConsentementController extends ChangeNotifier {
  final canal = TextEditingController();

  /// Texte accepté, ou justification de l’exception.
  final texte = TextEditingController();

  /// Null : ni consentement ni exception.
  BaseLegale? get base => _base;
  BaseLegale? _base;
  set base(BaseLegale? valeur) {
    _base = valeur;
    notifyListeners();
  }

  DateTime? get date => _date;
  DateTime? _date;
  set date(DateTime? valeur) {
    _date = valeur;
    notifyListeners();
  }

  /// Faux : la preuve suffit. Une exception se confirme toujours.
  bool get confirmation => _confirmation || _base != BaseLegale.consentement;
  bool _confirmation = true;
  set confirmation(bool valeur) {
    _confirmation = valeur;
    notifyListeners();
  }

  /// La preuve saisie, ou null s’il n’y en a pas. À lire une fois le formulaire
  /// validé.
  Consentement? get valeur => switch (_base) {
    null => null,
    final base => Consentement(
      base: base,
      date: _date!,
      canal: base == BaseLegale.consentement ? canal.text.trim() : '',
      texte: texte.text.trim(),
      sansConfirmation: !confirmation,
    ),
  };

  void vider() {
    canal.clear();
    texte.clear();
    _base = null;
    _date = null;
    _confirmation = true;
    notifyListeners();
  }

  @override
  void dispose() {
    canal.dispose();
    texte.dispose();
    super.dispose();
  }
}

/// [RadioGroup] ne sait pas choisir null.
enum _Choix {
  non(null),
  oui(BaseLegale.consentement),
  client(BaseLegale.clientExistant),
  impersonnelle(BaseLegale.adresseImpersonnelle);

  const _Choix(this.base);
  final BaseLegale? base;
}

/// Demande si l’on peut écrire à ces personnes, et pourquoi : consentement, ou
/// exception prévue par la loi. À placer dans un [Form] : la preuve est alors
/// obligatoire.
class SaisieConsentement extends StatelessWidget {
  const SaisieConsentement({
    super.key,
    required this.controller,
    required this.detailNon,
    required this.detailOui,
  });

  final ConsentementController controller;
  final String detailNon;
  final String detailOui;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? obligatoire(String? valeur) =>
        (valeur ?? '').trim().isEmpty ? l10n.champObligatoire : null;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final base = controller.base;
        final consentement = base == BaseLegale.consentement;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Espace.xs),
                child: RadioGroup<_Choix>(
                  groupValue: _Choix.values.firstWhere((c) => c.base == base),
                  onChanged: (choix) => controller.base = choix!.base,
                  child: Column(
                    children: [
                      for (final (choix, titre, detail) in [
                        (_Choix.non, l10n.consentementNon, detailNon),
                        (_Choix.oui, l10n.consentementOui, detailOui),
                        (_Choix.client, l10n.exceptionClient, detailOui),
                        (
                          _Choix.impersonnelle,
                          l10n.exceptionImpersonnelle,
                          detailOui,
                        ),
                      ])
                        RadioListTile(
                          value: choix,
                          title: Text(titre),
                          subtitle:
                              choix.base == base &&
                                  (base == null || controller.confirmation)
                              ? Text(detail)
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (base != null) ...[
              const SizedBox(height: Espace.l),
              _ChampDate(controller),
              if (consentement) ...[
                const SizedBox(height: Espace.m),
                TextFormField(
                  controller: controller.canal,
                  validator: obligatoire,
                  decoration: InputDecoration(
                    labelText: l10n.canal,
                    helperText: l10n.canalAide,
                  ),
                ),
              ],
              const SizedBox(height: Espace.m),
              TextFormField(
                controller: controller.texte,
                validator: obligatoire,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: consentement
                      ? l10n.texteAccepte
                      : l10n.justification,
                  helperText: consentement ? null : l10n.justificationAide,
                  helperMaxLines: 2,
                ),
              ),
              if (consentement) ...[
                const SizedBox(height: Espace.xs),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: controller.confirmation,
                  onChanged: (oui) => controller.confirmation = oui,
                  title: Text(l10n.demanderDeConfirmer),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _ChampDate extends StatelessWidget {
  const _ChampDate(this.controller);

  final ConsentementController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = controller.date;
    return FormField<DateTime>(
      initialValue: date,
      validator: (_) => controller.date == null ? l10n.champObligatoire : null,
      builder: (champ) => InkWell(
        borderRadius: BorderRadius.circular(Rayon.champ),
        onTap: () async {
          final aujourdhui = DateTime.now();
          final choisie = await showDatePicker(
            context: context,
            initialDate: date ?? aujourdhui,
            firstDate: DateTime(2000),
            lastDate: aujourdhui,
          );
          if (choisie == null || !champ.mounted) return;
          controller.date = choisie;
          champ.didChange(choisie);
        },
        child: InputDecorator(
          isEmpty: date == null,
          decoration: InputDecoration(
            labelText: controller.base == BaseLegale.consentement
                ? l10n.dateConsentement
                : l10n.date,
            errorText: champ.errorText,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: date == null
              ? null
              : Text(MaterialLocalizations.of(context).formatShortDate(date)),
        ),
      ),
    );
  }
}
