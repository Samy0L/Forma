import 'package:flutter/painting.dart';

/// Razele colțurilor din DESIGN.md §1 (valori din `.dc.html`).
abstract final class AppRadii {
  /// Badge-uri mici („MENTOR”, „CEA MAI APROPIATĂ”).
  static const double badge = 5;

  /// Tag-uri.
  static const double tag = 6;

  /// Eticheta detectării peste cameră („Presă piept la aparat · sigur 94%”).
  static const double tagLarge = 7;

  /// Bifa din Consimtaminte (24 px).
  static const double checkbox = 7;

  /// Elemente interioare: segment activ, butoanele stepper-ului, buton „Confirmă”.
  static const double inner = 9;

  /// Elemente interioare: iconiță în listă, zi de calendar.
  static const double innerLarge = 10;

  /// Butoane icon, input-uri, segmente, chip-uri de timp.
  static const double control = 12;

  /// Butoane primare, carduri de opțiuni.
  static const double button = 14;

  /// Carduri.
  static const double card = 16;

  /// Carduri mari (stepper Ghidat, calendar).
  static const double cardLarge = 18;

  /// Carduri hero, player.
  static const double hero = 20;

  /// Cardul „Azi”.
  static const double heroLarge = 22;

  /// Bottom sheet.
  static const double sheet = 28;

  /// Pastile.
  static const double pill = 999;

  static BorderRadius circular(double r) => BorderRadius.all(Radius.circular(r));
}
