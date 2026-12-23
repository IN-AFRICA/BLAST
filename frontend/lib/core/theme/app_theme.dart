import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'tokens.dart';

/// Thème de Blast, aligné sur le site IN AFRICA.
///
/// Repères du site :
/// * Polices : Lexend (titres, demi-gras, lettres resserrées), Inter (texte).
/// * Boutons en pilule, 48 px de haut, cobalt plein ou fond brume.
///   Les autres variantes (danger, blanc, sur fond sombre) sont dans
///   BoutonStyles.
/// * Cartes et encadrés : fond brume, coins de 24 px, sans ombre.
/// * Champs : fond blanc, bordure encre 45 %, coins de 12 px, focus cobalt.
/// * Erreurs en cuivre, jamais en rouge vif.
/// * Barre latérale sombre (encre) sur grand écran, comme l’espace interne.
///
/// Règles de rédaction de l’identité : aucun tiret (— ou –) dans les textes
/// visibles, pas de pastille avec halo devant un libellé, l’identité IN AFRICA
/// d’abord plutôt qu’un style générique.
abstract final class AppTheme {
  static const fontText = 'Inter';
  static const fontDisplay = 'Lexend';

  static ThemeData get light {
    final scheme = ColorScheme.light(
      primary: BrandColors.cobalt,
      onPrimary: BrandColors.blanc,
      primaryContainer: BrandColors.ciel,
      onPrimaryContainer: BrandColors.cobaltFonce,
      secondary: BrandColors.cuivre,
      onSecondary: BrandColors.blanc,
      // Bouton secondaire du site : fond brume, texte cobalt (FilledButton.tonal).
      secondaryContainer: BrandColors.brume,
      onSecondaryContainer: BrandColors.cobalt,
      tertiary: BrandColors.cuivreClair,
      onTertiary: BrandColors.encre,
      error: BrandColors.cuivre,
      onError: BrandColors.blanc,
      errorContainer: BrandColors.cuivreClair,
      onErrorContainer: BrandColors.encre,
      surface: BrandColors.blanc,
      onSurface: BrandColors.encre,
      onSurfaceVariant: BrandColors.encreDouce,
      surfaceContainerLowest: BrandColors.blanc,
      surfaceContainerLow: BrandColors.brume,
      surfaceContainer: BrandColors.brume,
      surfaceContainerHigh: BrandColors.brume,
      surfaceContainerHighest: BrandColors.ciel,
      outline: BrandColors.encreBordure,
      outlineVariant: BrandColors.encreTrait,
      inverseSurface: BrandColors.encre,
      onInverseSurface: BrandColors.blanc,
      inversePrimary: BrandColors.ciel,
      shadow: BrandColors.encre,
      scrim: BrandColors.encre,
      surfaceTint: Colors.transparent,
    );

    final text = _textTheme(scheme);
    const pilule = StadiumBorder();
    final boutonTexte = text.labelLarge!.copyWith(
      fontSize: TailleBouton.normal.texte,
    );
    const fenetre = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(Rayon.fenetre)),
    );
    const champ = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(Rayon.champ)),
    );
    final champs = _champs(text);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontText,
      textTheme: text,
      scaffoldBackgroundColor: BrandColors.blanc,
      canvasColor: BrandColors.blanc,
      visualDensity: VisualDensity.standard,
      hoverColor: BrandColors.brume,
      focusColor: BrandColors.cobalt.withValues(alpha: 0.12),
      splashFactory: InkRipple.splashFactory,
      dividerColor: BrandColors.encreTrait,
      iconTheme: const IconThemeData(color: BrandColors.encre, size: 22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: BrandColors.cobalt,
        selectionColor: BrandColors.ciel,
        selectionHandleColor: BrandColors.cobalt,
      ),

      // Barres
      appBarTheme: AppBarTheme(
        backgroundColor: BrandColors.blanc,
        foregroundColor: BrandColors.encre,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        shape: Border(
          bottom: BorderSide(color: BrandColors.encreTrait, width: traitFin),
        ),
      ),
      // Barre latérale sombre, comme l’espace interne du site (web et bureau).
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: BrandColors.encre,
        indicatorColor: BrandColors.blanc.withValues(alpha: 0.12),
        indicatorShape: champ,
        selectedIconTheme: const IconThemeData(color: BrandColors.blanc),
        unselectedIconTheme: IconThemeData(
          color: BrandColors.blanc.withValues(alpha: 0.85),
        ),
        selectedLabelTextStyle: text.labelLarge!.copyWith(
          color: BrandColors.blanc,
        ),
        unselectedLabelTextStyle: text.labelLarge!.copyWith(
          color: BrandColors.blanc.withValues(alpha: 0.85),
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: BrandColors.encre,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(),
      ),
      // Barre du bas sur mobile : claire, onglet actif sur fond ciel.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: BrandColors.blanc,
        indicatorColor: BrandColors.ciel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium!.copyWith(fontSize: 11, letterSpacing: 0),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? BrandColors.cobaltFonce
                : BrandColors.encreDouce,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: BrandColors.cobalt,
        unselectedLabelColor: BrandColors.encreDouce,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicatorColor: BrandColors.cobalt,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: BrandColors.encreTrait,
        dividerHeight: traitFin,
        overlayColor: const WidgetStatePropertyAll(BrandColors.brume),
      ),

      // Boutons. Le survol assombrit, comme hover:bg-cobalt-fonce sur le site.
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(0, TailleBouton.normal.hauteur),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: TailleBouton.normal.marge),
          ),
          shape: const WidgetStatePropertyAll(pilule),
          textStyle: WidgetStatePropertyAll(boutonTexte),
          elevation: const WidgetStatePropertyAll(0),
          overlayColor: _assombrir,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(0, TailleBouton.normal.hauteur),
          padding: EdgeInsets.symmetric(horizontal: TailleBouton.normal.marge),
          shape: pilule,
          textStyle: boutonTexte,
          backgroundColor: BrandColors.blanc,
          foregroundColor: BrandColors.cobalt,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, TailleBouton.normal.hauteur),
          padding: EdgeInsets.symmetric(horizontal: TailleBouton.normal.marge),
          shape: pilule,
          foregroundColor: BrandColors.cobalt,
          side: BorderSide(color: BrandColors.encreBordure),
          textStyle: boutonTexte,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: Espace.m),
          foregroundColor: BrandColors.cobalt,
          shape: pilule,
          textStyle: boutonTexte,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(44),
          foregroundColor: BrandColors.encre,
          hoverColor: BrandColors.brume,
          highlightColor: BrandColors.ciel,
          shape: const CircleBorder(),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BrandColors.cobalt,
        foregroundColor: BrandColors.blanc,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: StadiumBorder(),
        extendedTextStyle: TextStyle(
          fontFamily: fontText,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
          shape: const WidgetStatePropertyAll(pilule),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? BrandColors.cobalt
                : BrandColors.brume,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? BrandColors.blanc
                : BrandColors.encre,
          ),
        ),
      ),

      // Formulaires
      inputDecorationTheme: champs,
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: text.bodyLarge,
        inputDecorationTheme: champs,
        menuStyle: _menu,
      ),
      menuTheme: MenuThemeData(style: _menu),
      popupMenuTheme: PopupMenuThemeData(
        color: BrandColors.blanc,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: BrandColors.encre.withValues(alpha: 0.25),
        shape: champ,
        textStyle: text.bodyMedium,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: const WidgetStatePropertyAll(BrandColors.brume),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(pilule),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: Espace.m),
        ),
        textStyle: WidgetStatePropertyAll(text.bodyMedium),
        hintStyle: WidgetStatePropertyAll(
          text.bodyMedium!.copyWith(color: BrandColors.encreIndice),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        side: BorderSide(color: BrandColors.encreBordure, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? BrandColors.cobalt : null,
        ),
        checkColor: const WidgetStatePropertyAll(BrandColors.blanc),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BrandColors.cobalt
              : BrandColors.encreBordure,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(BrandColors.blanc),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BrandColors.cobalt
              : BrandColors.encre.withValues(alpha: 0.25),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbIcon: const WidgetStatePropertyAll(null),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: BrandColors.cobalt,
        inactiveTrackColor: BrandColors.ciel,
        thumbColor: BrandColors.cobalt,
        overlayColor: BrandColors.cobalt.withValues(alpha: 0.12),
      ),

      // Surfaces
      cardTheme: const CardThemeData(
        color: BrandColors.brume,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Rayon.carte)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: BrandColors.encreTrait,
        thickness: traitFin,
        space: traitFin,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: BrandColors.encreDouce,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
        subtitleTextStyle: text.bodyMedium!.copyWith(
          color: BrandColors.encreDouce,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: Espace.m),
        shape: champ,
        selectedColor: BrandColors.cobalt,
        selectedTileColor: BrandColors.brume,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        iconColor: BrandColors.cobalt,
        collapsedIconColor: BrandColors.encre,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: BrandColors.brume,
        selectedColor: BrandColors.cobalt,
        // Texte blanc sur la puce choisie (fond cobalt), encre sinon.
        labelStyle: text.labelLarge!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? BrandColors.blanc
                : BrandColors.encre,
          ),
        ),
        checkmarkColor: BrandColors.blanc,
        side: BorderSide.none,
        shape: pilule,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(
          horizontal: Espace.xs,
          vertical: Espace.xxs,
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: BrandColors.cuivre,
        textColor: BrandColors.blanc,
        textStyle: text.labelSmall!.copyWith(fontWeight: FontWeight.w600),
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: text.labelLarge!.copyWith(
          color: BrandColors.encreDouce,
        ),
        dataTextStyle: text.bodyMedium,
        dividerThickness: 1,
        headingRowHeight: 48,
        dataRowMinHeight: 52,
        dataRowMaxHeight: 64,
        dataRowColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.selected)
              ? BrandColors.brume
              : null,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          BrandColors.encre.withValues(alpha: 0.3),
        ),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(6),
      ),

      // Fenêtres et messages
      dialogTheme: DialogThemeData(
        backgroundColor: BrandColors.blanc,
        surfaceTintColor: Colors.transparent,
        barrierColor: BrandColors.encre.withValues(alpha: 0.5),
        shape: fenetre,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: Espace.m,
          vertical: Espace.l,
        ),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyLarge!.copyWith(
          color: BrandColors.encre.withValues(alpha: 0.8),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          Espace.l,
          0,
          Espace.l,
          Espace.l,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: BrandColors.blanc,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: BrandColors.encre.withValues(alpha: 0.5),
        showDragHandle: true,
        dragHandleColor: BrandColors.encreTrait,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Rayon.fenetre),
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: BrandColors.blanc,
        surfaceTintColor: Colors.transparent,
        shape: fenetre,
        headerBackgroundColor: BrandColors.brume,
        headerForegroundColor: BrandColors.encre,
        todayBorder: const BorderSide(color: BrandColors.cobalt),
        dayShape: const WidgetStatePropertyAll(CircleBorder()),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BrandColors.encre,
        contentTextStyle: text.bodyMedium!.copyWith(color: BrandColors.blanc),
        actionTextColor: BrandColors.ciel,
        behavior: SnackBarBehavior.floating,
        shape: champ,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(
          color: BrandColors.encre,
          borderRadius: BorderRadius.all(Radius.circular(Rayon.petit)),
        ),
        textStyle: text.bodySmall!.copyWith(color: BrandColors.blanc),
        waitDuration: const Duration(milliseconds: 400),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: BrandColors.cobalt,
        linearTrackColor: BrandColors.ciel,
        circularTrackColor: BrandColors.ciel,
      ),
    );
  }

  /// Survol et appui : une ombre d’encre par dessus la couleur du bouton.
  static final _assombrir = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.pressed)) {
      return BrandColors.encre.withValues(alpha: 0.2);
    }
    if (states.contains(WidgetState.hovered)) {
      return BrandColors.encre.withValues(alpha: 0.14);
    }
    if (states.contains(WidgetState.focused)) {
      return BrandColors.encre.withValues(alpha: 0.14);
    }
    return null;
  });

  static final _menu = MenuStyle(
    backgroundColor: const WidgetStatePropertyAll(BrandColors.blanc),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(6),
    shadowColor: WidgetStatePropertyAll(
      BrandColors.encre.withValues(alpha: 0.25),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Rayon.champ)),
      ),
    ),
  );

  static InputDecorationThemeData _champs(TextTheme text) =>
      InputDecorationThemeData(
        filled: true,
        fillColor: BrandColors.blanc,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        hintStyle: text.bodyLarge!.copyWith(color: BrandColors.encreIndice),
        labelStyle: text.bodyLarge!.copyWith(color: BrandColors.encreDouce),
        floatingLabelStyle: text.bodyLarge!.copyWith(color: BrandColors.cobalt),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall!.copyWith(color: BrandColors.cuivre),
        prefixIconColor: BrandColors.encreDouce,
        suffixIconColor: BrandColors.encreDouce,
        border: _bordure(BrandColors.encreBordure),
        enabledBorder: _bordure(BrandColors.encreBordure),
        focusedBorder: _bordure(BrandColors.cobalt, largeur: 2),
        errorBorder: _bordure(BrandColors.cuivre),
        focusedErrorBorder: _bordure(BrandColors.cuivre, largeur: 2),
        disabledBorder: _bordure(BrandColors.encreTrait),
      );

  static OutlineInputBorder _bordure(Color couleur, {double largeur = 1}) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Rayon.champ)),
        borderSide: BorderSide(color: couleur, width: largeur),
      );

  /// Titres en Lexend demi-gras, lettres resserrées comme titre-1, 2 et 3 du site.
  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle titre(double taille, double resserrement, double hauteur) =>
        TextStyle(
          fontFamily: fontDisplay,
          fontWeight: FontWeight.w600,
          fontSize: taille,
          height: hauteur,
          letterSpacing: taille * resserrement,
          color: scheme.onSurface,
        );
    TextStyle texte(
      double taille, {
      FontWeight poids = FontWeight.w400,
      Color? couleur,
    }) => TextStyle(
      fontFamily: fontText,
      fontWeight: poids,
      fontSize: taille,
      height: 1.5,
      letterSpacing: 0,
      color: couleur ?? scheme.onSurface,
    );

    return TextTheme(
      // titre-1
      displayLarge: titre(56, -0.04, 1),
      displayMedium: titre(48, -0.04, 1),
      // titre-2
      displaySmall: titre(40, -0.035, 1.06),
      headlineLarge: titre(34, -0.035, 1.06),
      headlineMedium: titre(28, -0.03, 1.1),
      // titre-3
      headlineSmall: titre(24, -0.02, 1.2),
      titleLarge: titre(20, -0.02, 1.2),
      titleMedium: texte(16, poids: FontWeight.w600),
      titleSmall: texte(14, poids: FontWeight.w600),
      // text-lg, le corps courant du site
      bodyLarge: texte(18),
      bodyMedium: texte(16),
      bodySmall: texte(14, couleur: BrandColors.encreDouce),
      labelLarge: texte(14, poids: FontWeight.w600),
      labelMedium: texte(12, poids: FontWeight.w600),
      labelSmall: texte(11, poids: FontWeight.w500),
    );
  }
}
