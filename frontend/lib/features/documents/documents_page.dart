import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/coquille.dart';
import '../../core/navigation/section.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/carte_liste.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'dialogue_document.dart';
import 'documents_repository.dart';

/// Documents confidentiels, à consulter sur le portail.
class DocumentsPage extends ConsumerWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);

    Future<void> ajouter() async {
      final document = await editerDocument(context);
      if (document == null || !context.mounted) return;
      ref.invalidate(documentsProvider);
      context.go(Routes.document(document.id));
    }

    return Scaffold(
      appBar: AppBar(
        leading: retourSection(context),
        titleSpacing: retourSection(context) == null ? null : 0,
        title: Text(l10n.documents),
        actions: [
          FilledButton.icon(
            style: BoutonStyles.taille(TailleBouton.petit),
            onPressed: ajouter,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.ajouter),
          ),
          const SizedBox(width: Espace.m),
        ],
      ),
      body: Chargement(
        ref.watch(documentsProvider),
        squelette: const SqueletteCartes(marge: EdgeInsets.all(Espace.m)),
        onReessayer: () => ref.invalidate(documentsProvider),
        contenu: (documents) => documents.isEmpty
            ? EtatVide(
                icone: Section.documents.icone,
                titre: l10n.documentsVideTitre,
                message: l10n.documentsVideMessage,
                action: FilledButton(
                  onPressed: ajouter,
                  child: Text(l10n.ajouterDocument),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espace.m),
                itemCount: documents.length,
                separatorBuilder: (_, _) => const SizedBox(height: Espace.s),
                itemBuilder: (_, i) {
                  final document = documents[i];
                  return CarteListe(
                    titre: document.nom,
                    detail: l10n.ajouteLe(
                      dates.formatMediumDate(document.ajouteLe),
                    ),
                    pied: l10n.lecteursSur(
                      document.lecteurs,
                      document.destinataires,
                    ),
                    etiquette: document.expire
                        ? Etiquette(l10n.expire, ton: TonEtiquette.discret)
                        : null,
                    onTap: () => context.go(Routes.document(document.id)),
                  );
                },
              ),
      ),
    );
  }
}
