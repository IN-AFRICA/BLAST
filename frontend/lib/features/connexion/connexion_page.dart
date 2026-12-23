import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_service.dart';
import '../../core/auth/session.dart';
import '../../core/brand/blast_logo.dart';
import '../../core/brand/brand_mark.dart';
import '../../core/brand/ondes.dart';
import '../../core/texte.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/bouton_attente.dart';
import '../../l10n/app_localizations.dart';

/// Connexion. Une fois la session ouverte, le routeur quitte cet écran seul.
class ConnexionPage extends StatelessWidget {
  const ConnexionPage({super.key});

  @override
  Widget build(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= Largeur.bureau
      ? const Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Panneau()),
              Expanded(child: _Bureau()),
            ],
          ),
        )
      : const _Telephone();
}

/// L’identité en haut, sur fond encre, et le formulaire dans une feuille
/// blanche. Rien n’est centré en hauteur : un message d’erreur ou le clavier ne
/// déplacent pas les champs.
class _Telephone extends StatelessWidget {
  const _Telephone();

  @override
  Widget build(BuildContext context) {
    final ecran = MediaQuery.sizeOf(context).height;
    final haut = (ecran * 0.32).clamp(168.0, 320.0);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandColors.blanc,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BrandColors.encre,
        body: LayoutBuilder(
          builder: (context, contraintes) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: haut, child: const _Identite()),
                _Feuille(hauteurMin: max(0, contraintes.maxHeight - haut)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Identite extends StatelessWidget {
  const _Identite();

  @override
  Widget build(BuildContext context) => const _OndesQuiArrivent(
    coin: Alignment.topRight,
    rayons: [90, 160, 230],
    trait: 28,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Espace.l),
        child: Align(
          alignment: Alignment.centerLeft,
          child: BlastLogo(hauteur: 60, surSombre: true),
        ),
      ),
    ),
  );
}

class _Feuille extends StatelessWidget {
  const _Feuille({required this.hauteurMin});

  final double hauteurMin;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: BoxConstraints(minHeight: hauteurMin),
    padding:
        const EdgeInsets.fromLTRB(Espace.l, Espace.xl, Espace.l, Espace.l) +
        EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
    decoration: const BoxDecoration(
      color: BrandColors.blanc,
      borderRadius: BorderRadius.vertical(top: Radius.circular(Rayon.fenetre)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: Espace.l,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const _Formulaire(),
        ),
        const BrandMark(size: 28, semanticLabel: 'IN AFRICA'),
      ],
    ),
  );
}

class _Bureau extends StatelessWidget {
  const _Bureau();

