import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'svg_path.dart';

/// O formă dintr-o iconiță SVG.
@immutable
sealed class IconShape {
  const IconShape();

  void addTo(Path path);
}

/// `<path d="…">`
class IconPath extends IconShape {
  const IconPath(this.d);

  final String d;

  @override
  void addTo(Path path) => path.addPath(parseSvgPath(d), Offset.zero);
}

/// `<circle cx cy r>`
class IconCircle extends IconShape {
  const IconCircle(this.cx, this.cy, this.r);

  final double cx, cy, r;

  @override
  void addTo(Path path) => path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
}

/// `<rect x y width height rx>`
class IconRect extends IconShape {
  const IconRect(this.x, this.y, this.width, this.height, [this.rx = 0]);

  final double x, y, width, height, rx;

  @override
  void addTo(Path path) => path.addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, width, height), Radius.circular(rx)),
  );
}

/// `transform="rotate(deg cx cy)"` aplicat unei forme (bancă romană 45°).
class IconRotated extends IconShape {
  const IconRotated(this.degrees, this.cx, this.cy, this.shape);

  final double degrees, cx, cy;
  final IconShape shape;

  @override
  void addTo(Path path) {
    final inner = Path();
    shape.addTo(inner);
    final a = degrees * math.pi / 180;
    final c = math.cos(a), s = math.sin(a);
    // Rotație în jurul (cx, cy), ca în SVG: translate(cx, cy) · rotate(a) · translate(-cx, -cy).
    final m = Float64List.fromList([
      c, s, 0, 0, //
      -s, c, 0, 0,
      0, 0, 1, 0,
      cx - c * cx + s * cy, cy - s * cx - c * cy, 0, 1,
    ]);
    path.addPath(inner.transform(m), Offset.zero);
  }
}

/// `stroke-width` pus pe o singură formă, altul decât al iconiței (perna băncii pentru abdomene).
class IconStroke extends IconShape {
  const IconStroke(this.width, this.shape);

  final double width;
  final IconShape shape;

  @override
  void addTo(Path path) => shape.addTo(path);
}

/// Iconiță vectorială copiată din SVG-urile din design (stil Lucide: contur, capete rotunjite).
@immutable
class AppIconData {
  const AppIconData(this.shapes, {this.viewBox = 24, this.filled = false, this.strokeWidth = 2});

  final List<IconShape> shapes;

  /// Latura `viewBox`-ului (24 pentru iconițele UI, 32 pentru aparate).
  final double viewBox;

  /// `fill` în loc de `stroke` (play, pauză).
  final bool filled;

  /// Grosimea implicită a conturului, în unitățile viewBox-ului (ca în SVG).
  final double strokeWidth;

  static final Expando<Path> _cache = Expando<Path>('AppIconData.path');

  /// Path-ul combinat, calculat o singură dată.
  Path get path => _cache[this] ??= _build();

  Path _build() {
    final p = Path();
    for (final s in shapes) {
      s.addTo(p);
    }
    return p;
  }

  static final Expando<List<(Path, double)>> _strokesCache = Expando('AppIconData.strokes');

  /// Contururile de desenat, cu grosimea fiecăruia: formele obișnuite împreună, apoi cele cu
  /// grosimea lor ([IconStroke]).
  List<(Path, double)> get strokes => _strokesCache[this] ??= _buildStrokes();

  List<(Path, double)> _buildStrokes() {
    final own = shapes.whereType<IconStroke>().toList();
    if (own.isEmpty) return [(path, strokeWidth)];
    final common = Path();
    for (final s in shapes) {
      if (s is! IconStroke) s.addTo(common);
    }
    return [
      (common, strokeWidth),
      for (final s in own) (_pathOf(s), s.width),
    ];
  }

  static Path _pathOf(IconShape shape) {
    final p = Path();
    shape.addTo(p);
    return p;
  }
}

/// Setul de iconițe din `design/screens/*.dc.html`.
abstract final class AppIcons {
  // ── Navigare ───────────────────────────────────────────────────────────────
  static const arrowRight = AppIconData([
    IconPath('M5 12h14'),
    IconPath('M13 6l6 6-6 6'),
  ], strokeWidth: 2.2);
  static const chevronLeft = AppIconData([IconPath('M15 18l-6-6 6-6')]);
  static const chevronRight = AppIconData([IconPath('M9 6l6 6-6 6')]);
  static const chevronDown = AppIconData([IconPath('M6 9l6 6 6-6')], strokeWidth: 2.2);
  static const chevronsHorizontal = AppIconData([
    IconPath('M9 7l-5 5 5 5M15 7l5 5-5 5'),
  ], strokeWidth: 2.2);
  static const close = AppIconData([IconPath('M6 6l12 12M18 6L6 18')]);

