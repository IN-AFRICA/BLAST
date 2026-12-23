import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Encadré discret qui signale un problème.
class MessageAlerte extends StatelessWidget {
  const MessageAlerte(this.message, {super.key, this.icone});

  final String message;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Espace.s),
    decoration: BoxDecoration(
      color: BrandColors.cuivre.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(Rayon.champ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espace.xs,
      children: [
        Icon(icone ?? Icons.error_outline, size: 20, color: BrandColors.cuivre),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: BrandColors.cuivre),
          ),
        ),
      ],
    ),
  );
}
