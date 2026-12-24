import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bloc_infos.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/groupe_lignes.dart';
import '../../core/ui/message_alerte.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';
import 'contact_libelles.dart';
import 'contacts_repository.dart';
import 'historique_contact.dart';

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
    return Chargement(
      ref.watch(contactProvider(id)),
      squelette: const SqueletteFiche(),
      onReessayer: () => ref.invalidate(contactProvider(id)),
      contenu: builder,
      absent: EtatVide(
        icone: Icons.person_off_outlined,
        titre: l10n.contactIntrouvable,
        message: l10n.contactIntrouvableMessage,
      ),
    );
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
      EtatConsentement.aConfirmer => l10n.blocageAConfirmer,
      EtatConsentement.manquant => l10n.blocageSansConsentement,
      EtatConsentement.retire => l10n.blocageConsentementRetire,
      EtatConsentement.recu || EtatConsentement.exception => null,
    },
  };

  Future<void> _desabonner(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.desabonnerTitre,
      message: l10n.desabonnerMessage,
      action: l10n.desabonner,
      danger: true,
    );
    if (!oui || !context.mounted) return;
    await _agir(
      context,
      ref,
      (contacts) => contacts.desabonner(contact.id),
      l10n.desabonnementEnregistre,
    );
  }

  Future<void> _dispenser(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.accepterSansConfirmationTitre,
      message: l10n.accepterSansConfirmationMessage,
      action: l10n.accepter,
    );
    if (!oui || !context.mounted) return;
    await _agir(
      context,
      ref,
      (contacts) => contacts.dispenserDeConfirmation(contact.id),
      l10n.contactEnregistre,
    );
  }

  Future<void> _agir(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(ContactsRepository contacts) action,
    String succes,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    try {
      await action(ref.read(contactsRepositoryProvider));
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    }
    if (!context.mounted) return;
    ref.read(revisionContactsProvider.notifier).augmenter();
    ref.invalidate(contactProvider(contact.id));
    messages.showSnackBar(SnackBar(content: Text(succes)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final blocage = _blocage(l10n);
    final consentement = contact.consentement;
    final aConfirmer =
        contact.statut == StatutContact.actif &&
        contact.etatConsentement == EtatConsentement.aConfirmer;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.m),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _EnTete(contact),
              if (blocage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espace.m),
                  child: MessageAlerte(
                    blocage,
                    icone: aConfirmer
                        ? Icons.mark_email_unread_outlined
                        : Icons.block,
                  ),
                ),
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
              if (contact.tags.isNotEmpty)
                CarteTitree(
                  titre: l10n.centresInteret,
                  child: Wrap(
                    spacing: Espace.xs,
                    runSpacing: Espace.xs,
                    children: [
                      for (final tag in contact.tags)
                        Etiquette(tag, ton: TonEtiquette.actif),
                    ],
                  ),
                ),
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
                  if (contact.confirmeLe case final confirmeLe?)
                    (l10n.confirmation, dates.formatShortDate(confirmeLe))
                  else if (consentement.sansConfirmation)
                    (l10n.confirmation, l10n.confirmationNonDemandee)
                  else if (aConfirmer && contact.demandePrevue)
                    (l10n.confirmation, l10n.demandePrevue)
                  else if (contact.demandeLe case final demandeLe?
                      when aConfirmer)
                    (
                      l10n.confirmation,
                      l10n.demandeEnvoyee(dates.formatShortDate(demandeLe)),
                    ),
                  if (consentement.retrait case final retrait?)
                    (l10n.dateRetrait, dates.formatShortDate(retrait)),
                ],
              ]),
              CarteHistorique(contact.id),
              if (contact.statut == StatutContact.actif)
                GroupeLignes([
                  if (contact.peutRedemander)
                    ListTile(
                      leading: const Icon(Icons.forward_to_inbox_outlined),
                      title: Text(l10n.demanderConfirmation),
                      onTap: () => _agir(
                        context,
                        ref,
                        (contacts) => contacts.demanderConfirmation(contact.id),
                        l10n.demandePrevue,
                      ),
                    ),
                  if (aConfirmer &&
                      consentement?.base == BaseLegale.consentement)
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(l10n.accepterSansConfirmation),
                      onTap: () => _dispenser(context, ref),
                    ),
                  ListTile(
                    leading: const Icon(Icons.unsubscribe_outlined),
                    title: Text(l10n.enregistrerDesabonnement),
                    iconColor: BrandColors.cuivre,
                    textColor: BrandColors.cuivre,
                    onTap: () => _desabonner(context, ref),
                  ),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Qui est ce contact : tout tient au centre, l’adresse sur une seule ligne.
class _EnTete extends StatelessWidget {
  const _EnTete(this.contact);

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, Espace.xs, 0, Espace.l),
      child: Column(
        children: [
          Initiales(contact.nomAffiche, rayon: 36),
          const SizedBox(height: Espace.s),
          Text(
            contact.nomAffiche,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: Espace.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SelectableText(
              contact.email,
              maxLines: 1,
              style: text.bodyMedium!.copyWith(color: BrandColors.encreDouce),
            ),
          ),
          const SizedBox(height: Espace.s),
          Etiquette(
            contact.statut.libelle(AppLocalizations.of(context)),
            ton: contact.statut.ton,
          ),
        ],
      ),
    );
  }
}