  // ── Acțiuni ────────────────────────────────────────────────────────────────
  static const check = AppIconData([IconPath('M5 12l5 5 9-10')], strokeWidth: 2.4);
  static const plus = AppIconData([IconPath('M12 5v14'), IconPath('M5 12h14')]);
  static const refresh = AppIconData([
    IconPath('M20 11a8 8 0 1 0-2.3 5.7'),
    IconPath('M20 4v7h-7'),
  ]);
  static const bookmark = AppIconData([IconPath('M6 4h12v17l-6-4-6 4z')]);
  static const swap = AppIconData([
    IconPath('M7 4L3 8l4 4'),
    IconPath('M3 8h14'),
    IconPath('M17 20l4-4-4-4'),
    IconPath('M21 16H7'),
  ]);
  static const play = AppIconData([IconPath('M7 4l13 8-13 8z')], filled: true);
  static const pause = AppIconData([
    IconRect(6, 5, 4, 14, 1),
    IconRect(14, 5, 4, 14, 1),
  ], filled: true);
  static const loop = AppIconData([
    IconPath('M17 2l4 4-4 4'),
    IconPath('M3 11V9a3 3 0 0 1 3-3h15'),
    IconPath('M7 22l-4-4 4-4'),
    IconPath('M21 13v2a3 3 0 0 1-3 3H3'),
  ], strokeWidth: 2.2);
  static const more = AppIconData([
    IconCircle(5, 12, 1),
    IconCircle(12, 12, 1),
    IconCircle(19, 12, 1),
  ]);
  static const send = arrowRight;

  // ── Informații ─────────────────────────────────────────────────────────────
  static const info = AppIconData([IconCircle(12, 12, 9), IconPath('M12 11v6M12 7.5v.5')]);
  static const alert = AppIconData([IconCircle(12, 12, 9), IconPath('M12 8v5M12 16.5v.5')]);
  static const lock = AppIconData([
    IconRect(5, 11, 14, 10, 2),
    IconPath('M8 11V8a4 4 0 0 1 8 0v3'),
  ]);
  static const shield = AppIconData([IconPath('M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z')]);

  /// Document (bannerul pentru acordurile cu text nou, AziBannerAcorduri).
  static const document = AppIconData([IconPath('M7 3h7l4 4v14H7z'), IconPath('M14 3v4h4M10 12h5M10 16h5')], strokeWidth: 1.9);
  static const bell = AppIconData([
    IconPath('M6 8a6 6 0 0 1 12 0c0 7 3 8 3 8H3s3-1 3-8'),
    IconPath('M10 20a2 2 0 0 0 4 0'),
  ], strokeWidth: 1.9);
  static const mapPin = AppIconData([
    IconPath('M12 21s-7-6.5-7-12a7 7 0 0 1 14 0c0 5.5-7 12-7 12z'),
    IconCircle(12, 9, 2.5),
  ]);

  // ── Cont (ContNou, Autentificare, ConfirmaEmail) ──────────────────────────
  static const eye = AppIconData([
    IconPath('M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z'),
    IconCircle(12, 12, 3),
  ], strokeWidth: 1.9);

  /// Parola e vizibilă: „Ascunde parola” (nu e în design, ochiul tăiat, stil Lucide).
  static const eyeOff = AppIconData([
    IconPath('M2 12s3.5-7 10-7c1.6 0 3 .4 4.3 1M22 12s-3.5 7-10 7c-1.6 0-3-.4-4.3-1'),
    IconPath('M9.9 9.9a3 3 0 0 0 4.2 4.2'),
    IconPath('M3 3l18 18'),
  ], strokeWidth: 1.9);
  static const search = AppIconData([IconCircle(11, 11, 7), IconPath('M20 20l-4-4')]);

  /// Insigna „Schimbă avatarul” din Profil.
  static const pencil = AppIconData([IconPath('M4 20h4L19 9l-4-4L4 16z')], strokeWidth: 2.4);

