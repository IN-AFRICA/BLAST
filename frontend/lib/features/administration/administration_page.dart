import 'package:flutter/material.dart';

import '../../core/navigation/coquille.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'domaines_onglet.dart';
import 'journal_onglet.dart';
import 'utilisateurs_onglet.dart';

/// Réservée aux administrateurs.
class AdministrationPage extends StatelessWidget {
  const AdministrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: retourSection(context),
          titleSpacing: retourSection(context) == null ? null : 0,
          title: Text(l10n.administration),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.utilisateurs),
              Tab(text: l10n.domaines),
              Tab(text: l10n.journal),
            ],
          ),
        ),
        body: const TabBarView(
          children: [UtilisateursOnglet(), DomainesOnglet(), JournalOnglet()],
        ),
      ),
    );
  }
}

/// Mise en page commune des onglets : une action, puis le contenu.
class CadreOnglet extends StatelessWidget {
  const CadreOnglet({
    super.key,
    this.filtre,
    required this.action,
    required this.contenu,
  });

  /// À gauche de l’action.
  final Widget? filtre;
  final Widget action;
  final List<Widget> contenu;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Espace.m),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [filtre ?? const SizedBox.shrink(), action],
              ),
              const SizedBox(height: Espace.s),
              ...contenu,
            ],
          ),
        ),
      ),
    );
  }
}
