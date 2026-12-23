import 'package:flutter/material.dart';

import '../../core/dates.dart';
import '../../core/texte.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'campagne.dart';

/// Demande à qui envoyer le test ; null si la personne renonce.
Future<List<String>?> demanderAdressesTest(
  BuildContext context,
  String proposee,
) => showDialog<List<String>>(
  context: context,
  builder: (_) => _DialogueTest(proposee),
);

class _DialogueTest extends StatefulWidget {
  const _DialogueTest(this.proposee);

  final String proposee;

  @override
  State<_DialogueTest> createState() => _DialogueTestState();
}

class _DialogueTestState extends State<_DialogueTest> {
  static const _max = 5;

  late final _adresses = TextEditingController(text: widget.proposee);
  String? _erreur;

  @override
  void dispose() {
    _adresses.dispose();
    super.dispose();
  }

  void _valider() {
    final l10n = AppLocalizations.of(context);
    final adresses = _adresses.text
        .split(RegExp(r'[\s,;]+'))
        .where((a) => a.isNotEmpty)
        .toSet()
        .toList();
    if (adresses.isEmpty || !adresses.every(emailValide)) {
      setState(() => _erreur = l10n.emailInvalide);
    } else if (adresses.length > _max) {
      setState(() => _erreur = l10n.testMaximum);
    } else {
      Navigator.of(context).pop(adresses);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.envoyerTest),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espace.m,
        children: [
          TextField(
            controller: _adresses,
            autofocus: true,
            minLines: 1,
            maxLines: 5,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.testAdresses,
              errorText: _erreur,
            ),
          ),
        ],
      ),
      actionsOverflowButtonSpacing: Espace.xs,
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(onPressed: _valider, child: Text(l10n.envoyer)),
      ],
    );
  }
}

/// Dernière vérification avant l’envoi. Null si la personne renonce ; `quand`
/// est null pour un départ immédiat.
Future<({DateTime? quand})?> demanderLancement(
  BuildContext context,
  Campagne campagne,
) => showDialog<({DateTime? quand})>(
  context: context,
  builder: (_) => _DialogueLancement(campagne),
);

class _DialogueLancement extends StatefulWidget {
  const _DialogueLancement(this.campagne);

  final Campagne campagne;

  @override
  State<_DialogueLancement> createState() => _DialogueLancementState();
}

class _DialogueLancementState extends State<_DialogueLancement> {
  bool _programmer = false;
  DateTime? _quand;
  String? _erreur;

  Future<void> _choisirDate() async {
    final maintenant = DateTime.now();
    final depart = _quand ?? maintenant.add(const Duration(days: 1));
    final jour = await showDatePicker(
      context: context,
      initialDate: depart,
      firstDate: maintenant,
      lastDate: maintenant.add(const Duration(days: 365)),
    );
    if (jour == null || !mounted) return;
    final heure = await showTimePicker(
      context: context,
      initialTime: _quand == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(depart),
    );
    if (heure == null || !mounted) return;
    setState(() {
      _quand = DateTime(
        jour.year,
        jour.month,
        jour.day,
        heure.hour,
        heure.minute,
      );
      _erreur = null;
    });
  }

  void _valider() {
    final l10n = AppLocalizations.of(context);
    final quand = _programmer ? _quand : null;
    if (_programmer && (quand == null || !quand.isAfter(DateTime.now()))) {
      setState(() => _erreur = l10n.dateFuture);
      return;
    }
    Navigator.of(context).pop((quand: quand));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final quand = _quand;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.lancerTitre),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.lancerMessage(widget.campagne.audience!.joignables)),
            if (!widget.campagne.testee) ...[
              const SizedBox(height: Espace.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.xs,
                children: [
                  const Icon(
                    Icons.warning_amber,
                    size: 20,
                    color: BrandColors.cuivre,
                  ),
                  Expanded(child: Text(l10n.sansTest)),
                ],
              ),
            ],
            const SizedBox(height: Espace.m),
            RadioGroup<bool>(
              groupValue: _programmer,
              onChanged: (v) => setState(() {
                _programmer = v!;
                _erreur = null;
              }),
              child: Column(
                children: [
                  RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text(l10n.lancerMaintenant),
                  ),
                  RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: true,
                    title: Text(l10n.lancerPlusTard),
                  ),
                ],
              ),
            ),
            if (_programmer) ...[
              const SizedBox(height: Espace.xs),
              OutlinedButton.icon(
                onPressed: _choisirDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  quand == null
                      ? l10n.choisirDate
                      : dateEtHeure(context, quand),
                ),
              ),
              if (_erreur case final erreur?) ...[
                const SizedBox(height: Espace.xs),
                Text(
                  erreur,
                  style: text.bodySmall!.copyWith(color: BrandColors.cuivre),
                ),
              ],
            ],
          ],
        ),
      ),
      actionsOverflowButtonSpacing: Espace.xs,
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          onPressed: _valider,
          child: Text(_programmer ? l10n.programmer : l10n.lancer),
        ),
      ],
    );
  }
}