  /// Plicul mare din ConfirmaEmail (viewBox 48).
  static const mail = AppIconData([
    IconRect(6, 11, 36, 26, 4),
    IconPath('M7 13l17 13 17-13'),
  ], viewBox: 48, strokeWidth: 2.4);

  // ── Antrenament ────────────────────────────────────────────────────────────
  static const flame = AppIconData([
    IconPath('M12 3c2 3 5 5 5 9a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-8z'),
  ], strokeWidth: 1.8);
  static const cooldown = AppIconData([
    IconPath('M4 18c4 0 6-3 8-6s4-6 8-6'),
    IconPath('M4 12h4M16 12h4'),
  ], strokeWidth: 1.8);
  static const trendingUp = AppIconData([
    IconPath('M4 18l6-6 4 4 6-8'),
    IconPath('M15 8h5v5'),
  ], strokeWidth: 1.9);
  static const volume = AppIconData([
    IconPath('M4 10v4h4l5 4V6L8 10z'),
    IconPath('M16 9a4 4 0 0 1 0 6M18.5 6.5a8 8 0 0 1 0 11'),
  ], strokeWidth: 1.9);

  // ── Cameră / poze ──────────────────────────────────────────────────────────
  static const camera = AppIconData([
    IconPath('M4 8h3l2-3h6l2 3h3v11H4z'),
    IconCircle(12, 13, 3.5),
  ], strokeWidth: 1.8);
  static const flash = AppIconData([IconPath('M13 3L5 14h6l-1 7 8-11h-6z')]);

  /// Comută camera frontală / din spate (captura pozelor de start; nu e în design, stil Lucide).
  static const switchCamera = AppIconData([
    IconPath('M11 19H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h5'),
    IconPath('M13 5h7a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2h-5'),
    IconCircle(12, 12, 3),
    IconPath('M18 22l-3-3 3-3M6 2l3 3-3 3'),
  ], strokeWidth: 1.8);

  /// Temporizator (captura pozelor de start; nu e în design, stil Lucide).
  static const timer = AppIconData([
    IconPath('M10 2h4M12 14l3-3'),
    IconCircle(12, 14, 8),
  ], strokeWidth: 1.9);
  static const image = AppIconData([
    IconRect(3, 5, 18, 14, 2),
    IconPath('M3 16l5-5 4 4 3-3 6 6'),
  ], strokeWidth: 1.8);
  static const compare = AppIconData([
    IconRect(3, 4, 18, 16, 2),
    IconPath('M12 4v16'),
  ], strokeWidth: 1.9);

  // ── Comunitățile tale (ComunitatileTale.dc.html, ADouaComunitate.dc.html) ─────
  /// „Acasă · localitatea contului”.
  static const communityHome = AppIconData([IconPath('M4 11l8-7 8 7v9H4z'), IconPath('M10 20v-5h4v5')]);

  /// „Unde studiezi sau lucrezi”.
  static const studyCap = AppIconData([IconPath('M3 9l9-5 9 5-9 5z'), IconPath('M7 11.5V16c3 2 7 2 10 0v-4.5')]);

  /// Cardul de așteptare și nota cu data următoarei schimbări.
  static const waitClock = AppIconData([IconCircle(12, 13, 8), IconPath('M12 9v4l3 2M9 2h6')]);

  // ── Tab bar (stroke 1.9) ───────────────────────────────────────────────────
  static const home = AppIconData([
    IconPath('M4 11l8-7 8 7v9H4z'),
    IconPath('M10 20v-6h4v6'),
  ], strokeWidth: 1.9);
  static const calendar = AppIconData([
    IconRect(4, 5, 16, 15, 2),
    IconPath('M4 10h16M9 3v4M15 3v4'),
  ], strokeWidth: 1.9);

  /// „Mută pe altă zi” (OptiuniSesiune).
  static const calendarMove = AppIconData([
    IconRect(4, 5, 16, 15, 2),
    IconPath('M4 10h16M9 3v4M15 3v4M10 15h6M14 13l2 2-2 2'),
  ], strokeWidth: 1.9);

  /// „Sari peste” (OptiuniSesiune).
  static const skip = AppIconData([IconPath('M5 5l9 7-9 7z'), IconPath('M18 5v14')], strokeWidth: 1.9);

