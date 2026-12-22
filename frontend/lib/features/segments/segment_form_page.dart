import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/garde_modifications.dart';
import '../../l10n/app_localizations.dart';
import 'editeur_regles.dart';
import 'segment.dart';
import 'segments_repository.dart';

/// Création d’un segment, ou modification quand [id] est donné.
class SegmentFormPage extends ConsumerWidget {
  const SegmentFormPage({super.key, this.id});

  final String? id;

  Future<void> _supprimer(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.supprimerSegmentTitre,
      message: l10n.supprimerSegmentMessage,
      action: l10n.supprimer,
      danger: true,
    );
    if (!oui || !context.mounted) return;
    try {
      await ref.read(segmentsRepositoryProvider).supprimer(id!);
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
      return;
    }
    if (!context.mounted) return;
    ref.invalidate(segmentsProvider);
    router.go(Routes.segments);
    messages.showSnackBar(SnackBar(content: Text(l10n.segmentSupprime)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    final charge = id == null ? null : ref.watch(segmentProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? l10n.nouveauSegment : l10n.modifierSegment),
        actions: [
          if (charge?.value != null) ...[
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => _supprimer(context, ref),
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: Espace.xs),
          ],
        ],
      ),
      body: switch (charge) {
        null => const _Formulaire(null),
        AsyncValue(value: final segment?) => _Formulaire(segment),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncValue(hasError: true) => EtatErreur(
          onReessayer: () => ref.invalidate(segmentProvider(id!)),
        ),
        _ => EtatVide(
          icone: Icons.filter_alt_off_outlined,
          titre: l10n.segmentIntrouvable,
          message: l10n.segmentIntrouvableMessage,
        ),
      },
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire(this.segment);

  /// Null pour une création.
  final Segment? segment;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  final _defilement = ScrollController();
  late final _nom = TextEditingController(text: widget.segment?.nom);
  late Groupe _regles = widget.segment?.regles ?? Groupe(regles: [Condition()]);

  bool _modifie = false;
  bool _enCours = false;
  bool _montrerErreurs = false;

  Audience? _audience;
  bool _compte = false;
  bool _compteEchoue = false;
  Timer? _attente;

  /// Numéro du dernier calcul demandé : une réponse en retard est ignorée.
  int _demande = 0;

  @override
  void initState() {
    super.initState();
    _audience = widget.segment?.audience;
  }

  @override
  void dispose() {
    _attente?.cancel();
    _defilement.dispose();
    _nom.dispose();
    super.dispose();
  }

  void _changer(Groupe regles) {
    setState(() {
      _regles = regles;
      _modifie = true;
      _compte = regles.complete;
      _compteEchoue = false;
    });
    _attente?.cancel();
    final demande = ++_demande;
    if (!regles.complete) return;
    _attente = Timer(
      const Duration(milliseconds: 400),
      () => _compter(demande),
    );
  }

  Future<void> _compter(int demande) async {
    Audience? audience;
    try {
      audience = await ref.read(segmentsRepositoryProvider).compter(_regles);
    } on Exception {
      // Affiché dans la barre du bas.
    }
    if (!mounted || demande != _demande) return;
    setState(() {
      _audience = audience;
      _compte = false;
      _compteEchoue = audience == null;
    });
  }

  Future<void> _enregistrer() async {
    if (_enCours) return;
    final nomValide = _cle.currentState!.validate();
    if (!nomValide || !_regles.complete) {
      setState(() => _montrerErreurs = true);
      if (!nomValide) _defilement.jumpTo(0);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() => _enCours = true);
    try {
      final enregistre = await ref
          .read(segmentsRepositoryProvider)
          .enregistrer(
            Segment(
              id: widget.segment?.id ?? '',
              nom: _nom.text.trim(),
              regles: _regles,
            ),
          );
      if (!mounted) return;
      ref.invalidate(segmentsProvider);
      ref.invalidate(segmentProvider(enregistre.id));
      router.go(Routes.segments);
      messages.showSnackBar(SnackBar(content: Text(l10n.segmentEnregistre)));
    } on Exception {
      if (!mounted) return;
      setState(() => _enCours = false);
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final audience = _audience;
    final (resultat, alerte) = switch (_regles.complete) {
      false => (l10n.audienceIncomplete, _montrerErreurs),
      _ when _compteEchoue => (l10n.audienceImpossible, true),
      _ when _compte || audience == null => (l10n.audienceEnCalcul, false),
      _ => (l10n.audience(audience.joignables, audience.total), false),
    };

    return GardeModifications(
      modifie: _modifie,
      enCours: _enCours,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _defilement,
              padding: const EdgeInsets.all(Espace.m),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: Espace.xs),
                      Form(
                        key: _cle,
                        child: TextFormField(
                          controller: _nom,
                          onChanged: (_) => setState(() => _modifie = true),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? l10n.nomSegmentObligatoire
                              : null,
                          decoration: InputDecoration(
                            labelText: l10n.nomSegment,
                          ),
                        ),
                      ),
                      const SizedBox(height: Espace.l),
                      Text(l10n.segmentContactsQui, style: text.titleLarge),
                      const SizedBox(height: Espace.m),
                      EditeurRegles(
                        regles: _regles,
                        montrerErreurs: _montrerErreurs,
                        onChanger: _changer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Toujours visible : l’audience suit chaque changement.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: BrandColors.encreTrait)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Espace.m,
                vertical: Espace.s,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Row(
                    spacing: Espace.m,
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            resultat,
                            style: text.titleSmall!.copyWith(
                              color: alerte ? BrandColors.cuivre : null,
                            ),
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: _enCours ? null : _enregistrer,
                        child: Text(l10n.enregistrer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
