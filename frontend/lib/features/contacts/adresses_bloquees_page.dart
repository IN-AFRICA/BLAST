import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/texte.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/pagination.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'contact_libelles.dart';
import 'contacts_repository.dart';

/// Liste de suppression : adresses qui ne recevront plus rien. On peut en
/// ajouter, jamais en retirer.
class AdressesBloqueesPage extends ConsumerStatefulWidget {
  const AdressesBloqueesPage({super.key});

  @override
  ConsumerState<AdressesBloqueesPage> createState() =>
      _AdressesBloqueesPageState();
}

class _AdressesBloqueesPageState extends ConsumerState<AdressesBloqueesPage> {
  int _page = 0;

  Future<void> _bloquer() async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    final email = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogueBloquer(),
    );
    if (email == null || !mounted) return;
    try {
      await ref.read(contactsRepositoryProvider).bloquer(email);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    }
    if (!mounted) return;
    ref.read(revisionContactsProvider.notifier).augmenter();
    messages.showSnackBar(SnackBar(content: Text(l10n.adresseBloquee(email))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(l10n.adressesBloquees),
        actions: [
          FilledButton(
            style: BoutonStyles.taille(TailleBouton.petit),
            onPressed: _bloquer,
            child: Text(l10n.bloquer),
          ),
          const SizedBox(width: Espace.m),
        ],
      ),
      body: Chargement(
        ref.watch(adressesBloqueesProvider(_page)),
        squelette: const SqueletteLignes(
          marge: EdgeInsets.symmetric(horizontal: Espace.m),
          largeur: Largeur.texte,
        ),
        onReessayer: () => ref.invalidate(adressesBloqueesProvider),
        contenu: (liste) => liste.total == 0
            ? EtatVide(icone: Icons.block, titre: l10n.aucuneAdresseBloquee)
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: Espace.m),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: Largeur.texte,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final adresse in liste.adresses) ...[
                            if (adresse != liste.adresses.first)
                              const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: Espace.s,
                              ),
                              child: Row(
                                spacing: Espace.s,
                                children: [
                                  Expanded(
                                    child: Text(
                                      adresse.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall!
                                          .copyWith(color: BrandColors.encre),
                                    ),
                                  ),
                                  Etiquette(
                                    adresse.raison.libelle(l10n),
                                    ton: adresse.raison.ton,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Divider(),
                          Pagination(
                            page: _page,
                            parPage: ContactsRepository.parPage,
                            total: liste.total,
                            onPage: (page) => setState(() => _page = page),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DialogueBloquer extends StatefulWidget {
  const _DialogueBloquer();

  @override
  State<_DialogueBloquer> createState() => _DialogueBloquerState();
}

class _DialogueBloquerState extends State<_DialogueBloquer> {
  final _cle = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _valider() {
    if (_cle.currentState!.validate()) {
      Navigator.of(context).pop(_email.text.trim().toLowerCase());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.bloquerAdresseTitre),
      content: Form(
        key: _cle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espace.m,
          children: [
            Text(l10n.bloquerAdresseMessage),
            TextFormField(
              controller: _email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              onFieldSubmitted: (_) => _valider(),
              validator: (v) =>
                  emailValide((v ?? '').trim()) ? null : l10n.emailInvalide,
              decoration: InputDecoration(labelText: l10n.email),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          style: BoutonStyles.danger,
          onPressed: _valider,
          child: Text(l10n.bloquer),
        ),
      ],
    );
  }
}