  /// Hauteur du formulaire sans message : la place est fixée d’avance, il ne
  /// remonte pas quand un message s’ajoute.
  static const _hauteur = 400.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Espace.l,
        max(Espace.l, (contraintes.maxHeight - _hauteur) / 2),
        Espace.l,
        Espace.l,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const _Formulaire(),
        ),
      ),
    ),
  );
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire();

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();

  /// Le bouton reste visible au-dessus du clavier.
  static const _sousLeChamp = EdgeInsets.only(bottom: 120);

  bool _visible = false;
  bool _enCours = false;
  String? _erreur;

  /// Présente quand il faut encore le code de double authentification.
  CodeDemande? _demande;
  final _code = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (_enCours || !_cle.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _enCours = true);
    String? erreur;
    final controller = ref.read(sessionProvider.notifier);
    final demande = _demande;
    CodeDemande? suite = demande;
    try {
      if (demande == null) {
        suite = await controller.connecter(
          email: _email.text.trim(),
          motDePasse: _motDePasse.text,
        );
      } else {
        await controller.verifierCode(demande, _code.text.trim());
      }
    } on IdentifiantsInvalides {
      erreur = l10n.connexionRefusee;
    } on CodeInvalide {
      erreur = l10n.codeRefuse;
    } on DemandeExpiree {
      erreur = l10n.demandeExpiree;
      suite = null;
      _code.clear();
    } on TropDEssais {
      erreur = l10n.tropDEssais;
    } on Exception {
      erreur = l10n.connexionImpossible;
    }
    // Une fois la session ouverte, l’attente dure jusqu’au changement d’écran.
    if (!mounted || ref.read(sessionProvider) != null) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
      _demande = suite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Form(
      key: _cle,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _demande == null ? l10n.connexionTitre : l10n.codeTitre,
              style: text.headlineMedium,
            ),
            const SizedBox(height: Espace.xl),
            if (_demande == null) ...[
              TextFormField(
                controller: _email,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                validator: (valeur) => emailValide((valeur ?? '').trim())
                    ? null
                    : l10n.emailInvalide,
              ),
              const SizedBox(height: Espace.m),
              TextFormField(
                controller: _motDePasse,
                decoration: InputDecoration(
                  labelText: l10n.motDePasse,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: Espace.xxs),
                    child: IconButton(
                      tooltip: _visible
                          ? l10n.masquerMotDePasse
                          : l10n.afficherMotDePasse,
                      icon: Icon(
                        _visible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _visible = !_visible),
                    ),
                  ),
                ),
                obscureText: !_visible,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                scrollPadding: _sousLeChamp,
                // Le clavier reste ouvert : on corrige sans tout refaire.
                onEditingComplete: _connecter,
                validator: (valeur) =>
                    (valeur ?? '').isEmpty ? l10n.motDePasseObligatoire : null,
              ),
            ] else ...[
              Text(l10n.codeAide, style: text.bodyMedium),
              const SizedBox(height: Espace.m),
              TextFormField(
                controller: _code,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 6,
                scrollPadding: _sousLeChamp,
                onEditingComplete: _connecter,
                validator: (v) =>
                    (v ?? '').length == 6 ? null : l10n.codeSixChiffres,
                decoration: InputDecoration(labelText: l10n.code),
              ),
            ],
            _Erreur(_erreur, attenuee: _enCours),
            const SizedBox(height: Espace.l),
            BoutonAttente(
              enCours: _enCours,
              onPressed: _connecter,
              libelle: l10n.seConnecter,
              libelleAttente: l10n.connexionEnCours,
            ),
            const SizedBox(height: Espace.l),
            if (_demande == null)
              Text(
                l10n.motDePasseOublie,
                textAlign: TextAlign.center,
                style: text.bodySmall,
              )
            else
              Center(
                child: TextButton(
                  onPressed: _enCours
                      ? null
                      : () => setState(() {
                          _demande = null;
                          _erreur = null;
                          _code.clear();
                        }),
                  child: Text(l10n.retour),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Message sous les champs. Il se déplie en douceur, et le précédent reste
/// lisible pendant un nouvel essai.
class _Erreur extends StatelessWidget {
  const _Erreur(this.message, {required this.attenuee});

  final String? message;
  final bool attenuee;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return AnimatedSize(
      duration: Mouvement.normal,
      curve: Mouvement.courbe,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : AnimatedOpacity(
              opacity: attenuee ? 0.4 : 1,
              duration: Mouvement.rapide,
              child: Container(
                margin: const EdgeInsets.only(top: Espace.m),
                padding: const EdgeInsets.all(Espace.s),
                decoration: BoxDecoration(
                  color: BrandColors.cuivre.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(Rayon.champ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espace.xs,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 20,
                      color: BrandColors.cuivre,
                    ),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          message,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(color: BrandColors.cuivre),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Moitié gauche sur grand écran : l’identité, sur fond encre.
class _Panneau extends StatelessWidget {
  const _Panneau();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: BrandColors.encre,
    child: _OndesQuiArrivent(
      coin: Alignment.bottomRight,
      rayons: [120, 210, 300],
      trait: 36,
      child: Padding(
        padding: EdgeInsets.all(Espace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Spacer(),
            BlastLogo(hauteur: 88, surSombre: true),
            Spacer(),
            BrandMark(
              size: 40,
              color: BrandColors.blanc,
              semanticLabel: 'IN AFRICA',
            ),
          ],
        ),
      ),
    ),
  );
}

/// Fond d’ondes qui s’élargissent depuis leur coin à l’arrivée sur l’écran.
class _OndesQuiArrivent extends StatefulWidget {
  const _OndesQuiArrivent({
    required this.coin,
    required this.rayons,
    required this.trait,
    required this.child,
  });

  final Alignment coin;
  final List<double> rayons;
  final double trait;
  final Widget child;

  @override
  State<_OndesQuiArrivent> createState() => _OndesQuiArriventState();
}

class _OndesQuiArriventState extends State<_OndesQuiArrivent>
    with SingleTickerProviderStateMixin {
  late final _arrivee = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  late final _avance = CurvedAnimation(
    parent: _arrivee,
    curve: Mouvement.courbe,
  );

  @override
  void dispose() {
    _avance.dispose();
    _arrivee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: Ondes(
        coin: widget.coin,
        rayons: widget.rayons,
        trait: widget.trait,
        avance: _avance,
      ),
      child: widget.child,
    ),
  );
}
