import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// « 1 à 25 sur 64 », avec page précédente et suivante.
class Pagination extends StatelessWidget {
  const Pagination({
    super.key,
    required this.page,
    required this.parPage,
    required this.total,
    required this.onPage,
    this.marge = 0,
  });

  /// À partir de 0.
  final int page;
  final int parPage;
  final int total;
  final double marge;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final debut = page * parPage + 1;
    final fin = (debut + parPage - 1).clamp(0, total);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: marge, vertical: Espace.s),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.plagePagination(debut, fin, total),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          IconButton(
            tooltip: l10n.pagePrecedente,
            onPressed: page == 0 ? null : () => onPage(page - 1),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: l10n.pageSuivante,
            onPressed: fin >= total ? null : () => onPage(page + 1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
