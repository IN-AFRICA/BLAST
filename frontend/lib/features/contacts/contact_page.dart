import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bloc_infos.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';
import 'contact_libelles.dart';
import 'contacts_repository.dart';

/// Fiche d’un contact.
class ContactPage extends ConsumerWidget {
  const ContactPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trouve = ref.watch(contactProvider(id)).value != null;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(l10n.ficheContact),
        actions: [
          if (trouve) ...[
            IconButton(
              tooltip: l10n.modifier,
              onPressed: () => context.go(Routes.modifierContact(id)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => supprimerAvecAccord(
                context,
                titre: l10n.supprimerContactTitre,
                message: l10n.supprimerContactMessage,
                supprimer: () =>
                    ref.read(contactsRepositoryProvider).supprimer(id),
                succes: l10n.contactSupprime,
                apres: () {
                  ref.read(revisionContactsProvider.notifier).augmenter();
                  context.go(Routes.contacts);
                },
              ),
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: Espace.xs),
          ],
        ],
      ),
      body: ChargementContact(id: id, builder: _Fiche.new),
    );
  }
}

/// Charge un contact, avec les écrans d’attente, d’erreur et d’absence.
class ChargementContact extends ConsumerWidget {
  const ChargementContact({super.key, required this.id, required this.builder});

  final String id;
  final Widget Function(Contact contact) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(contactProvider(id))) {
      AsyncValue(value: final contact?) => builder(contact),
      AsyncValue(isLoading: true) => const Center(
        child: CircularProgressIndicator(),
      ),
      AsyncValue(hasError: true) => EtatErreur(
        onReessayer: () => ref.invalidate(contactProvider(id)),
      ),
      _ => EtatVide(
        icone: Icons.person_off_outlined,
        titre: l10n.contactIntrouvable,
        message: l10n.contactIntrouvableMessage,
      ),
    };
  }
}

class _Fiche extends ConsumerWidget {
  const _Fiche(this.contact);

  final Contact contact;

  /// Pourquoi ce contact ne recevra rien, ou null s’il est joignable. Le
  /// serveur refait cette vérification avant chaque envoi.
  String? _blocage(AppLocalizations l10n) => switch (contact.statut) {
    StatutContact.desabonne => l10n.blocageDesabonne,
    StatutContact.rebond => l10n.blocageRebond,
    StatutContact.plainte => l10n.blocagePlainte,
    StatutContact.actif => switch (contact.etatConsentement) {
      EtatConsentement.manquant => l10n.blocageSansConsentement,
      EtatConsentement.retire => l10n.blocageConsentementRetire,
      EtatConsentement.recu || EtatConsentement.exception => null,
    },
  };

  Future<void> _desabonner(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.desabonnerTitre,
      message: l10n.desabonnerMessage,
      action: l10n.desabonner,
      danger: true,
    );
    if (!oui || !context.mounted) return;
    try {
      await ref.read(contactsRepositoryProvider).desabonner(contact.id);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    }
    if (!context.mounted) return;
    ref.read(revisionContactsProvider.notifier).augmenter();
    ref.invalidate(contactProvider(contact.id));
    messages.showSnackBar(
      SnackBar(content: Text(l10n.desabonnementEnregistre)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final blocage = _blocage(l10n);
    final consentement = contact.consentement;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.m),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Initiales(contact.nomAffiche, rayon: 28),
                  const SizedBox(width: Espace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contact.nomAffiche, style: text.headlineSmall),
                        const SizedBox(height: Espace.xxs),
                        SelectableText(contact.email, style: text.bodySmall),
                        const SizedBox(height: Espace.xs),
                        Etiquette(
                          contact.statut.libelle(l10n),
                          ton: contact.statut.ton,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (blocage != null) ...[
                const SizedBox(height: Espace.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.block, color: BrandColors.cuivre),
                    const SizedBox(width: Espace.s),
                    Expanded(
                      child: Text(
                        blocage,
                        style: text.bodyMedium!.copyWith(
                          color: BrandColors.cuivre,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Espace.m),
              BlocInfos(l10n.activite, [
                (l10n.entreprise, contact.entreprise),
                (l10n.poste, contact.poste),
                (l10n.secteur, contact.secteur),
                (l10n.tailleEntreprise, contact.taille),
                (l10n.categorie, contact.categorie),
              ]),
              BlocInfos(l10n.localisation, [
                (l10n.ville, contact.ville),
                (l10n.province, contact.province),
                (l10n.pays, contact.pays),
              ]),
              BlocInfos(l10n.centresInteret, [
                (l10n.centresInteret, contact.tags.join(', ')),
              ]),
              BlocInfos(l10n.consentement, [
                (l10n.etat, contact.etatConsentement.libelle(l10n)),
                if (consentement != null) ...[
                  (l10n.date, dates.formatShortDate(consentement.date)),
                  if (consentement.base == BaseLegale.consentement) ...[
                    (l10n.canal, consentement.canal),
                    (l10n.texteAccepte, consentement.texte),
                  ] else ...[
                    (l10n.motif, consentement.base.libelle(l10n)),
                    (l10n.justification, consentement.texte),
                  ],
                  if (consentement.retrait case final retrait?)
                    (l10n.dateRetrait, dates.formatShortDate(retrait)),
                ],
              ]),
              if (contact.statut == StatutContact.actif)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: BoutonStyles.lienDanger,
                    onPressed: () => _desabonner(context, ref),
                    child: Text(l10n.enregistrerDesabonnement),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
