import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Élément d’une liste de segments, de modèles ou de campagnes : ouvre son
/// détail.
class CarteListe extends StatelessWidget {
  const CarteListe({
    super.key,
    required this.titre,
    required this.detail,
    required this.pied,
    this.etiquette,
    required this.onTap,
  });

  final String titre;
  final String detail;
  final String pied;

  /// État affiché au-dessus du titre.
  final Widget? etiquette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Espace.l),
              child: Row(
                spacing: Espace.m,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (etiquette case final etiquette?) ...[
                          etiquette,
                          const SizedBox(height: Espace.xs),
                        ],
                        Text(titre, style: text.titleLarge),
                        const SizedBox(height: Espace.xs),
                        Text(
                          detail,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: Espace.s),
                        Text(pied, style: text.titleSmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
