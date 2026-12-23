import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_service.dart';
import '../../core/auth/session.dart';
import '../../core/brand/blast_logo.dart';
import '../../core/brand/brand_mark.dart';
import '../../core/texte.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Connexion. Une fois la session ouverte, le routeur quitte cet écran seul.
class ConnexionPage extends StatelessWidget {
  const ConnexionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bureau = MediaQuery.sizeOf(context).width >= Largeur.bureau;
    final formulaire = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espace.l),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!bureau) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BlastLogo(hauteur: 48),
                  ),
                  const SizedBox(height: Espace.xxl),
                ],
                const _Formulaire(),
              ],
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: bureau
          ? Row(
              children: [
                const Expanded(child: _Panneau()),
                Expanded(child: formulaire),
              ],
            )
          : formulaire,
    );
  }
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
    setState(() {
      _enCours = true;
      _erreur = null;
    });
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
    if (!mounted) return;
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
                decoration: InputDecoration(labelText: l10n.email),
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
                onFieldSubmitted: (_) => _connecter(),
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
                onFieldSubmitted: (_) => _connecter(),
                validator: (v) =>
                    (v ?? '').length == 6 ? null : l10n.codeSixChiffres,
                decoration: InputDecoration(labelText: l10n.code),
              ),
            ],
            if (_erreur != null) ...[
              const SizedBox(height: Espace.m),
              Semantics(
                liveRegion: true,
                child: Text(
                  _erreur!,
                  style: text.bodyMedium!.copyWith(color: BrandColors.cuivre),
                ),
              ),
            ],
            const SizedBox(height: Espace.l),
            FilledButton(
              onPressed: _enCours ? null : _connecter,
              child: _enCours
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: l10n.connexionEnCours,
                      ),
                    )
                  : Text(l10n.seConnecter),
            ),
            const SizedBox(height: Espace.l),
            if (_demande == null)
              Text(l10n.motDePasseOublie, style: text.bodySmall)
            else
              Align(
                alignment: Alignment.centerLeft,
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

/// Moitié gauche sur grand écran : l’identité, sur fond encre.
class _Panneau extends StatelessWidget {
  const _Panneau();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: BrandColors.encre,
      child: CustomPaint(
        painter: const _Ondes(),
        child: Padding(
          padding: const EdgeInsets.all(Espace.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BlastLogo(hauteur: 48, surSombre: true),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Text(
                  l10n.accueilSlogan,
                  style: Theme.of(context).textTheme.displaySmall!
                      .copyWith(color: BrandColors.blanc),
                ),
              ),
              const Spacer(),
              const BrandMark(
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
}

/// Les ondes du logo, en grand, depuis le coin en bas à droite.
class _Ondes extends CustomPainter {
  const _Ondes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final trait = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36
      ..color = BrandColors.cobalt.withValues(alpha: 0.45);
    for (final rayon in const [120.0, 210.0, 300.0]) {
      canvas.drawCircle(size.bottomRight(Offset.zero), rayon, trait);
    }
  }

  @override
  bool shouldRepaint(_Ondes oldDelegate) => false;
}
