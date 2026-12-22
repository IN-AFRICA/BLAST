import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/barre_enregistrer.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/garde_modifications.dart';
import '../../l10n/app_localizations.dart';
import '../modeles/modele.dart';
import '../modeles/modeles_repository.dart';
import '../segments/segment.dart';
import '../segments/segments_repository.dart';
import 'campagne.dart';
import 'campagnes_repository.dart';

/// Création d’une campagne, ou modification d’un brouillon.
class CampagneFormPage extends ConsumerWidget {
  const CampagneFormPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    final campagne = id == null
        ? const AsyncData<Campagne?>(null)
        : ref.watch(campagneProvider(id));
    final modeles = ref.watch(modelesProvider);
    final segments = ref.watch(segmentsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? l10n.nouvelleCampagne : l10n.modifierCampagne),
      ),
      body: switch ((campagne, modeles, segments)) {
        (_, AsyncValue(value: []), _) => EtatVide(
          icone: Icons.article_outlined,
          titre: l10n.modelesVideTitre,
          message: l10n.campagneSansModele,
          action: FilledButton(
            onPressed: () => context.go(Routes.nouveauModele),
            child: Text(l10n.creerModele),
          ),
        ),
        (
          AsyncValue(hasValue: true, value: final campagne),
          AsyncValue(value: final modeles?),
          AsyncValue(value: final segments?),
        ) =>
          id != null && campagne?.etat != EtatCampagne.brouillon
              ? EtatVide(
                  icone: Icons.lock_outline,
                  titre: l10n.campagneNonModifiable,
                  message: l10n.campagneNonModifiableMessage,
                )
              : _Formulaire(campagne, modeles, segments),
        (AsyncValue(hasError: true), _, _) ||
        (_, AsyncValue(hasError: true), _) ||
        (_, _, AsyncValue(hasError: true)) => EtatErreur(
          onReessayer: () {
            if (id != null) ref.invalidate(campagneProvider(id));
            ref.invalidate(modelesProvider);
            ref.invalidate(segmentsProvider);
          },
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire(this.campagne, this.modeles, this.segments);

  /// Null pour une création.
  final Campagne? campagne;
  final List<Modele> modeles;
  final List<Segment> segments;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  /// Le menu ne sait pas distinguer « rien » de « tous les contacts ».
  static const _tous = '';

  final _cle = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.campagne?.nom);
  late final _parLot = TextEditingController(
    text: '${widget.campagne?.parLot ?? 500}',
  );
  late final _pause = TextEditingController(
    text: '${widget.campagne?.pauseMinutes ?? 10}',
  );

  // Un modèle ou un segment supprimé est à choisir de nouveau.
  late String? _modele = widget.modeles
      .where((m) => m.id == widget.campagne?.modeleId)
      .firstOrNull
      ?.id;
  late String? _segment = switch (widget.campagne) {
    null => null,
    Campagne(segmentId: null) => _tous,
    Campagne(:final segmentId) =>
      widget.segments.where((s) => s.id == segmentId).firstOrNull?.id,
  };

  bool _modifie = false;
  bool _enCours = false;
  bool _invalide = false;

  @override
  void dispose() {
    _nom.dispose();
    _parLot.dispose();
    _pause.dispose();
    super.dispose();
  }

  void _noter() => setState(() => _modifie = true);

  String? Function(String?) _entre(int min, int max) => (valeur) {
    final nombre = int.tryParse(valeur ?? '');
    return nombre == null || nombre < min || nombre > max
        ? AppLocalizations.of(context).nombreEntre('$min', '$max')
        : null;
  };

  Future<void> _enregistrer() async {
    if (_enCours) return;
    final erreurs = _cle.currentState!.validateGranularly();
    setState(() => _invalide = erreurs.isNotEmpty);
    if (erreurs.isNotEmpty) {
      await Scrollable.ensureVisible(erreurs.first.context, alignment: 0.2);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() => _enCours = true);
    try {
      final enregistree = await ref
          .read(campagnesRepositoryProvider)
          .enregistrer(
            Campagne(
              id: widget.campagne?.id ?? '',
              nom: _nom.text.trim(),
              modeleId: _modele!,
              segmentId: _segment == _tous ? null : _segment,
              parLot: int.parse(_parLot.text),
              pauseMinutes: int.parse(_pause.text),
            ),
          );
      if (!mounted) return;
      ref.invalidate(campagnesProvider);
      ref.invalidate(campagneProvider(enregistree.id));
      router.go(Routes.campagne(enregistree.id));
      messages.showSnackBar(SnackBar(content: Text(l10n.campagneEnregistree)));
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
    final segment = widget.segments.where((s) => s.id == _segment).firstOrNull;
    final audience = segment?.audience;

    Widget nombre(
      TextEditingController controleur,
      String libelle,
      int min,
      int max,
    ) => TextFormField(
      controller: controleur,
      onChanged: (_) => _noter(),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: _entre(min, max),
      decoration: InputDecoration(labelText: libelle, errorMaxLines: 2),
    );

    return GardeModifications(
      modifie: _modifie,
      enCours: _enCours,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Espace.m),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Largeur.texte),
                  child: Form(
                    key: _cle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: Espace.xs),
                        TextFormField(
                          controller: _nom,
                          onChanged: (_) => _noter(),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? l10n.champObligatoire
                              : null,
                          decoration: InputDecoration(
                            labelText: l10n.nomCampagne,
                            helperText: l10n.nomCampagneAide,
                            helperMaxLines: 2,
                          ),
                        ),
                        const SizedBox(height: Espace.l),
                        DropdownButtonFormField<String>(
                          initialValue: _modele,
                          isExpanded: true,
                          style: text.bodyLarge,
                          validator: (v) =>
                              v == null ? l10n.champObligatoire : null,
                          decoration: InputDecoration(labelText: l10n.modele),
                          items: [
                            for (final m in widget.modeles)
                              DropdownMenuItem(
                                value: m.id,
                                child: Text(
                                  m.nom,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (id) {
                            _modele = id;
                            _noter();
                          },
                        ),
                        const SizedBox(height: Espace.l),
                        DropdownButtonFormField<String>(
                          initialValue: _segment,
                          isExpanded: true,
                          style: text.bodyLarge,
                          validator: (v) =>
                              v == null ? l10n.champObligatoire : null,
                          decoration: InputDecoration(
                            labelText: l10n.destinataires,
                            helperText: audience == null
                                ? l10n.destinatairesAide
                                : l10n.audience(
                                    audience.joignables,
                                    audience.total,
                                  ),
                            helperMaxLines: 2,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: _tous,
                              child: Text(l10n.tousLesContacts),
                            ),
                            for (final s in widget.segments)
                              DropdownMenuItem(
                                value: s.id,
                                child: Text(
                                  s.nom,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (id) {
                            _segment = id;
                            _noter();
                          },
                        ),
                        const SizedBox(height: Espace.xl),
                        Text(l10n.rythmeEnvoi, style: text.titleLarge),
                        const SizedBox(height: Espace.xs),
                        Text(l10n.rythmeEnvoiAide, style: text.bodySmall),
                        const SizedBox(height: Espace.m),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Espace.m,
                          children: [
                            Expanded(
                              child: nombre(_parLot, l10n.parLot, 1, 5000),
                            ),
                            Expanded(
                              child: nombre(_pause, l10n.pauseMinutes, 1, 1440),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          BarreEnregistrer(
            message: _invalide
                ? l10n.champsACorriger
                : l10n.campagneEnregistrerAide,
            alerte: _invalide,
            onEnregistrer: _enCours ? null : _enregistrer,
          ),
        ],
      ),
    );
  }
}
