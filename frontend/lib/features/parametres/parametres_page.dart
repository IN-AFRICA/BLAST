import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/session.dart';
import '../../core/routing/routes.dart';
import '../../core/settings/langue.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../administration/administration_libelles.dart';
import 'double_auth.dart';

/// Valeur de la liste pour « langue de l’appareil » (RadioGroup refuse null
/// comme choix distinct).
const _appareil = '';

class ParametresPage extends ConsumerWidget {
  const ParametresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final choisie = ref.watch(langueProvider);
    final session = ref.watch(sessionProvider);

    Future<void> deconnecter() async {
      final router = GoRouter.of(context);
      await ref.read(sessionProvider.notifier).deconnecter();
      // Sans adresse de retour : la personne suivante arrive sur l’accueil.
      router.go(Routes.connexion);
    }

    Future<void> choisir(String? code) async {
      final locale = code == null || code == _appareil ? null : Locale(code);
      await ref.read(langueProvider.notifier).choisir(locale);
      // Le message attend que l’écran soit passé à la nouvelle langue.
      await WidgetsBinding.instance.endOfFrame;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).langueEnregistree),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.parametres)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: ListView(
            padding: const EdgeInsets.all(Espace.l),
            children: [
              Text(l10n.langue, style: text.headlineSmall),
              const SizedBox(height: Espace.xxs),
              Text(l10n.langueDescription, style: text.bodySmall),
              const SizedBox(height: Espace.m),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Espace.xs),
                  child: RadioGroup<String>(
                    groupValue: choisie?.languageCode ?? _appareil,
                    onChanged: choisir,
                    child: Column(
                      children: [
                        RadioListTile<String>(
                          value: _appareil,
                          title: Text(l10n.langueAppareil),
                        ),
                        for (final langue in languesProposees)
                          RadioListTile<String>(
                            value: langue.locale.languageCode,
                            title: Text(
                              langue.nom,
                              // Chaque langue s’affiche dans sa propre langue.
                              locale: langue.locale,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (session != null) ...[
                const SizedBox(height: Espace.xl),
                Text(l10n.compte, style: text.headlineSmall),
                const SizedBox(height: Espace.xxs),
                Text(
                  l10n.compteConnecteRole(
                    session.email,
                    session.role.libelle(l10n),
                  ),
                  style: text.bodySmall,
                ),
                const SizedBox(height: Espace.m),
                const DoubleAuth(),
                const SizedBox(height: Espace.m),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: deconnecter,
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text(l10n.seDeconnecter),
                  ),
                ),
              ],
              if (kDebugMode) ...[
                const SizedBox(height: Espace.xl),
                Text(l10n.developpement, style: text.headlineSmall),
                const SizedBox(height: Espace.m),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Espace.l,
                      vertical: Espace.xs,
                    ),
                    title: Text(l10n.designSystem),
                    subtitle: Text(l10n.designSystemDescription),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(Routes.designSystem),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