  /// „»”: ziua sărită în banda săptămânii de pe Azi (AziSarit.dc.html).
  static const chevronsRight = AppIconData([IconPath('M5 6l6 6-6 6M13 6l6 6-6 6')], strokeWidth: 3);

  /// „De ce acest antrenament” (AntrenamentInPlus).
  static const star = AppIconData([
    IconPath('M12 2l2.4 6.2L21 9l-5 4.4L17.5 20 12 16.6 6.5 20 8 13.4 3 9l6.6-.8z'),
  ], strokeWidth: 2.2);
  static const message = AppIconData([
    IconPath('M4 5h16v11H9l-5 4z'),
    IconPath('M8 9h8M8 12h5'),
  ], strokeWidth: 1.9);
  static const user = AppIconData([
    IconCircle(12, 8, 4),
    IconPath('M4 20c1.5-4 4.5-6 8-6s6.5 2 8 6'),
  ], strokeWidth: 1.9);

  // ── Aparate (viewBox 32, stroke 1.8) — design/iconita/aparate/*.svg, IconiteAparate.dc.html ──
  // Câte una pe tip de aparat (EquipmentType.icon); corespondența în design/iconita/aparate/README.md.
  /// Presă piept (`presa_piept.svg`).
  static const chestPress = AppIconData([
    IconPath('M4 28h24'),
    IconRect(7, 5, 3.5, 15, 1.75),
    IconPath('M7 21h9M12 21v7M10.5 11H21M21 7.5v7'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Presă umeri (`presa_umeri.svg`).
  static const shoulderPress = AppIconData([
    IconPath('M4 28h24'),
    IconRect(8, 9, 3.5, 12, 1.75),
    IconPath('M8 22h9M12.5 22v6M11.5 10H17V4.5M14 4.5h6'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Aparat tras la piept (`aparat_tras_piept.svg`).
  static const latPulldown = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M7 28V4h15M20 4v8M13 12h14M10 23h8M14 23v5M11 18.5h6'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Aparat ramat (`aparat_ramat.svg`).
  static const seatedRow = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M5 22h9M9.5 22v6M24 5v23'),
    IconRect(18, 10, 3.5, 10, 1.75),
    IconPath('M11 14h7'),
    IconCircle(10, 14, 1.6),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Scripete cu cablu (`scripete_cablu.svg`).
  static const cableStation = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M7 28V4h18v24M7 8l5 9M25 8l-5 9'),
    IconCircle(12.5, 18, 1.6),
    IconCircle(19.5, 18, 1.6),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Presă picioare (`presa_picioare.svg`).
  static const legPress = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M6 27l4-9M10 18h4M11 24L23 9M19.5 5.5l7 7'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Aparat extensii picioare (`aparat_extensii_picioare.svg`).
  static const legExtension = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M8 7v13M8 20h11M12 20v8M19 20l4 4'),
    IconCircle(24.5, 25.5, 2),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Aparat flexii picioare (`aparat_flexii_picioare.svg`).
  static const legCurl = AppIconData([
    IconPath('M4 28h24'),
    IconRect(4, 16, 19, 3.5, 1.75),
    IconPath('M8 19.5V28M19 19.5V28M23 17.5V11'),
    IconCircle(25, 9, 2.4),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bancă reglabilă (`banca_reglabila.svg`).
  static const adjustableBench = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M5 20h11M16 20l7-11M9 20v8M19 20v8M19 15.5l2.5 1.5'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bancă plată (`banca_plata.svg`).
  static const flatBench = AppIconData([
    IconPath('M4 28h24'),
    IconRect(5, 14, 22, 4, 2),
    IconPath('M9 18v10M23 18v10'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Gantere (`gantere.svg`).
  static const dumbbells = AppIconData([
    IconPath('M11 16h10'),
    IconRect(6.5, 10.5, 4.5, 11, 1.5),
    IconRect(21, 10.5, 4.5, 11, 1.5),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Gantere reglabile (`gantere_reglabile.svg`).
  static const adjustableDumbbells = AppIconData([
    IconPath('M12.5 16h7'),
    IconRect(9.5, 10, 3, 12, 1),
    IconRect(6.5, 11.5, 3, 9, 1),
    IconRect(3.5, 13, 3, 6, 1),
    IconRect(19.5, 10, 3, 12, 1),
    IconRect(22.5, 11.5, 3, 9, 1),
    IconRect(25.5, 13, 3, 6, 1),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bară dreaptă (`bara_dreapta.svg`).
  static const straightBar = AppIconData([
    IconPath('M3 16h26M10 13v6M22 13v6'),
    IconRect(6, 9.5, 3.5, 13, 1.2),
    IconRect(22.5, 9.5, 3.5, 13, 1.2),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bară EZ (`bara_ez.svg`).
  static const ezBar = AppIconData([
    IconPath('M3 16h8c1.6 0 1.6-3.5 3.2-3.5S15.8 19.5 17.6 19.5s1.8-3.5 3.4-3.5H29'),
    IconRect(5, 10.5, 3, 11, 1.2),
    IconRect(24, 10.5, 3, 11, 1.2),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Rack cu bară de tracțiuni (`rack_tractiuni.svg`).
  static const powerRack = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M9 28V6M23 28V6M6 6h20M9 19h4M23 19h-4M9 12h2.5M23 12h-2.5'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Scripete de perete (`scripete_perete.svg`).
  static const wallCable = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M7 4v24M7 6h6M7 26h6M16 6.5v19'),
    IconCircle(16, 6.5, 2),
    IconCircle(16, 25.5, 2),
    IconRect(9.5, 12, 3.5, 6, 1),
    IconPath('M18 6.5l6 4M18 25.5l6-4'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bancă romană 45° (`banca_romana_45.svg`).
  static const romanChair = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M7 28l14-16M20 28V17'),
    IconRotated(-45, 22.5, 8.75, IconRect(18.5, 7, 8, 3.5, 1.75)),
    IconCircle(11, 21, 2),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Atașament picioare la bancă (`atasament_picioare.svg`).
  static const benchLegAttachment = AppIconData([
    IconPath('M4 28h24'),
    IconRect(3, 12, 17, 3.5, 1.75),
    IconPath('M7 15.5V28M20 14v9'),
    IconCircle(20, 25, 2.2),
    IconCircle(20, 10, 2.2),
    IconPath('M22.5 18h4'),
    IconRect(24, 15, 2.5, 6, 1),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Roată pentru abdomen (`roata_abdomen.svg`).
  static const abWheel = AppIconData([
    IconCircle(16, 16, 7),
    IconCircle(16, 16, 2),
    IconPath('M3.5 16h5.5M23 16h5.5'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Benzi elastice (`benzi_elastice.svg`).
  static const resistanceBands = AppIconData([
    IconRect(10, 4, 12, 24, 6),
    IconPath('M13.5 8.5c2 2.5 2 12.5 0 15M18.5 8.5c-2 2.5-2 12.5 0 15'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bicicletă (`bicicleta.svg`).
  static const bike = AppIconData([
    IconPath('M4 28h24'),
    IconCircle(21.5, 21, 4.5),
    IconPath('M21.5 21L14 11.5M9.5 11h7M13.5 11l-2 17M21.5 21l1-12.5M19.5 8h6'),
  ], viewBox: 32, strokeWidth: 1.8);

  static const treadmill = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M3 24.5h19.5l3 2.5'),
    IconPath('M22 24.5L19.5 7M16.5 7h6.5M20.2 12.5H14'),
    IconCircle(5.5, 24.5, 1.4),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bancă cu suport pentru împins (`banca_impins.svg`).
  static const benchPressStation = AppIconData([
    IconPath('M4 28h24'),
    IconPath('M6.5 28V9M25.5 28V9M3 9.5h26'),
    IconRect(1.5, 6.5, 2.5, 6, 1),
    IconRect(28, 6.5, 2.5, 6, 1),
    IconRect(9, 18, 14, 3.5, 1.75),
    IconPath('M12 21.5V28M20 21.5V28'),
  ], viewBox: 32, strokeWidth: 1.8);
  /// Bancă pentru abdomene (`banca_abdomene.svg`).
  static const sitUpBench = AppIconData([
    IconPath('M4 28h24'),
    IconStroke(3.6, IconPath('M5.5 25L22 14')),
    IconPath('M8 23.5V28M20 15.5V28'),
    IconCircle(25.5, 11, 2.2),
    IconCircle(23, 18.5, 2.2),
  ], viewBox: 32, strokeWidth: 1.8);
}
