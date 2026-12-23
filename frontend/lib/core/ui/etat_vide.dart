import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Écran ou liste sans contenu, avec l’action pour commencer quand il y en a
/// une.
class EtatVide extends StatelessWidget {
  const EtatVide({
    super.key,
    required this.icone,
    required this.titre,
    this.message,
    this.action,
  });

  final IconData icone;
  final String titre;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espace.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: BrandColors.brume,
                child: Icon(icone, size: 32, color: BrandColors.cobalt),
              ),
              const SizedBox(height: Espace.l),
              Text(
                titre,
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (message case final message?) ...[
                const SizedBox(height: Espace.xs),
                Text(
                  message,
                  style: text.bodyMedium!.copyWith(
                    color: BrandColors.encreDouce,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: Espace.l),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
