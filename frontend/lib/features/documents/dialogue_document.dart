import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fichiers.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bouton_attente.dart';
import '../../l10n/app_localizations.dart';
import 'document.dart';
import 'documents_repository.dart';

/// Ajoute un document, ou modifie celui qui est donné. Null si la personne
/// annule.
Future<Document?> editerDocument(BuildContext context, [Document? document]) =>
    showDialog<Document>(
      context: context,
      builder: (_) => _DialogueDocument(document),
    );

class _DialogueDocument extends ConsumerStatefulWidget {
  const _DialogueDocument(this.document);

  final Document? document;

  @override
  ConsumerState<_DialogueDocument> createState() => _DialogueDocumentState();
}

class _DialogueDocumentState extends ConsumerState<_DialogueDocument> {
  final _cle = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.document?.nom);
  late DateTime? _expireLe = widget.document?.expireLe;
  FichierChoisi? _fichier;
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _choisirFichier() async {
    final l10n = AppLocalizations.of(context);
    try {
      final fichier = await ref.read(selecteurFichierProvider)(
        GenreFichier.document,
      );
      if (fichier == null || !mounted) return;
      setState(() {
        _fichier = fichier;
        _erreur = null;
        if (_nom.text.trim().isEmpty) {
          _nom.text = fichier.nom.replaceFirst(RegExp(r'\.[^.]+$'), '');
        }
      });
    } on FichierTropGros {
      if (mounted) setState(() => _erreur = l10n.fichierTropLourd);
    }
  }

  Future<void> _choisirDate() async {
    final demain = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    final actuelle = _expireLe;
    final date = await showDatePicker(
      context: context,
      firstDate: demain,
      lastDate: DateTime(demain.year + 5),
      initialDate: actuelle != null && actuelle.isAfter(demain)
          ? actuelle
          : demain,
    );
    if (date == null || !mounted) return;
    // Disponible toute la dernière journée.
    setState(
      () => _expireLe = DateTime(date.year, date.month, date.day, 23, 59),
    );
  }

  Future<void> _valider() async {
    if (_enCours) return;
    final l10n = AppLocalizations.of(context);
    final document = widget.document;
    final fichier = _fichier;
    if (!_cle.currentState!.validate()) return;
    if (document == null && fichier == null) {
      setState(() => _erreur = l10n.fichierAChoisir);
      return;
    }
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final depot = ref.read(documentsRepositoryProvider);
    final nom = _nom.text.trim();
    try {
      final enregistre = document == null
          ? await depot.ajouter(fichier!, nom: nom, expireLe: _expireLe)
          : await depot.modifier(document.id, nom: nom, expireLe: _expireLe);
      if (mounted) Navigator.of(context).pop(enregistre);
      return;
    } on FichierNonAccepte {
      _erreur = l10n.documentRefuse;
    } on FichierTropGros {
      _erreur = l10n.fichierTropLourd;
    } on Exception {
      _erreur = l10n.operationImpossible;
    }
    if (mounted) setState(() => _enCours = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ajout = widget.document == null;
    final expireLe = _expireLe;
    return AlertDialog(
      scrollable: true,
      title: Text(ajout ? l10n.ajouterDocument : l10n.modifierDocument),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _cle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espace.m,
            children: [
              if (ajout)
                OutlinedButton.icon(
                  onPressed: _enCours ? null : _choisirFichier,
                  icon: const Icon(Icons.upload_file, size: 20),
                  label: Text(
                    _fichier?.nom ?? l10n.choisirFichier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              TextFormField(
                controller: _nom,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.champObligatoire : null,
                decoration: InputDecoration(labelText: l10n.nomDocument),
              ),
              InkWell(
                onTap: _choisirDate,
                borderRadius: BorderRadius.circular(Rayon.champ),
                child: InputDecorator(
                  isEmpty: expireLe == null,
                  decoration: InputDecoration(
                    labelText: l10n.disponibleJusquau,
                    suffixIcon: expireLe == null
                        ? const Icon(Icons.calendar_today_outlined, size: 20)
                        : IconButton(
                            tooltip: l10n.retirerDate,
                            onPressed: () => setState(() => _expireLe = null),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  child: expireLe == null
                      ? null
                      : Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(expireLe),
                          style: text.bodyLarge,
                        ),
                ),
              ),
              if (_erreur case final erreur?)
                Text(
                  erreur,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton.tonal(
          onPressed: _enCours ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        BoutonAttente(
          enCours: _enCours,
          onPressed: _valider,
          libelle: ajout ? l10n.ajouter : l10n.enregistrer,
          libelleAttente: l10n.envoiFichier,
        ),
      ],
    );
  }
}
