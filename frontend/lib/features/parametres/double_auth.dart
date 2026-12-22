import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_service.dart';
import '../../core/auth/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/confirmer.dart';
import '../../l10n/app_localizations.dart';

/// État de la double authentification du compte, pour l’activer ou la retirer.
class DoubleAuth extends ConsumerWidget {
  const DoubleAuth({super.key});

  Future<void> _changer(BuildContext context, WidgetRef ref, bool oui) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    try {
      if (oui) {
        final cle = await ref.read(authServiceProvider).preparerDoubleAuth();
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (_) => _DialogueActiver(cle),
        );
      } else if (await confirmer(
        context,
        titre: l10n.desactiverDoubleAuthTitre,
        message: l10n.desactiverDoubleAuthMessage,
        action: l10n.desactiver,
        danger: true,
      )) {
        await ref.read(sessionProvider.notifier).desactiverDoubleAuth();
      }
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(sessionProvider)?.doubleAuth ?? false;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Espace.l,
          vertical: Espace.xs,
        ),
        value: active,
        onChanged: (oui) => _changer(context, ref, oui),
        title: Text(l10n.doubleAuth),
        subtitle: Text(
          active ? l10n.doubleAuthActive : l10n.doubleAuthInactive,
        ),
      ),
    );
  }
}

class _DialogueActiver extends ConsumerStatefulWidget {
  const _DialogueActiver(this.cle);

  final String cle;

  @override
  ConsumerState<_DialogueActiver> createState() => _DialogueActiverState();
}

class _DialogueActiverState extends ConsumerState<_DialogueActiver> {
  final _code = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _activer() async {
    final l10n = AppLocalizations.of(context);
    if (_enCours) return;
    if (_code.text.length != 6) {
      setState(() => _erreur = l10n.codeSixChiffres);
      return;
    }
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      await ref.read(sessionProvider.notifier).activerDoubleAuth(_code.text);
    } on CodeInvalide {
      erreur = l10n.codeRefuse;
    } on Exception {
      erreur = l10n.operationImpossible;
    }
    if (!mounted) return;
    if (erreur == null) {
      Navigator.of(context).pop();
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
      title: Text(l10n.doubleAuth),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espace.m,
        children: [
          Text(l10n.doubleAuthCle),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  widget.cle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.copier,
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: widget.cle.replaceAll(' ', '')),
                ),
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            onSubmitted: (_) => _activer(),
            decoration: InputDecoration(
              labelText: l10n.code,
              errorText: _erreur,
            ),
          ),
        ],
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          onPressed: _enCours ? null : _activer,
          child: Text(l10n.activer),
        ),
      ],
    );
  }
}
