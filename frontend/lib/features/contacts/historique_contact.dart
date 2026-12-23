import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bloc_infos.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/pagination.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';
import '../statistiques/tuiles_bilan.dart';
import 'contacts_repository.dart';
import 'historique.dart';

/// Chiffres d’un contact et ses derniers événements, sur sa fiche.
class CarteHistorique extends ConsumerWidget {
  const CarteHistorique(this.id, {super.key});

  final String id;

  static const _nombre = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final demande = historiqueProvider((id: id, page: 0));
    return CarteTitree(
      titre: l10n.historique,
      child: Chargement(
        ref.watch(demande),
        squelette: const SqueletteLignes(nombre: 3, avatar: true),
        onReessayer: () => ref.invalidate(demande),
        contenu: (historique) => historique.bilan.destinataires == 0
            ? Text(l10n.aucunMessageRecu)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Chiffres(historique.bilan),
                  for (final e in historique.evenements.take(_nombre)) ...[
                    const Divider(),
                    _Ligne(e),
                  ],
                  if (historique.total > _nombre) ...[
                    const Divider(),
                    Align(
                      child: TextButton(
                        onPressed: () =>
                            context.go(Routes.historiqueContact(id)),
                        child: Text(l10n.toutVoir),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Tous les événements d’un contact, page par page.
class HistoriquePage extends ConsumerStatefulWidget {
  const HistoriquePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends ConsumerState<HistoriquePage> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demande = historiqueProvider((id: widget.id, page: _page));
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(l10n.historique)),
      body: Chargement(
        ref.watch(demande),
        squelette: const SqueletteLignes(
          avatar: true,
          marge: EdgeInsets.all(Espace.m),
          largeur: Largeur.texte,
        ),
        onReessayer: () => ref.invalidate(demande),
        contenu: (historique) => historique.total == 0
            ? EtatVide(icone: Icons.history, titre: l10n.aucunMessageRecu)
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: Espace.m),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Largeur.texte),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final e in historique.evenements) ...[
                          _Ligne(e),
                          const Divider(),
                        ],
                        if (historique.total > ContactsRepository.parPage)
                          Pagination(
                            page: _page,
                            parPage: ContactsRepository.parPage,
                            total: historique.total,
                            onPage: (page) => setState(() => _page = page),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Chiffres extends StatelessWidget {
  const _Chiffres(this.bilan);

  final Bilan bilan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espace.xs),
      child: Row(
        children: [
          for (final (libelle, valeur) in [
            (l10n.statRecus, bilan.remis),
            (l10n.statOuvertures, bilan.ouverts),
            (l10n.statClics, bilan.cliques),
          ])
            Expanded(
              child: MergeSemantics(
                child: Column(
                  children: [
                    Text(nombre(context, valeur), style: text.headlineSmall),
                    Text(libelle, style: text.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne(this.evenement);

  final Evenement evenement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (:type, :date, :campagne, :detail, campagneId: _) = evenement;
    final couleur = type.alerte ? BrandColors.cuivre : BrandColors.cobalt;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Espace.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Espace.s,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: couleur.withValues(alpha: 0.08),
              child: Icon(type.icone, size: 18, color: couleur),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.libelle(l10n), style: text.titleSmall),
                  Text(campagne, style: text.bodySmall),
                  if (detail.isNotEmpty)
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  Text(
                    dateEtHeure(context, date),
                    style: text.bodySmall!.copyWith(
                      color: BrandColors.encreIndice,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on TypeEvenement {
  bool get alerte => switch (this) {
    TypeEvenement.rebond ||
    TypeEvenement.plainte ||
    TypeEvenement.desabonne => true,
    _ => false,
  };

  IconData get icone => switch (this) {
    TypeEvenement.envoye => Icons.send_outlined,
    TypeEvenement.ouvert => Icons.drafts_outlined,
    TypeEvenement.clique => Icons.ads_click,
    TypeEvenement.consulte => Icons.lock_open_outlined,
    TypeEvenement.rebond => Icons.undo,
    TypeEvenement.plainte => Icons.report_outlined,
    TypeEvenement.desabonne => Icons.unsubscribe_outlined,
  };

  String libelle(AppLocalizations l10n) => switch (this) {
    TypeEvenement.envoye => l10n.evenementEnvoye,
    TypeEvenement.ouvert => l10n.evenementOuvert,
    TypeEvenement.clique => l10n.evenementClique,
    TypeEvenement.consulte => l10n.evenementConsulte,
    TypeEvenement.rebond => l10n.evenementRebond,
    TypeEvenement.plainte => l10n.evenementPlainte,
    TypeEvenement.desabonne => l10n.evenementDesabonne,
  };
}
