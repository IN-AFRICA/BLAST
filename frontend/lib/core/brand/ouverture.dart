import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:path_parsing/path_parsing.dart';

import '../theme/brand_colors.dart';
import '../theme/tokens.dart';
import 'blast_logo.dart';
import 'brand_mark.dart';

/// Écran d’ouverture, à la suite de l’écran natif : l’icône émet ses ondes,
/// se range à côté du nom, puis une onde découvre l’application.
///
/// L’application se construit dessous dès que la session est relue.
class Ouverture extends StatefulWidget {
  const Ouverture({
    super.key,
    required this.prete,
    required this.child,
    this.animee = true,
  });

  final bool prete;
  final Widget child;

  /// Sinon le logo reste fixe, puis s’efface.
  final bool animee;

  @override
  State<Ouverture> createState() => _OuvertureState();
}

class _OuvertureState extends State<Ouverture> with TickerProviderStateMixin {
  static const _duree = 1.9;

  /// Secondes d’animation. Une image en retard ralentit la scène au lieu d’en
  /// sauter un morceau.
  final _temps = ValueNotifier(0.0);
  static const _pasMax = 0.05;

  late final _sortie =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700),
      )..addStatusListener((etat) {
        if (etat.isCompleted) setState(() => _finie = true);
      });
  late final Ticker _horloge = createTicker(_avancer);
  Duration _vu = Duration.zero;

  bool _fixe = false;
  bool _abregee = false;
  bool _sort = false;
  bool _finie = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fixe = !widget.animee || MediaQuery.disableAnimationsOf(context);
    if (!_finie && !_horloge.isActive) _horloge.start();
  }

  @override
  void dispose() {
    _horloge.dispose();
    _sortie.dispose();
    _temps.dispose();
    super.dispose();
  }

  void _avancer(Duration ecoule) {
    final pas = min((ecoule - _vu).inMicroseconds / 1e6, _pasMax);
    _vu = ecoule;
    if (_finie) {
      _horloge.stop();
      return;
    }
    _temps.value += _abregee ? pas * 3 : pas;
    if (!_sort && widget.prete && (_fixe || _temps.value >= _duree)) {
      setState(() => _sort = true);
      _sortie.forward();
    }
  }

  /// Distance entre le centre de l’écran natif et celui de la vue, quand la
  /// barre de navigation du téléphone n’en fait pas partie.
  double _decalageNatif(BuildContext context) {
    final vue = View.of(context);
    final cachee =
        (vue.display.size.height - vue.physicalSize.height) /
        vue.devicePixelRatio;
    return cachee > 0 && cachee <= 60 ? cachee / 2 : 0;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (widget.prete)
        KeyedSubtree(key: const ValueKey('application'), child: widget.child),
      if (!_finie)
        IgnorePointer(
          key: const ValueKey('ouverture'),
          ignoring: _sort,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _abregee = true,
            child: _scene(context),
          ),
        ),
    ],
  );

  Widget _scene(BuildContext context) {
    final scene = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandColors.cobalt,
      ),
      child: Semantics(
        label: 'Blast',
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _Scene(
              temps: _fixe ? const AlwaysStoppedAnimation(_duree) : _temps,
              sortie: _fixe ? const AlwaysStoppedAnimation(0) : _sortie,
              decalage: _decalageNatif(context),
            ),
            child: SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Espace.xl),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_temps, _sortie]),
                    builder: (_, marque) => Opacity(
                      opacity: _fixe
                          ? 1
                          : _phase(_temps.value, 1.2, 1.6) *
                                (1 - _phase(_sortie.value, 0, 0.4)),
                      child: marque,
                    ),
                    child: const BrandMark(size: 32, color: BrandColors.blanc),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return _fixe
        ? FadeTransition(opacity: ReverseAnimation(_sortie), child: scene)
        : scene;
  }
}

/// Avancement de 0 à 1 entre deux instants.
double _phase(double t, double debut, double fin) =>
    ((t - debut) / (fin - debut)).clamp(0.0, 1.0);

class _Scene extends CustomPainter {
  _Scene({required this.temps, required this.sortie, required this.decalage})
    : super(repaint: Listenable.merge([temps, sortie]));

  final ValueListenable<double> temps;
  final Animation<double> sortie;
  final double decalage;

  // Repères du dessin de l’icône, dans un carré de 512.
  static const _pivot = Offset(310, 254);
  static const _foyer = Offset(262, 304);

  /// Taille de l’icône sur l’écran natif (drawable/ouverture_icone.xml).
  static const _echelleNative = 0.29;

  // Repères du logo complet : centres de l’icône et de l’ensemble, largeur.
  static const _icone = Offset(350, 306);
  static const _ensemble = Offset(876.5, 306);
  static const _largeur = 1323.0;
  static const _echelleIcone = 0.7055;

  static final _lettres = [for (final trace in BlastLogo.lettres) _lire(trace)];

