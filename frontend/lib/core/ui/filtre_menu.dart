import 'package:flutter/material.dart';

/// Puce qui ouvre un menu de choix : « Ville », puis « Lubumbashi » une fois
/// choisie. Le premier choix du menu, [tous], retire le filtre.
class FiltreMenu<T extends Object> extends StatelessWidget {
  const FiltreMenu({
    super.key,
    required this.nom,
    required this.tous,
    required this.valeur,
    required this.choix,
    required this.libelle,
    required this.onChoisir,
  });

  final String nom;
  final String tous;
  final T? valeur;
  final List<T> choix;
  final String Function(T) libelle;
  final ValueChanged<T?> onChoisir;

  @override
  Widget build(BuildContext context) {
    final actuelle = valeur;
    return MenuAnchor(
      menuChildren: [
        for (final option in [null, ...choix])
          MenuItemButton(
            trailingIcon: option == actuelle
                ? const Icon(Icons.check, size: 18)
                : null,
            onPressed: () => onChoisir(option),
            child: Text(option == null ? tous : libelle(option)),
          ),
      ],
      builder: (context, menu, _) => FilterChip(
        selected: actuelle != null,
        tooltip: nom,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(actuelle == null ? nom : libelle(actuelle)),
            // Prend la couleur du texte de la puce.
            Builder(
              builder: (context) => Icon(
                Icons.arrow_drop_down,
                size: 20,
                color: DefaultTextStyle.of(context).style.color,
              ),
            ),
          ],
        ),
        onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
