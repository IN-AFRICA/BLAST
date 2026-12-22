import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';

/// Réponse en cours de saisie, gardée par l’écran qui l’affiche.
class ConsentementController extends ChangeNotifier {
  final canal = TextEditingController();
  final texte = TextEditingController();

  bool get recu => _recu;
  bool _recu = false;
  set recu(bool valeur) {
    _recu = valeur;
    notifyListeners();
  }

  DateTime? get date => _date;
  DateTime? _date;
  set date(DateTime? valeur) {
    _date = valeur;
    notifyListeners();
  }

  /// La preuve saisie, ou null si la réponse est non. À lire une fois le
  /// formulaire validé.
  Consentement? get valeur => _recu
      ? Consentement(
          date: _date!,
          canal: canal.text.trim(),
          texte: texte.text.trim(),
        )
      : null;

  void vider() {
    canal.clear();
    texte.clear();
    _recu = false;
    _date = null;
    notifyListeners();
  }

  @override
  void dispose() {
    canal.dispose();
    texte.dispose();
    super.dispose();
  }
}

/// Demande si le consentement a été donné, et sa preuve si oui. À placer dans
/// un [Form] : les trois informations de la preuve sont obligatoires.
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
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Espace.xs),
              child: RadioGroup<bool>(
                groupValue: controller.recu,
                onChanged: (valeur) => controller.recu = valeur!,
                child: Column(
                  children: [
                    RadioListTile(
                      value: false,
                      title: Text(l10n.consentementNon),
                      subtitle: Text(detailNon),
                    ),
                    RadioListTile(
                      value: true,
                      title: Text(l10n.consentementOui),
                      subtitle: Text(detailOui),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (controller.recu) ...[
            const SizedBox(height: Espace.l),
            _ChampDate(controller),
            const SizedBox(height: Espace.m),
            TextFormField(
              controller: controller.canal,
              validator: obligatoire,
              decoration: InputDecoration(
                labelText: l10n.canal,
                helperText: l10n.canalAide,
              ),
            ),
            const SizedBox(height: Espace.m),
            TextFormField(
              controller: controller.texte,
              validator: obligatoire,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: l10n.texteAccepte),
            ),
          ],
        ],
      ),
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
            labelText: l10n.dateConsentement,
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
