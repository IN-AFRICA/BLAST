import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/filtre_menu.dart';
import '../../core/ui/pagination.dart';
import '../../l10n/app_localizations.dart';
import 'administration_libelles.dart';
import 'administration_page.dart';
import 'journal.dart';

class JournalOnglet extends ConsumerStatefulWidget {
  const JournalOnglet({super.key});

  @override
  ConsumerState<JournalOnglet> createState() => _JournalOngletState();
}

class _JournalOngletState extends ConsumerState<JournalOnglet> {
  ActionAudit? _action;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return CadreOnglet(
      aide: l10n.journalAide,
      action: IconButton(
        tooltip: l10n.actualiser,
        onPressed: () => ref.invalidate(journalProvider),
        icon: const Icon(Icons.refresh),
      ),
      contenu: [
        Align(
          alignment: Alignment.centerLeft,
          child: FiltreMenu<ActionAudit>(
            nom: l10n.action,
            tous: l10n.tous,
            valeur: _action,
            choix: ActionAudit.values,
            libelle: (a) => a.libelle(l10n),
            onChoisir: (a) => setState(() {
              _action = a;
              _page = 0;
            }),
          ),
        ),
        const SizedBox(height: Espace.s),
        switch (ref.watch(journalProvider((action: _action, page: _page)))) {
          AsyncValue(value: (entrees: _, total: 0)) => Text(l10n.journalVide),
          AsyncValue(value: final journal?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entree in journal.entrees) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Espace.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entree.action.libelle(l10n), style: text.titleSmall),
                      if (entree.objet.isNotEmpty)
                        Text(entree.objet, style: text.bodyMedium),
                      Text(
                        l10n.auteurEtDate(
                          entree.auteur,
                          dateEtHeure(context, entree.date),
                        ),
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(),
              Pagination(
                page: _page,
                parPage: JournalRepository.parPage,
                total: journal.total,
                onPage: (page) => setState(() => _page = page),
              ),
            ],
          ),
          AsyncValue(isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          _ => EtatErreur(onReessayer: () => ref.invalidate(journalProvider)),
        },
      ],
    );
  }
}
