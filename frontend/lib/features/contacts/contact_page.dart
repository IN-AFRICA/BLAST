import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/confirmer.dart';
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

  Future<void> _supprimer(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.supprimerContactTitre,
      message: l10n.supprimerContactMessage,
      action: l10n.supprimer,
      danger: true,
    );
    if (!oui || !context.mounted) return;
    try {
      await ref.read(contactsRepositoryProvider).supprimer(id);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    }
    if (!context.mounted) return;
    ref.invalidate(contactsProvider);
    ref.invalidate(choixFiltresProvider);
    router.go(Routes.contacts);
    messages.showSnackBar(SnackBar(content: Text(l10n.contactSupprime)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trouve = ref.watch(contactProvider(id)).value != null;
    return Scaffold(
      appBar: AppBar(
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
              onPressed: () => _supprimer(context, ref),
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
      AsyncValue(hasError: true) => EtatVide(
        icone: Icons.cloud_off_outlined,
        titre: l10n.chargementImpossible,
        message: l10n.chargementImpossibleMessage,
        action: FilledButton.tonal(
          onPressed: () => ref.invalidate(contactProvider(id)),
          child: Text(l10n.reessayer),
        ),
      ),
      _ => EtatVide(
        icone: Icons.person_off_outlined,
        titre: l10n.contactIntrouvable,
        message: l10n.contactIntrouvableMessage,
      ),
    };
  }
}

class _Fiche extends StatelessWidget {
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
      EtatConsentement.recu => null,
    },
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final blocage = _blocage(l10n);
    final consentement = contact.consentement;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.l),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Initiales(contact.nomAffiche, rayon: 32),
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
                const SizedBox(height: Espace.l),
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
              const SizedBox(height: Espace.l),
              _Bloc(l10n.activite, [
                (l10n.entreprise, contact.entreprise),
                (l10n.poste, contact.poste),
                (l10n.secteur, contact.secteur),
                (l10n.tailleEntreprise, contact.taille),
                (l10n.categorie, contact.categorie),
              ]),
              _Bloc(l10n.localisation, [
                (l10n.ville, contact.ville),
                (l10n.province, contact.province),
                (l10n.pays, contact.pays),
              ]),
              _Bloc(l10n.centresInteret, [
                (l10n.centresInteret, contact.tags.join(', ')),
              ]),
              _Bloc(l10n.consentement, [
                (l10n.etat, contact.etatConsentement.libelle(l10n)),
                if (consentement != null) ...[
                  (l10n.date, dates.formatShortDate(consentement.date)),
                  (l10n.canal, consentement.canal),
                  (l10n.texteAccepte, consentement.texte),
                  if (consentement.retrait case final retrait?)
                    (l10n.dateRetrait, dates.formatShortDate(retrait)),
                ],
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte titrée d’informations, sous la forme libellé et valeur.
class _Bloc extends StatelessWidget {
  const _Bloc(this.titre, this.lignes);

  final String titre;
  final List<(String, String)> lignes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.m),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Espace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titre, style: text.titleLarge),
              for (final (libelle, valeur) in lignes) ...[
                const SizedBox(height: Espace.s),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espace.m,
                  children: [
                    // Le titre suffit quand la carte n’a que cette valeur.
                    if (libelle != titre)
                      Expanded(
                        flex: 2,
                        child: Text(libelle, style: text.bodySmall),
                      ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        valeur.isEmpty ? l10n.nonRenseigne : valeur,
                        style: text.bodySmall!.copyWith(
                          color: valeur.isEmpty
                              ? BrandColors.encreIndice
                              : BrandColors.encre,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
