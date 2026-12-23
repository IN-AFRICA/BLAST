import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/role.dart';
import '../../core/auth/session.dart';
import '../../core/texte.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import 'administration_libelles.dart';
import 'administration_page.dart';
import 'utilisateurs.dart';

class UtilisateursOnglet extends ConsumerWidget {
  const UtilisateursOnglet({super.key});

  Future<void> _ouvrir(
    BuildContext context,
    WidgetRef ref, [
    Utilisateur? utilisateur,
  ]) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    final fait = await showDialog<bool>(
      context: context,
      builder: (_) => _DialogueUtilisateur(utilisateur),
    );
    if (!(fait ?? false) || !context.mounted) return;
    ref.invalidate(utilisateursProvider);
    messages.showSnackBar(
      SnackBar(
        content: Text(
          utilisateur == null ? l10n.invitationEnvoyee : l10n.compteModifie,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final moi = ref.watch(sessionProvider)?.email;
    return CadreOnglet(
      aide: l10n.utilisateursAide,
      action: FilledButton(
        style: BoutonStyles.taille(TailleBouton.petit),
        onPressed: () => _ouvrir(context, ref),
        child: Text(l10n.inviter),
      ),
      contenu: [
        switch (ref.watch(utilisateursProvider)) {
          AsyncValue(value: final utilisateurs?) => Column(
            spacing: Espace.s,
            children: [
              for (final u in utilisateurs)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Espace.l,
                      vertical: Espace.xs,
                    ),
                    title: Text(u.nom),
                    subtitle: Text(
                      [
                        u.email,
                        if (u.doubleAuth) l10n.doubleAuth,
                        if (u.email == moi) l10n.votreCompte,
                      ].join('\n'),
                    ),
                    trailing: Etiquette(
                      u.actif ? u.role.libelle(l10n) : l10n.compteDesactive,
                      ton: u.actif ? TonEtiquette.actif : TonEtiquette.discret,
                    ),
                    // On ne se retire pas ses propres droits.
                    onTap: u.email == moi
                        ? null
                        : () => _ouvrir(context, ref, u),
                  ),
                ),
            ],
          ),
          AsyncValue(isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          _ => EtatErreur(
            onReessayer: () => ref.invalidate(utilisateursProvider),
          ),
        },
      ],
    );
  }
}

/// Invitation, ou modification du compte donné. Se ferme sur `true` une fois
/// enregistré.
class _DialogueUtilisateur extends ConsumerStatefulWidget {
  const _DialogueUtilisateur(this.utilisateur);

  final Utilisateur? utilisateur;

  @override
  ConsumerState<_DialogueUtilisateur> createState() =>
      _DialogueUtilisateurState();
}

class _DialogueUtilisateurState extends ConsumerState<_DialogueUtilisateur> {
  final _cle = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _email = TextEditingController();

  // Le rôle le moins puissant par défaut.
  late Role _role = widget.utilisateur?.role ?? Role.analyste;
  late bool _actif = widget.utilisateur?.actif ?? true;
  bool _enCours = false;
  bool _lienEnvoye = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _envoyerLien(Utilisateur utilisateur) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      await ref
          .read(utilisateursRepositoryProvider)
          .envoyerLien(utilisateur.id);
    } on Exception {
      erreur = l10n.operationImpossible;
    }
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
      _lienEnvoye = erreur == null;
    });
  }

  Future<void> _valider() async {
    if (_enCours || !_cle.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final depot = ref.read(utilisateursRepositoryProvider);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      switch (widget.utilisateur) {
        case null:
          await depot.inviter(
            email: _email.text.trim().toLowerCase(),
            nom: _nom.text.trim(),
            role: _role,
          );
        case final u:
          await depot.modifier(u.id, role: _role, actif: _actif);
      }
    } on CompteExistant {
      erreur = l10n.compteExistant;
    } on DernierAdministrateur {
      erreur = l10n.dernierAdministrateur;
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
    final text = Theme.of(context).textTheme;
    final utilisateur = widget.utilisateur;
    return AlertDialog(
      scrollable: true,
      title: Text(utilisateur?.nom ?? l10n.inviterTitre),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _cle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (utilisateur == null) ...[
                Text(l10n.inviterAide),
                const SizedBox(height: Espace.m),
                TextFormField(
                  controller: _nom,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l10n.champObligatoire : null,
                  decoration: InputDecoration(labelText: l10n.nomComplet),
                ),
                const SizedBox(height: Espace.m),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  validator: (v) =>
                      emailValide((v ?? '').trim()) ? null : l10n.emailInvalide,
                  decoration: InputDecoration(labelText: l10n.email),
                ),
                const SizedBox(height: Espace.s),
              ],
              RadioGroup<Role>(
                groupValue: _role,
                onChanged: (role) => setState(() => _role = role!),
                child: Column(
                  children: [
                    for (final role in Role.values)
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: role,
                        title: Text(role.libelle(l10n)),
                        subtitle: Text(role.detail(l10n)),
                      ),
                  ],
                ),
              ),
              if (utilisateur != null) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _actif,
                  onChanged: (oui) => setState(() => _actif = oui),
                  title: Text(l10n.compteActif),
                  subtitle: Text(l10n.compteActifAide),
                ),
                if (utilisateur.actif)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _enCours || _lienEnvoye
                          ? null
                          : () => _envoyerLien(utilisateur),
                      icon: Icon(
                        _lienEnvoye ? Icons.check : Icons.key_outlined,
                      ),
                      label: Text(
                        _lienEnvoye ? l10n.lienEnvoye : l10n.envoyerLien,
                      ),
                    ),
                  ),
              ],
              if (_erreur case final erreur?) ...[
                const SizedBox(height: Espace.s),
                Text(
                  erreur,
                  style: text.bodyMedium!.copyWith(color: BrandColors.cuivre),
                ),
              ],
            ],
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
          child: Text(
            utilisateur == null ? l10n.envoyerInvitation : l10n.enregistrer,
          ),
        ),
      ],
    );
  }
}
