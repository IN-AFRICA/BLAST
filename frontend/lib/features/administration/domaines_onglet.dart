import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/texte.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import 'administration_page.dart';
import 'domaines.dart';

class DomainesOnglet extends ConsumerWidget {
  const DomainesOnglet({super.key});

  Future<void> _ajouter(BuildContext context, WidgetRef ref) async {
    final fait = await showDialog<bool>(
      context: context,
      builder: (_) => const _DialogueDomaine(),
    );
    if ((fait ?? false) && context.mounted) ref.invalidate(domainesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return CadreOnglet(
      aide: l10n.domainesAide,
      action: FilledButton(
        style: BoutonStyles.taille(TailleBouton.petit),
        onPressed: () => _ajouter(context, ref),
        child: Text(l10n.ajouter),
      ),
      contenu: [
        switch (ref.watch(domainesProvider)) {
          AsyncValue(value: []) => Text(l10n.aucunDomaine),
          AsyncValue(value: final domaines?) => Column(
            spacing: Espace.m,
            children: [for (final d in domaines) _Carte(d)],
          ),
          AsyncValue(isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          _ => EtatErreur(onReessayer: () => ref.invalidate(domainesProvider)),
        },
      ],
    );
  }
}

class _Carte extends ConsumerStatefulWidget {
  const _Carte(this.domaine);

  final Domaine domaine;

  @override
  ConsumerState<_Carte> createState() => _CarteState();
}

class _CarteState extends ConsumerState<_Carte> {
  bool _enCours = false;

  Future<void> _verifier() async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() => _enCours = true);
    try {
      await ref.read(domainesRepositoryProvider).verifier(widget.domaine.id);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    ref.invalidate(domainesProvider);
  }

  Future<void> _supprimer() => supprimerAvecAccord(
    context,
    titre: AppLocalizations.of(context).supprimerDomaineTitre,
    message: AppLocalizations.of(context).supprimerDomaineMessage,
    supprimer: () =>
        ref.read(domainesRepositoryProvider).supprimer(widget.domaine.id),
    succes: AppLocalizations.of(context).domaineSupprime,
    apres: () => ref.invalidate(domainesProvider),
  );

  Future<void> _copier(String texte) async {
    final messages = ScaffoldMessenger.of(context);
    final copie = AppLocalizations.of(context).copie;
    await Clipboard.setData(ClipboardData(text: texte));
    messages.showSnackBar(SnackBar(content: Text(copie)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final domaine = widget.domaine;

    Widget aCopier(String texte) => Row(
      children: [
        Expanded(
          child: SelectableText(
            texte,
            style: text.bodySmall!.copyWith(color: BrandColors.encre),
          ),
        ),
        IconButton(
          tooltip: l10n.copier,
          onPressed: () => _copier(texte),
          icon: const Icon(Icons.copy, size: 18),
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Espace.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: Espace.s,
              runSpacing: Espace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(domaine.nom, style: text.titleLarge),
                Etiquette(
                  domaine.verifie ? l10n.verifie : l10n.aConfigurer,
                  ton: domaine.verifie
                      ? TonEtiquette.succes
                      : TonEtiquette.alerte,
                ),
              ],
            ),
            if (!domaine.verifie) ...[
              const SizedBox(height: Espace.xs),
              Text(l10n.dnsAide, style: text.bodySmall),
            ],
            for (final dns in domaine.dns) ...[
              const Divider(height: Espace.l),
              Row(
                spacing: Espace.xs,
                children: [
                  Icon(
                    dns.verifie ? Icons.check_circle : Icons.schedule,
                    size: 20,
                    color: dns.verifie
                        ? BrandColors.succes
                        : BrandColors.cuivre,
                    semanticLabel: dns.verifie
                        ? l10n.verifie
                        : l10n.aConfigurer,
                  ),
                  Text('${dns.role}, TXT', style: text.titleSmall),
                ],
              ),
              aCopier(dns.nom),
              aCopier(dns.valeur),
            ],
            const SizedBox(height: Espace.s),
            Wrap(
              spacing: Espace.s,
              children: [
                FilledButton.tonal(
                  onPressed: _enCours ? null : _verifier,
                  child: Text(l10n.verifier),
                ),
                TextButton(
                  style: BoutonStyles.lienDanger,
                  onPressed: _enCours ? null : _supprimer,
                  child: Text(l10n.supprimer),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogueDomaine extends ConsumerStatefulWidget {
  const _DialogueDomaine();

  @override
  ConsumerState<_DialogueDomaine> createState() => _DialogueDomaineState();
}

class _DialogueDomaineState extends ConsumerState<_DialogueDomaine> {
  final _nom = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    if (_enCours) return;
    final l10n = AppLocalizations.of(context);
    final nom = _nom.text.trim().toLowerCase();
    if (!domaineValide(nom)) {
      setState(() => _erreur = l10n.domaineInvalide);
      return;
    }
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      await ref.read(domainesRepositoryProvider).ajouter(nom);
    } on DomaineExistant {
      erreur = l10n.domaineExistant;
    } on Exception {
      erreur = l10n.operationImpossible;
    }
    if (!mounted) return;
    if (erreur == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _enCours = false;
      _erreur = erreur;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.ajouterDomaine),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: TextField(
          controller: _nom,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.url,
          onSubmitted: (_) => _valider(),
          decoration: InputDecoration(
            labelText: l10n.domaine,
            helperText: l10n.domaineAide,
            helperMaxLines: 3,
            errorText: _erreur,
          ),
        ),
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          onPressed: _enCours ? null : _valider,
          child: Text(l10n.ajouter),
        ),
      ],
    );
  }
}
