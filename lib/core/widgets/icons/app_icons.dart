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

  // ── Aparate (viewBox 32, stroke 1.8) — Echipament.dc.html ──────────────────
  static const chestPress = AppIconData([
    IconPath('M6 4v24M6 28h20'),
    IconRect(20, 8, 4, 12, 2),
    IconPath('M12 22h10M6 12h8l6 2'),
  ], viewBox: 32, strokeWidth: 1.8);
  static const cableMachine = AppIconData([
    IconCircle(16, 6, 3),
    IconPath('M16 9v15M10 28h12M16 24l-5 4M16 24l5 4'),
  ], viewBox: 32, strokeWidth: 1.8);
  static const bench = AppIconData([
    IconPath('M4 23H28'),
    IconRect(7, 15, 18, 4, 1.5),
    IconPath('M10 19v4M22 19v4M20 15l4-7'),
  ], viewBox: 32, strokeWidth: 1.8);
  static const dumbbell = AppIconData([
    IconRect(3, 12, 4, 8, 1),
    IconRect(7, 10, 3, 12, 1),
    IconPath('M10 16h12'),
    IconRect(22, 10, 3, 12, 1),
    IconRect(25, 12, 4, 8, 1),
  ], viewBox: 32, strokeWidth: 1.8);
  static const legPress = AppIconData([
    IconPath('M4 26h24M8 26l6-12h8'),
    IconRect(20, 6, 5, 12, 1.5),
    IconPath('M8 20l10-4'),
  ], viewBox: 32, strokeWidth: 1.8);
  static const barbell = AppIconData([
    IconPath('M2 16h28'),
    IconRect(6, 9, 4, 14, 1),
    IconRect(22, 9, 4, 14, 1),
  ], viewBox: 32, strokeWidth: 1.8);

  // Cele 6 tipuri din Etapa 7 (nu sunt în design; aceeași grilă, linie și colțuri ca aparatele de mai sus).

  /// Rack cu bară de tracțiuni: doi stâlpi, bara de sus, bara cu discuri pe suporți.
  static const powerRack = AppIconData([
    IconPath('M4 4h24M8 4v24M24 4v24M5 28h6M21 28h6'),
    IconPath('M2 14h28'),
    IconRect(3, 10, 3, 8, 1),
    IconRect(26, 10, 3, 8, 1),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Scripete de perete: scripetele sus, discurile pe bolț de o parte, mânerul de cealaltă.
  static const wallCable = AppIconData([
    IconPath('M5 3v26'),
    IconCircle(11, 6, 2),
    IconPath('M9 6v10M13 6h9v14M19 20h6'),
    IconRect(8, 16, 6, 3, 1),
    IconRect(8, 20, 6, 3, 1),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Bancă romană 45°: cadrul înclinat, perna pentru șold, rolele pentru glezne.
  static const romanChair = AppIconData([
    IconPath('M4 27h24M7 27L21 13M21 13v14'),
    IconPath('M18 10l6 6 2-2-6-6z'),
    IconPath('M11 23l-2-2'),
    IconCircle(7, 19, 2),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Atașament pentru picioare la capătul băncii: brațul cu rola.
  static const benchLegAttachment = AppIconData([
    IconRect(3, 11, 16, 4, 1.5),
    IconPath('M6 15v12M16 15v12M3 27h25'),
    IconPath('M19 13h4v14M23 18l3 3'),
    IconCircle(28, 23, 2),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Roată pentru abdomen: roata pe podea, cu mânerele pe ax.
  static const abWheel = AppIconData([
    IconCircle(16, 17, 8),
    IconCircle(16, 17, 2),
    IconPath('M8 17h6M18 17h6M4 25h24'),
    IconRect(3, 15, 5, 4, 2),
    IconRect(24, 15, 5, 4, 2),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Benzi elastice: banda prinsă de bară, ca la tracțiunile asistate.
  static const resistanceBands = AppIconData([
    IconPath('M4 6h24'),
    IconPath('M13 6v17a3 3 0 0 0 6 0V6'),
  ], viewBox: 32, strokeWidth: 1.8);

  /// Bicicletă de încălzire (nu e în design; același stil ca aparatele).
  static const bike = AppIconData([
    IconPath('M6 28h20M10 28l3-10h8l1-8M12 10h6'),
    IconCircle(16, 18, 4),
    IconPath('M22 10h4'),
  ], viewBox: 32, strokeWidth: 1.8);
}
