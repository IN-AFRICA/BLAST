import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_service.dart';
import '../../core/auth/session.dart';
import '../../core/brand/ondes.dart';
import '../../core/navigation/menu_plus.dart';
import '../../core/routing/routes.dart';
import '../../core/settings/langue.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bouton_attente.dart';
import '../../l10n/app_localizations.dart';
import '../administration/administration_libelles.dart';
import '../contacts/contact_libelles.dart';
import 'double_auth.dart';

/// Valeur de la liste pour « langue de l’appareil » (RadioGroup refuse null
/// comme choix distinct).
const _appareil = '';

class ParametresPage extends ConsumerWidget {
  const ParametresPage({super.key});

  Future<void> _choisirLangue(BuildContext context, WidgetRef ref) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) =>
          _DialogueLangue(ref.read(langueProvider)?.languageCode ?? _appareil),
    );
    if (code == null || !context.mounted) return;
    await ref
        .read(langueProvider.notifier)
        .choisir(code == _appareil ? null : Locale(code));
    // Le message attend que l’écran soit passé à la nouvelle langue.
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).langueEnregistree)),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionAfficheeProvider);
    final langue = ref.watch(langueProvider);
    final nomLangue = languesProposees
        .where((l) => l.locale == langue)
        .map((l) => l.nom)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.parametres), actions: const [MenuPlus()]),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: ListView(
            padding: const EdgeInsets.all(Espace.m),
            children: [
              if (session != null) _Profil(session),
              _Groupe([
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.langue),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Espace.xxs,
                    children: [
                      Text(
                        nomLangue ?? l10n.langueAppareil,
                        style: text.bodySmall,
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => _choisirLangue(context, ref),
                ),
                if (session != null) const DoubleAuth(),
              ]),
              if (kDebugMode)
                _Groupe([
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(l10n.designSystem),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(Routes.designSystem),
                  ),
                ]),
              if (session != null)
                _Groupe([
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: Text(l10n.seDeconnecter),
                    iconColor: BrandColors.cuivre,
                    textColor: BrandColors.cuivre,
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) => const _DialogueDeconnexion(),
                    ),
                  ),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le compte connecté, sur fond encre avec les ondes du logo.
class _Profil extends StatelessWidget {
  const _Profil(this.session);

  final Session session;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: BrandColors.encre,
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const Ondes(rayons: [44, 78, 112], trait: 14),
        child: Padding(
          padding: const EdgeInsets.all(Espace.l),
          child: Row(
            spacing: Espace.m,
            children: [
              Initiales(session.email, rayon: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espace.xxs,
                  children: [
                    Text(
                      session.email,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium!.copyWith(
                        color: BrandColors.blanc,
                      ),
                    ),
                    Text(
                      session.role.libelle(AppLocalizations.of(context)),
                      style: text.bodySmall!.copyWith(color: BrandColors.ciel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lignes d’une même carte, séparées par un trait.
class _Groupe extends StatelessWidget {
  const _Groupe(this.lignes);

  final List<Widget> lignes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Espace.m),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ListTileTheme.merge(
        minTileHeight: 60,
        horizontalTitleGap: Espace.s,
        shape: const RoundedRectangleBorder(),
        child: Column(
          children: [
            for (final (i, ligne) in lignes.indexed) ...[
              if (i > 0) const Divider(indent: Espace.m, endIndent: Espace.m),
              ligne,
            ],
          ],
        ),
      ),
    ),
  );
}

class _DialogueLangue extends StatelessWidget {
  const _DialogueLangue(this.choisie);

  final String choisie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(l10n.langue),
      children: [
        RadioGroup<String>(
          groupValue: choisie,
          onChanged: (code) => Navigator.of(context).pop(code),
          child: Column(
            children: [
              RadioListTile<String>(
                value: _appareil,
                title: Text(l10n.langueAppareil),
              ),
              for (final langue in languesProposees)
                RadioListTile<String>(
                  value: langue.locale.languageCode,
                  // Chaque langue s’affiche dans sa propre langue.
                  title: Text(langue.nom, locale: langue.locale),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reste ouvert le temps de fermer la session, puis tout l’écran passe en fondu
/// à la connexion.
class _DialogueDeconnexion extends ConsumerStatefulWidget {
  const _DialogueDeconnexion();

  @override
  ConsumerState<_DialogueDeconnexion> createState() =>
      _DialogueDeconnexionState();
}

class _DialogueDeconnexionState extends ConsumerState<_DialogueDeconnexion> {
  bool _enCours = false;

  Future<void> _sortir() async {
    setState(() => _enCours = true);
    final router = GoRouter.of(context);
    await ref.read(sessionProvider.notifier).deconnecter();
    // Sans adresse de retour : la personne suivante arrive sur l’accueil.
    router.go(Routes.connexion);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_enCours,
      child: AlertDialog(
        title: Text(l10n.deconnexionTitre),
        actionsOverflowButtonSpacing: Espace.xs,
        actions: [
          FilledButton.tonal(
            onPressed: _enCours ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.annuler),
          ),
          BoutonAttente(
            style: BoutonStyles.danger,
            enCours: _enCours,
            onPressed: _sortir,
            libelle: l10n.seDeconnecter,
            libelleAttente: l10n.deconnexionEnCours,
          ),
        ],
      ),
    );
  }
}
