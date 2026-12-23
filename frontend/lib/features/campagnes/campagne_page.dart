import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/session.dart';
import '../../core/dates.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bloc_infos.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/filtre_menu.dart';
import '../../core/ui/pagination.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import '../contacts/contacts_repository.dart';
import '../modeles/apercu_modele.dart';
import '../statistiques/statistiques_page.dart';
import '../statistiques/tuiles_bilan.dart';
import 'campagne.dart';
import 'campagne_libelles.dart';
import 'campagnes_repository.dart';
import 'dialogues.dart';

/// Une campagne : la préparer, la lancer, puis suivre l’envoi.
class CampagnePage extends ConsumerWidget {
  const CampagnePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Un envoi peut désabonner des contacts : leurs listes sont à relire.
    ref.listen(campagneProvider(id), (avant, apres) {
      final (avantBilan, apresBilan) = (
        avant?.value?.bilan,
        apres.value?.bilan,
      );
      if (avantBilan != null &&
          apresBilan != null &&
          avantBilan.traites != apresBilan.traites) {
        ref.read(revisionContactsProvider.notifier).augmenter();
      }
    });
    final charge = ref.watch(campagneProvider(id));
    final campagne = charge.value;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(campagne?.nom ?? l10n.campagne),
        actions: [
          if (campagne?.etat == EtatCampagne.brouillon) ...[
            IconButton(
              tooltip: l10n.modifier,
              onPressed: () => context.go(Routes.modifierCampagne(id)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => supprimerAvecAccord(
                context,
                titre: l10n.supprimerCampagneTitre,
                message: l10n.supprimerCampagneMessage,
                supprimer: () =>
                    ref.read(campagnesRepositoryProvider).supprimer(id),
                succes: l10n.campagneSupprimee,
                apres: () {
                  ref.invalidate(campagnesProvider);
                  context.go(Routes.campagnes);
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
        squelette: const SqueletteBilan(),
        onReessayer: () => ref.invalidate(campagneProvider(id)),
        contenu: _Contenu.new,
        absent: EtatVide(
          icone: Icons.campaign_outlined,
          titre: l10n.campagneIntrouvable,
          message: l10n.campagneIntrouvableMessage,
        ),
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.campagne);

  final Campagne campagne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = campagne;
    final message = c.message;
    String date(DateTime d) => dateEtHeure(context, d);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.m),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Etat(c),
              if (c.etat.lancee) ...[
                TuilesBilan(c.bilan),
                const SizedBox(height: Espace.s),
              ],
              BlocInfos(l10n.resume, [
                (l10n.destinataires, cibleDe(c, l10n)),
                (l10n.modele, message?.nom ?? l10n.modeleSupprimeChoisi),
                (l10n.objetMessage, message?.objet ?? ''),
                (
                  l10n.rythmeEnvoi,
                  l10n.rythme('${c.parLot}', '${c.pauseMinutes}'),
                ),
                if (c.parHeure > 0)
                  (l10n.limiteEnvoi, l10n.messagesParHeure('${c.parHeure}')),
                if (c.testeeLe case final test?) (l10n.dernierTest, date(test)),
                if (c.lanceeLe case final lancee?)
                  (l10n.lanceeLe, date(lancee)),
                if (c.termineeLe case final fin?)
                  (
                    c.etat == EtatCampagne.annulee
                        ? l10n.annuleeLe
                        : l10n.termineeLe,
                    date(fin),
                  ),
              ]),
              if (message != null)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    shape: const Border(),
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: Espace.m,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      Espace.m,
                      0,
                      Espace.m,
                      Espace.m,
                    ),
                    title: Text(
                      l10n.apercu,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    children: [
                      ApercuModele(objet: message.objet, html: message.html),
                    ],
                  ),
                ),
              if (c.etat.lancee) ...[
                const SizedBox(height: Espace.s),
                _Destinataires(c.id),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Où en est la campagne, et ce qu’on peut faire maintenant.
class _Etat extends ConsumerStatefulWidget {
  const _Etat(this.campagne);

  final Campagne campagne;

  @override
  ConsumerState<_Etat> createState() => _EtatState();
}

class _EtatState extends ConsumerState<_Etat> {
  bool _enCours = false;

  CampagnesRepository get _depot => ref.read(campagnesRepositoryProvider);

  Future<void> _agir(Future<void> Function() action, String succes) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() => _enCours = true);
    var message = succes;
    try {
      await action();
    } on Exception catch (erreur) {
      message = refusDe(erreur, l10n);
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    // Même après un échec : l’état a pu changer entre-temps.
    ref.invalidate(campagneProvider(widget.campagne.id));
    ref.invalidate(campagnesProvider);
    // Remplace le message précédent, qui parle d’un état dépassé.
    messages
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _tester() async {
    final l10n = AppLocalizations.of(context);
    final adresses = await demanderAdressesTest(
      context,
      ref.read(sessionProvider)?.email ?? '',
    );
    if (adresses == null || !mounted) return;
    await _agir(
      () => _depot.envoyerTest(widget.campagne.id, adresses),
      l10n.testEnvoye(adresses.join(', ')),
    );
  }

  Future<void> _lancer() async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    // Le nombre de destinataires annoncé doit être celui de maintenant.
    final Campagne? campagne;
    setState(() => _enCours = true);
    try {
      campagne = await ref.refresh(campagneProvider(widget.campagne.id).future);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
    if (campagne == null || !campagne.prete || !mounted) return;
    final reponse = await demanderLancement(context, campagne);
    if (reponse == null || !mounted) return;
    await _agir(
      () => _depot.lancer(widget.campagne.id, quand: reponse.quand),
      reponse.quand == null ? l10n.campagneLancee : l10n.campagneProgrammee,
    );
  }

  Future<void> _annulerEnvoi() async {
    final l10n = AppLocalizations.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.annulerEnvoiTitre,
      message: l10n.annulerEnvoiMessage,
      action: l10n.arreterEnvoi,
      danger: true,
    );
    if (!oui || !mounted) return;
    await _agir(() => _depot.annuler(widget.campagne.id), l10n.envoiArrete);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = widget.campagne;
    final blocage = c.etat != EtatCampagne.brouillon || c.prete
        ? null
        : c.message == null
        ? l10n.lancementSansModele
        : c.audience == null
        ? l10n.lancementSansSegment
        : l10n.lancementSansContact;
    VoidCallback? si(bool possible, VoidCallback action) =>
        possible && !_enCours ? action : null;
    final arreter = TextButton(
      style: BoutonStyles.lienDanger,
      onPressed: si(true, _annulerEnvoi),
      child: Text(l10n.arreterEnvoi),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.s),
      child: Card(
        color: BrandColors.brume,
        child: Padding(
          padding: const EdgeInsets.all(Espace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Etiquette(c.etat.libelle(l10n), ton: c.etat.ton),
              const SizedBox(height: Espace.s),
              Text(avancementDe(c, context), style: text.titleSmall),
              if (c.etat == EtatCampagne.enCours ||
                  c.etat == EtatCampagne.enPause) ...[
                const SizedBox(height: Espace.s),
                LinearProgressIndicator(
                  value: c.bilan.destinataires == 0
                      ? 0
                      : c.bilan.traites / c.bilan.destinataires,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(Rayon.petit),
                  backgroundColor: BrandColors.ciel,
                ),
              ],
              if (blocage != null) ...[
                const SizedBox(height: Espace.xs),
                Text(
                  blocage,
                  style: text.bodyMedium!.copyWith(color: BrandColors.cuivre),
                ),
              ],
              if (c.etat != EtatCampagne.terminee &&
                  c.etat != EtatCampagne.annulee) ...[
                const SizedBox(height: Espace.m),
                Wrap(
                  spacing: Espace.s,
                  runSpacing: Espace.xs,
                  children: switch (c.etat) {
                    EtatCampagne.brouillon => [
                      FilledButton(
                        onPressed: si(c.prete, _lancer),
                        child: Text(l10n.lancer),
                      ),
                      ElevatedButton(
                        onPressed: si(c.message != null, _tester),
                        child: Text(l10n.envoyerTest),
                      ),
                    ],
                    EtatCampagne.programmee => [
                      ElevatedButton(
                        onPressed: si(
                          true,
                          () => _agir(
                            () => _depot.annuler(c.id),
                            l10n.programmationAnnulee,
                          ),
                        ),
                        child: Text(l10n.annulerProgrammation),
                      ),
                    ],
                    EtatCampagne.enCours => [
                      ElevatedButton(
                        onPressed: si(
                          true,
                          () => _agir(
                            () => _depot.suspendre(c.id),
                            l10n.envoiSuspendu,
                          ),
                        ),
                        child: Text(l10n.suspendre),
                      ),
                      arreter,
                    ],
                    _ => [
                      FilledButton(
                        onPressed: si(
                          true,
                          () => _agir(
                            () => _depot.reprendre(c.id),
                            l10n.envoiRepris,
                          ),
                        ),
                        child: Text(l10n.reprendre),
                      ),
                      arreter,
                    ],
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Destinataires extends ConsumerStatefulWidget {
  const _Destinataires(this.campagneId);

  final String campagneId;

  @override
  ConsumerState<_Destinataires> createState() => _DestinatairesState();
}

class _DestinatairesState extends ConsumerState<_Destinataires> {
  EtatEnvoi? _etat;
  int _page = 0;

  String _reactions(Envoi envoi, AppLocalizations l10n) => [
    if (envoi.clique) l10n.aClique,
    if (envoi.desabonne) l10n.statutDesabonne,
    if (envoi.plainte) l10n.statutPlainte,
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final demande = (id: widget.campagneId, etat: _etat, page: _page);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Espace.m,
              runSpacing: Espace.xs,
              children: [
                Text(l10n.destinataires, style: text.titleLarge),
                FiltreMenu<EtatEnvoi>(
                  nom: l10n.etat,
                  tous: l10n.tous,
                  valeur: _etat,
                  choix: EtatEnvoi.values,
                  libelle: (e) => e.libelle(l10n),
                  onChoisir: (e) => setState(() {
                    _etat = e;
                    _page = 0;
                  }),
                ),
              ],
            ),
            const SizedBox(height: Espace.s),
            Chargement(
              ref.watch(destinatairesProvider(demande)),
              squelette: const SqueletteLignes(nombre: 4),
              onReessayer: () => ref.invalidate(destinatairesProvider(demande)),
              contenu: (liste) => liste.total == 0
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: Espace.m),
                      child: Text(
                        l10n.aucunDestinataire,
                        style: text.bodyMedium,
                      ),
                    )
                  : Column(
                      children: [
                        for (final envoi in liste.envois) ...[
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: Espace.xs,
                            ),
                            child: Row(
                              spacing: Espace.s,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(envoi.nom, style: text.titleSmall),
                                      if (envoi.nom != envoi.email)
                                        Text(
                                          envoi.email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: text.bodySmall,
                                        ),
                                      if (_reactions(envoi, l10n) case final r
                                          when r.isNotEmpty)
                                        Text(r, style: text.bodySmall),
                                    ],
                                  ),
                                ),
                                Etiquette(
                                  envoi.etat.libelle(l10n),
                                  ton: envoi.etat.ton,
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Divider(),
                        Pagination(
                          page: _page,
                          parPage: CampagnesRepository.parPage,
                          total: liste.total,
                          onPage: (page) => setState(() => _page = page),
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
