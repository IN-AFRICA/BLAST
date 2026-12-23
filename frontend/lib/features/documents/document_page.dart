import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/dates.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bloc_infos.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/groupe_lignes.dart';
import '../../core/ui/message_alerte.dart';
import '../../core/ui/pagination.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'dialogue_document.dart';
import 'document.dart';
import 'documents_repository.dart';

class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final charge = ref.watch(documentProvider(id));

    Future<void> modifier(Document document) async {
      final modifie = await editerDocument(context, document);
      if (modifie == null || !context.mounted) return;
      ref.invalidate(documentProvider(id));
      ref.invalidate(documentsProvider);
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(l10n.document),
        actions: [
          if (charge.value case final document?) ...[
            IconButton(
              tooltip: l10n.modifier,
              onPressed: () => modifier(document),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => supprimerAvecAccord(
                context,
                titre: l10n.supprimerDocumentTitre,
                message: l10n.supprimerDocumentMessage,
                supprimer: () =>
                    ref.read(documentsRepositoryProvider).supprimer(id),
                succes: l10n.documentSupprime,
                apres: () {
                  ref.invalidate(documentsProvider);
                  context.go(Routes.documents);
                },
              ),
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: Espace.xs),
          ],
        ],
      ),
      body: Chargement(
        charge,
        squelette: const Padding(
          padding: EdgeInsets.all(Espace.m),
          child: Column(
            spacing: Espace.s,
            children: [SqueletteInfos(), SqueletteInfos(lignes: 3)],
          ),
        ),
        onReessayer: () => ref.invalidate(documentProvider(id)),
        contenu: _Fiche.new,
        absent: EtatVide(
          icone: Icons.lock_outline,
          titre: l10n.documentIntrouvable,
          message: l10n.modeleIntrouvableMessage,
        ),
      ),
    );
  }
}

class _Fiche extends StatelessWidget {
  const _Fiche(this.document);

  final Document document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);

    Future<void> copier() async {
      await Clipboard.setData(ClipboardData(text: document.url));
      messages.showSnackBar(SnackBar(content: Text(l10n.copie)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.m),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (document.expire)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espace.s),
                  child: MessageAlerte(
                    l10n.documentExpire,
                    icone: Icons.lock_clock_outlined,
                  ),
                ),
              BlocInfos(document.nom, [
                (l10n.fichier, document.fichier),
                (l10n.taille, _taille(context, document.taille)),
                (l10n.ajoute, dates.formatMediumDate(document.ajouteLe)),
                (
                  l10n.disponibleJusquau,
                  switch (document.expireLe) {
                    final date? => dates.formatMediumDate(date),
                    null => l10n.sansLimite,
                  },
                ),
              ]),
              GroupeLignes([
                ListTile(
                  leading: const Icon(Icons.link),
                  title: Text(l10n.copierLien),
                  onTap: copier,
                ),
              ]),
              const SizedBox(height: Espace.s),
              _Consultations(document),
            ],
          ),
        ),
      ),
    );
  }
}

String _taille(BuildContext context, int octets) {
  final format = NumberFormat.decimalPatternDigits(
    locale: Localizations.localeOf(context).toString(),
    decimalDigits: octets < 1024 * 1024 ? 0 : 1,
  );
  final l10n = AppLocalizations.of(context);
  return octets < 1024 * 1024
      ? l10n.kilooctets(format.format((octets / 1024).ceil()))
      : l10n.megaoctets(format.format(octets / (1024 * 1024)));
}

class _Consultations extends ConsumerStatefulWidget {
  const _Consultations(this.document);

  final Document document;

  @override
  ConsumerState<_Consultations> createState() => _ConsultationsState();
}

class _ConsultationsState extends ConsumerState<_Consultations> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final document = widget.document;
    final demande = consultationsProvider((id: document.id, page: _page));

    Widget ligne(Consultation c) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Espace.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.nom.isEmpty ? c.email : c.nom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
          Text(dateEtHeure(context, c.date), style: text.bodySmall),
        ],
      ),
    );

    return CarteTitree(
      titre: l10n.consultations,
      child: Chargement(
        ref.watch(demande),
        squelette: const SqueletteLignes(nombre: 3),
        onReessayer: () => ref.invalidate(demande),
        contenu: (page) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.lecteursSur(document.lecteurs, document.destinataires),
              style: text.bodySmall,
            ),
            for (final c in page.consultations) ...[
              if (c != page.consultations.first) const Divider(),
              ligne(c),
            ],
            if (page.total > DocumentsRepository.parPage)
              Pagination(
                page: _page,
                parPage: DocumentsRepository.parPage,
                total: page.total,
                onPage: (page) => setState(() => _page = page),
              ),
          ],
        ),
      ),
    );
  }
}
