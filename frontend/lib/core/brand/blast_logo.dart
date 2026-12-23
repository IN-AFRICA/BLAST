import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo de Blast, repris des fichiers officiels (blast-logo.svg et
/// blast-icone.svg), sans la marge autour.
///
/// Pour le logo d’IN AFRICA, voir BrandMark.
class BlastLogo extends StatelessWidget {
  /// L’icône suivie du nom ; `surSombre` écrit le nom en blanc.
  const BlastLogo({super.key, this.hauteur = 40, this.surSombre = false})
    : avecNom = true;

  /// L’icône seule, là où la place manque.
  const BlastLogo.icone({super.key, this.hauteur = 40})
    : avecNom = false,
      surSombre = false;

  final double hauteur;
  final bool surSombre;
  final bool avecNom;

  static const _icone =
      '<rect width="512" height="512" rx="116" fill="#004AAD"/>'
      '<g transform="translate(256 256) scale(.86) translate(-310 -254)">'
      '<path fill="#FFFFFF" d="M118 96H206V304H118Z"/>'
      '<circle cx="262" cy="304" r="100" fill="none" stroke="#FFFFFF" stroke-width="88"/>'
      '<circle cx="262" cy="304" r="26" fill="#CFE6F9"/>'
      '<path d="M306.5 125.5A184 184 0 0 1 440.5 259.5" fill="none" stroke="#CFE6F9" stroke-width="30" stroke-linecap="round"/>'
      '<path d="M318.1 78.9A232 232 0 0 1 487.1 247.9" fill="none" stroke="#CFE6F9" stroke-width="30" stroke-linecap="round"/>'
      '</g>';

  /// Le mot « blast », vectorisé dans le fichier officiel, lettre par lettre.
  static const lettres = [
    'M390 -11Q354 -11 321.0 -1.0Q288 9 262 26Q240 40 224 58L220 1H71V740H232V476Q246 492 265 505Q291 522 322.0 532.0Q353 542 386 542Q455 542 508.5 506.5Q562 471 593.0 408.5Q624 346 624 266Q624 185 593.5 122.5Q563 60 510.0 24.5Q457 -11 390 -11Z M348 124Q384 124 411.0 142.0Q438 160 452.5 191.5Q467 223 467 266Q467 308 452.5 340.0Q438 372 411.0 389.0Q384 406 348 406Q311 406 284.0 389.0Q257 372 242.0 340.0Q227 308 227 266Q227 223 242.0 191.5Q257 160 284.0 142.0Q311 124 348 124Z',
    'M718 0V740H878V0Z',
    'M1205 -9Q1138 -9 1085.5 26.5Q1033 62 1002.0 124.5Q971 187 971 266Q971 347 1002.0 409.0Q1033 471 1087.0 506.5Q1141 542 1210 542Q1248 542 1279.5 531.0Q1311 520 1335 501Q1354 485 1368 467V531H1527V0H1365V63Q1350 46 1331 32Q1305 13 1273.0 2.0Q1241 -9 1205 -9Z M1249 126Q1286 126 1313.0 143.0Q1340 160 1355.0 191.5Q1370 223 1370.0 266.0Q1370 309 1355.0 340.5Q1340 372 1313.0 389.5Q1286 407 1249 407Q1213 407 1186.5 389.5Q1160 372 1145.0 340.5Q1130 309 1130.0 266.0Q1130 223 1145.0 191.5Q1160 160 1186.5 143.0Q1213 126 1249 126Z',
    'M1835 -10Q1757 -10 1697.5 15.0Q1638 40 1603 82L1700 166Q1731 135 1770.0 120.5Q1809 106 1844 106Q1858 106 1869.0 109.0Q1880 112 1887.5 117.5Q1895 123 1899.0 130.5Q1903 138 1903 148Q1903 168 1885 179Q1876 184 1855.0 191.0Q1834 198 1801 207Q1754 219 1719.5 235.5Q1685 252 1663 274Q1643 295 1632.0 320.5Q1621 346 1621 378Q1621 415 1638.5 445.0Q1656 475 1685.5 497.0Q1715 519 1753.5 530.5Q1792 542 1833 542Q1877 542 1917.0 532.0Q1957 522 1991.5 504.0Q2026 486 2053 461L1969 367Q1951 384 1928.5 397.5Q1906 411 1882.0 419.0Q1858 427 1838 427Q1823 427 1811.5 424.5Q1800 422 1792.0 416.5Q1784 411 1780.0 403.5Q1776 396 1776 386Q1776 376 1781.5 367.0Q1787 358 1797 352Q1807 346 1829.0 338.5Q1851 331 1889 320Q1936 307 1970.0 291.0Q2004 275 2024 253Q2040 236 2048.0 213.5Q2056 191 2056 165Q2056 114 2027.5 74.5Q1999 35 1949.0 12.5Q1899 -10 1835 -10Z',
    'M2183 0V391H2089V531H2183V665H2343V531H2446V391H2343V0Z',
  ];

  String get _svg => avecNom
      ? '<svg xmlns="http://www.w3.org/2000/svg" viewBox="96 96 1442 420">'
            '<g transform="translate(96 96) scale(0.8203125)">$_icone</g>'
            '<path fill="${surSombre ? '#FFFFFF' : '#07152B'}" '
            'transform="translate(559.6 451.6) scale(0.3995 -0.3995)" d="${lettres.join(' ')}"/>'
            '</svg>'
      : '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">$_icone</svg>';

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    _svg,
    height: hauteur,
    width: avecNom ? hauteur * 1442 / 420 : hauteur,
    semanticsLabel: 'Blast',
  );
}
