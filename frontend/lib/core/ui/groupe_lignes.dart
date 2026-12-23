import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Lignes à toucher réunies dans une même carte, séparées par un trait.
class GroupeLignes extends StatelessWidget {
  const GroupeLignes(this.lignes, {super.key});

  final List<Widget> lignes;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTileTheme.merge(
      minTileHeight: 60,
      horizontalTitleGap: Espace.s,
      shape: const RoundedRectangleBorder(),
      child: Column(
        children: [
          for (final (i, ligne) in lignes.indexed) ...[
            if (i > 0) const Divider(indent: Espace.m, endIndent: Espace.m),
            ligne,
          ],
        ],
      ),
    ),
  );
}
