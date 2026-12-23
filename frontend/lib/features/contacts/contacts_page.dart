import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/role.dart';
import '../../core/auth/session.dart';
import '../../core/fichiers.dart';
import '../../core/navigation/coquille.dart';
import '../../core/navigation/section.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/navigation/menu_plus.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/filtre_menu.dart';
import '../../core/ui/pagination.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';
import 'contact_libelles.dart';
import 'contacts_repository.dart';

/// Liste des contacts : recherche, filtres et pagination.
class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  final _recherche = TextEditingController();
  final _pagination = GlobalKey();
  Timer? _attente;

  @override
  void dispose() {
    _attente?.cancel();
    _recherche.dispose();
    super.dispose();
  }

  void _appliquer(FiltreContacts filtre) =>
      ref.read(filtreContactsProvider.notifier).appliquer(filtre);

  /// Attend la fin de la frappe avant d’interroger le serveur.
  void _chercher(String texte) {
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 300), () {
      final filtre = ref.read(filtreContactsProvider);
      if (texte.trim() != filtre.recherche) {
        _appliquer(filtre.avec(recherche: texte.trim()));
      }
    });
  }

  /// La bordure au-dessus de la pagination touche la barre du bas quand il
  /// reste à faire défiler exactement la hauteur des deux.
  bool _suivreDefilement(ScrollMetrics liste) {
    final hauteur = _pagination.currentContext?.size?.height;
    ref
        .read(paginationVisibleProvider.notifier)
        .noter(hauteur != null && liste.extentAfter < hauteur + traitFin);
    return false;
  }

  void _effacer() {
    _attente?.cancel();
    _recherche.clear();
    _appliquer(const FiltreContacts());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filtre = ref.watch(filtreContactsProvider);
    final page = ref.watch(contactsProvider);
    ref.listen(contactsProvider, (_, page) {
      if (page.hasError || page.value?.total == 0) {
        ref.read(paginationVisibleProvider.notifier).noter(false);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contacts),
        actions: [
          if (MediaQuery.sizeOf(context).width >= Largeur.moyen) ...[
            FilledButton.tonalIcon(
              style: BoutonStyles.taille(TailleBouton.petit),
              onPressed: () => context.go(Routes.importContacts),
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(l10n.importer),
            ),
            const SizedBox(width: Espace.xs),
            FilledButton.icon(
              style: BoutonStyles.taille(TailleBouton.petit),
              onPressed: () => context.go(Routes.nouveauContact),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.ajouter),
            ),
          ] else ...[
            IconButton(
              tooltip: l10n.importer,
              onPressed: () => context.go(Routes.importContacts),
              icon: const Icon(Icons.upload_file),
            ),
            IconButton(
              tooltip: l10n.ajouter,
              onPressed: () => context.go(Routes.nouveauContact),
              icon: const Icon(Icons.add),
            ),
          ],
          _Menu(filtre: filtre),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final large = contraintes.maxWidth >= Largeur.moyen;
          final marge = large ? Espace.gouttiereLarge : Espace.gouttiereMobile;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(marge, Espace.m, marge, Espace.s),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SearchBar(
                      controller: _recherche,
                      hintText: l10n.rechercherContact,
                      leading: const Icon(Icons.search),
                      onChanged: _chercher,
                    ),
                  ),
                ),
              ),
              _Filtres(
                marge: marge,
                filtre: filtre,
                onAppliquer: _appliquer,
                onEffacer: _effacer,
              ),
              const SizedBox(height: Espace.xs),
              // Les anciens résultats restent affichés pendant le chargement.
              SizedBox(
                height: 2,
                child: page.isLoading && page.hasValue
                    ? const LinearProgressIndicator()
                    : null,
              ),
              Expanded(
                child: FonduSquelette(
                  enAttente: page.isLoading && !page.hasValue,
                  squelette: SqueletteLignes(
                    avatar: true,
                    marge: EdgeInsets.fromLTRB(marge, Espace.l, marge, 0),
                  ),
                  child: _resultats(l10n, page, filtre, large, marge),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _resultats(
    AppLocalizations l10n,
    AsyncValue<PageContacts> page,
    FiltreContacts filtre,
    bool large,
    double marge,
  ) {
    if (page.hasError && !page.isLoading) {
      return EtatErreur(onReessayer: () => ref.invalidate(contactsProvider));
    }
    final resultats = page.value;
    if (resultats == null) return const SizedBox.shrink();
    if (resultats.total == 0) {
      return filtre.estVide
          ? EtatVide(
              icone: Section.contacts.icone,
              titre: l10n.contactsVideTitre,
            )
          : EtatVide(
              icone: Icons.search_off,
              titre: l10n.aucunResultat,
              action: FilledButton.tonal(
                onPressed: _effacer,
                child: Text(l10n.effacerFiltres),
              ),
            );
    }

    final contacts = resultats.contacts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(marge, Espace.xs, marge, Espace.xs),
          child: Text(
            l10n.nombreContacts(resultats.total),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (large) _EnTete(marge: marge),
        const Divider(),
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) => _suivreDefilement(n.metrics),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (n) => _suivreDefilement(n.metrics),
              child: ListView.separated(
                // Une nouvelle page ou un nouveau filtre repart du haut.
                key: ValueKey(filtre),
                itemCount: contacts.length + 1,
                separatorBuilder: (_, i) => i == contacts.length - 1
                    ? Divider(color: BrandColors.encreBarre)
                    : const Divider(),
                itemBuilder: (context, i) => i == contacts.length
                    ? Pagination(
                        key: _pagination,
                        parPage: ContactsRepository.parPage,
                        page: filtre.page,
                        total: resultats.total,
                        marge: marge,
                        onPage: (page) => _appliquer(filtre.avec(page: page)),
                      )
                    : _Ligne(contact: contacts[i], large: large, marge: marge),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Actions moins courantes, adresses bloquées et export, puis les autres
/// sections.
class _Menu extends ConsumerWidget {
  const _Menu({required this.filtre});

  final FiltreContacts filtre;

  Future<void> _exporter(
    BuildContext context,
    WidgetRef ref,
    EnregistrerFichier enregistrer,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    try {
      final octets = await ref
          .read(contactsRepositoryProvider)
          .exporter(filtre);
      if (await enregistrer('contacts.csv', octets)) {
        messages.showSnackBar(SnackBar(content: Text(l10n.contactsExportes)));
      }
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enregistrer = ref.watch(enregistrerFichierProvider);
    final peut =
        ref.watch(sessionAfficheeProvider)?.peut(Droit.exporterContacts) ??
        false;
    return MenuPlus(
      actions: [
        (
          icone: Icons.block,
          libelle: l10n.adressesBloquees,
          onTap: () => context.go(Routes.adressesBloquees),
        ),
        if (peut && enregistrer != null)
          (
            icone: Icons.download,
            libelle: filtre.estVide
                ? l10n.exporterTout
                : l10n.exporterResultats,
            onTap: () => _exporter(context, ref, enregistrer),
          ),
      ],
    );
  }
}

class _Filtres extends ConsumerWidget {
  const _Filtres({
    required this.marge,
    required this.filtre,
    required this.onAppliquer,
    required this.onEffacer,
  });

  final double marge;
  final FiltreContacts filtre;
  final ValueChanged<FiltreContacts> onAppliquer;
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final choix = ref.watch(choixFiltresProvider).value;

    FiltreMenu<String> texte(
      String nom,
      String? valeur,
      List<String>? choix,
      ValueChanged<String?> onChoisir,
    ) => FiltreMenu(
      nom: nom,
      tous: l10n.tous,
      valeur: valeur,
      choix: choix ?? const [],
      libelle: (v) => v,
      onChoisir: onChoisir,
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: marge),
      child: Row(
        spacing: Espace.xs,
        children: [
          FiltreMenu<StatutContact>(
            nom: l10n.statut,
            tous: l10n.tous,
            valeur: filtre.statut,
            choix: StatutContact.values,
            libelle: (v) => v.libelle(l10n),
            onChoisir: (v) => onAppliquer(filtre.avec(statut: () => v)),
          ),
          FiltreMenu<EtatConsentement>(
            nom: l10n.consentement,
            tous: l10n.tous,
            valeur: filtre.consentement,
            choix: EtatConsentement.values,
            libelle: (v) => l10n.consentementValeur(v.libelle(l10n)),
            onChoisir: (v) => onAppliquer(filtre.avec(consentement: () => v)),
          ),
          texte(
            l10n.secteur,
            filtre.secteur,
            choix?.secteurs,
            (v) => onAppliquer(filtre.avec(secteur: () => v)),
          ),
          texte(
            l10n.ville,
            filtre.ville,
            choix?.villes,
            (v) => onAppliquer(filtre.avec(ville: () => v)),
          ),
          texte(
            l10n.centreInteret,
            filtre.tag,
            choix?.tags,
            (v) => onAppliquer(filtre.avec(tag: () => v)),
          ),
          if (!filtre.estVide)
            TextButton(onPressed: onEffacer, child: Text(l10n.effacerFiltres)),
        ],
      ),
    );
  }
}

/// Largeurs relatives des colonnes, communes à l’en-tête et aux lignes.
const _colonnes = [5, 4, 3, 3, 3];

class _EnTete extends StatelessWidget {
  const _EnTete({required this.marge});

  final double marge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titres = [
      l10n.contact,
      l10n.entreprise,
      l10n.ville,
      l10n.consentement,
      l10n.statut,
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: marge, vertical: Espace.xs),
      child: Row(
        spacing: Espace.m,
        children: [
          for (final (i, titre) in titres.indexed)
            Expanded(
              flex: _colonnes[i],
              child: Text(
                titre,
                style: Theme.of(context).dataTableTheme.headingTextStyle,
              ),
            ),
        ],
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({
    required this.contact,
    required this.large,
    required this.marge,
  });

  final Contact contact;
  final bool large;
  final double marge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget cellule(String valeur, [TextStyle? style]) => Text(
      valeur,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style ?? text.bodySmall!.copyWith(color: BrandColors.encre),
    );
    final etiquette = Etiquette(
      contact.statut.libelle(l10n),
      ton: contact.statut.ton,
    );
    final identite = Row(
      children: [
        Initiales(contact.nomAffiche),
        const SizedBox(width: Espace.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cellule(contact.nomAffiche, text.titleMedium),
              cellule(contact.email, text.bodySmall),
            ],
          ),
        ),
      ],
    );

    return InkWell(
      onTap: () => context.go(Routes.contact(contact.id)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: marge, vertical: Espace.s),
        child: Row(
          spacing: large ? Espace.m : Espace.xs,
          children: large
              ? [
                  Expanded(flex: _colonnes[0], child: identite),
                  Expanded(
                    flex: _colonnes[1],
                    child: cellule(contact.entreprise),
                  ),
                  Expanded(flex: _colonnes[2], child: cellule(contact.ville)),
                  Expanded(
                    flex: _colonnes[3],
                    child: cellule(contact.etatConsentement.libelle(l10n)),
                  ),
                  Expanded(
                    flex: _colonnes[4],
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: etiquette,
                    ),
                  ),
                ]
              : [Expanded(child: identite), etiquette],
        ),
      ),
    );
  }
}
