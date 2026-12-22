import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/brand_colors.dart';

/// Logo « in » d’IN AFRICA, repris du site (BrandMark.vue).
///
/// Le logo reste toujours d’une seule couleur, point du « i » compris.
/// La petite capsule sous l’arche fait partie du logo officiel ; on peut la
/// retirer là où elle gêne (sur une photo, par exemple).
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 40,
    this.color = BrandColors.cobalt,
    this.capsule = true,
    this.semanticLabel,
  });

  /// Hauteur du logo ; la largeur suit ses proportions.
  final double size;
  final Color color;
  final bool capsule;

  /// À donner quand le logo est seul (sans le nom écrit à côté).
  final String? semanticLabel;

  static const _viewBox = '69 30 415 438';

  static String _svg({required bool capsule}) =>
      '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="$_viewBox" fill="#000">
  <circle cx="110.5" cy="71.5" r="41.5"/>
  <path d="M71 124a3 3 0 0 1 3-3h73a3 3 0 0 1 3 3v204.5a39.5 39.5 0 0 1-79 0Z"/>
  <path d="M164 124a3 3 0 0 1 3-3h73a3 3 0 0 1 3 3v25A156 156 0 0 1 484 280v153a35 35 0 0 1-70 0V280a85.5 85.5 0 0 0-171-8v56.5a39.5 39.5 0 0 1-79 0Z"/>
  ${capsule ? '<rect x="268.5" y="295.5" width="113" height="47" rx="23.5" fill="none" stroke="#000" stroke-width="5"/>' : ''}
</svg>''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _svg(capsule: capsule),
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
