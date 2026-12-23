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
    this.onTap,
  });

  final String titre;
  final String detail;
  final String pied;

  /// État affiché à droite du titre.
  final Widget? etiquette;

  /// Null : rien à ouvrir, donc pas de flèche.
  final VoidCallback? onTap;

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
              padding: const EdgeInsets.all(Espace.m),
              child: Row(
                spacing: Espace.s,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Espace.s,
                          children: [
                            Expanded(
                              child: Text(titre, style: text.titleMedium),
                            ),
                            ?etiquette,
                          ],
                        ),
                        const SizedBox(height: Espace.xxs),
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: Espace.xs),
                        Text(pied, style: text.titleSmall),
                      ],
                    ),
                  ),
                  if (etiquette == null && onTap != null)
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
