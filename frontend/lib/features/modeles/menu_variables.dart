import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'variables.dart';

class MenuVariables extends StatelessWidget {
  const MenuVariables({super.key, required this.onChoisir});

  /// Reçoit le nom de la variable, sans accolades.
  final ValueChanged<String> onChoisir;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      consumeOutsideTap: true,
      menuChildren: [
        for (final variable in Variable.values) ...[
          if (variable.index > 0) const Divider(height: traitFin),
          MenuItemButton(
            onPressed: () => onChoisir(variable.name),
            child: Text(variable._libelle(l10n)),
          ),
        ],
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: l10n.insererVariable,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.data_object),
      ),
    );
  }
}

extension on Variable {
  String _libelle(AppLocalizations l10n) => switch (this) {
    Variable.prenom => l10n.prenom,
    Variable.nom => l10n.nom,
    Variable.entreprise => l10n.entreprise,
    Variable.poste => l10n.poste,
    Variable.secteur => l10n.secteur,
    Variable.ville => l10n.ville,
    Variable.province => l10n.province,
    Variable.pays => l10n.pays,
    Variable.email => l10n.email,
  };
}