  static Path _lire(String trace) {
    final path = Path();
    writeSvgPathDataToPath(trace, _VersPath(path));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = temps.value;
    final centre = size.center(Offset.zero);
    final ajustement = min(size.width * 0.66, 340) / _largeur;
    final range = Curves.easeInOutCubic.transform(_phase(t, 0.75, 1.35));

    final position = Offset.lerp(
      centre + Offset(0, decalage),
      centre + (_icone - _ensemble) * ajustement,
      range,
    )!;
    final echelle =
        lerpDouble(_echelleNative, _echelleIcone * ajustement, range)! *
        _elan(t);
    final foyer = position + (_foyer - _pivot) * echelle;

    final portee = size.longestSide;
    final part = Curves.easeInCubic.transform(sortie.value);
    final rayon = part * portee * 1.1;

    canvas.save();
    if (rayon > 0) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(Rect.fromCircle(center: foyer, radius: rayon)),
      );
    }
    canvas.drawColor(BrandColors.cobalt, BlendMode.src);
    _ondes(canvas, t, foyer, portee);
    _dessinerNom(canvas, t, centre, ajustement);
    canvas
      ..translate(position.dx, position.dy)
      ..scale(echelle)
      ..translate(-_pivot.dx, -_pivot.dy);
    _dessinerIcone(canvas, t);
    canvas.restore();

    if (rayon > 0) {
      canvas.drawCircle(
        foyer,
        rayon,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28
          ..color = BrandColors.ciel.withValues(alpha: 1 - part),
      );
    }
  }

  /// L’icône se ramasse, puis se détend en lançant les ondes.
  double _elan(double t) => t < 0.2
      ? 1 - 0.1 * Curves.easeOut.transform(_phase(t, 0, 0.2))
      : 0.9 + 0.1 * Curves.easeOutBack.transform(_phase(t, 0.2, 0.6));

  void _ondes(Canvas canvas, double t, Offset foyer, double portee) {
    const vie = 1.1;
    const reprise = 1.3;
    const debuts = [0.22, 0.4, 0.58];
    final attente = t - _OuvertureState._duree;
    for (final debut in [
      ...debuts,
      // Tant que la session n’est pas relue, une onde part de temps en temps.
      if (attente > 0) _OuvertureState._duree + (attente ~/ reprise) * reprise,
    ]) {
      final p = _phase(t, debut, debut + vie);
      if (p <= 0 || p >= 1) continue;
      canvas.drawCircle(
        foyer,
        lerpDouble(30, portee * 0.7, Curves.easeOut.transform(p))!,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = lerpDouble(30, 6, p)!
          ..color = BrandColors.ciel.withValues(alpha: 0.3 * (1 - p)),
      );
    }
  }

  void _dessinerNom(Canvas canvas, double t, Offset centre, double ajustement) {
    for (final (i, lettre) in _lettres.indexed) {
      final p = _phase(t, 1.05 + i * 0.06, 1.45 + i * 0.06);
      if (p == 0) continue;
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..scale(ajustement)
        ..translate(
          559.6 - _ensemble.dx,
          451.6 - _ensemble.dy + 120 * (1 - Curves.easeOutCubic.transform(p)),
        )
        ..scale(0.3995, -0.3995)
        ..drawPath(
          lettre,
          Paint()..color = BrandColors.blanc.withValues(alpha: p),
        )
        ..restore();
    }
  }

  void _dessinerIcone(Canvas canvas, double t) {
    final blanc = Paint()..color = BrandColors.blanc;
    final ciel = Paint()..color = BrandColors.ciel;
    canvas
      ..drawRect(const Rect.fromLTRB(118, 96, 206, 304), blanc)
      ..drawCircle(
        _foyer,
        100,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 88
          ..color = BrandColors.blanc,
      )
      ..drawCircle(_foyer, 26, ciel);

    // Les deux arcs rentrent dans l’icône, puis repartent l’un après l’autre.
    for (final (i, rayon) in const [184.0, 232.0].indexed) {
      final rentre = Curves.easeIn.transform(_phase(t, 0, 0.18));
      final repart = _phase(t, 0.24 + i * 0.1, 0.62 + i * 0.1);
      final sorti = repart > 0;
      final place = sorti ? Curves.easeOutBack.transform(repart) : 1 - rentre;
      canvas.drawArc(
        Rect.fromCircle(center: _foyer, radius: lerpDouble(130, rayon, place)!),
        -1.3266,
        1.0823,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round
          ..color = BrandColors.ciel.withValues(
            alpha: sorti ? min(1, repart * 2) : 1 - rentre,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_Scene ancienne) =>
      ancienne.temps != temps ||
      ancienne.sortie != sortie ||
      ancienne.decalage != decalage;
}

class _VersPath implements PathProxy {
  const _VersPath(this._path);

  final Path _path;

  @override
  void moveTo(double x, double y) => _path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => _path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => _path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => _path.close();
}
