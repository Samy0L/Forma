/// Fundalurile avatarelor, din paleta aplicației (Avatar.dc.html).
enum AvatarBackground {
  lime,
  ink,
  violet,
  blue,
  coral,
  grey,
  pink;

  bool get isDark => this == ink;
}

/// Forma părului siluetei (independentă de sex).
enum HairStyle { short, long, bun, curly, sidePart, none }

/// Un avatar din setul predefinit: siluetă sau inițiale.
class AvatarChoice {
  const AvatarChoice.silhouette(this.id, this.background, HairStyle this.hair) : initials = false;
  const AvatarChoice.initials(this.id, this.background) : initials = true, hair = null;

  /// Ca pe server (`silhouette-1` … `initials-3`).
  final String id;
  final AvatarBackground background;
  final bool initials;
  final HairStyle? hair;
}

/// Cele 12 avatare, în ordinea din design: 9 siluete, apoi 3 cu inițiale.
abstract final class Avatars {
  static const List<AvatarChoice> all = [
    AvatarChoice.silhouette('silhouette-1', AvatarBackground.lime, HairStyle.short),
    AvatarChoice.silhouette('silhouette-2', AvatarBackground.ink, HairStyle.long),
    AvatarChoice.silhouette('silhouette-3', AvatarBackground.violet, HairStyle.bun),
    AvatarChoice.silhouette('silhouette-4', AvatarBackground.blue, HairStyle.curly),
    AvatarChoice.silhouette('silhouette-5', AvatarBackground.coral, HairStyle.sidePart),
    AvatarChoice.silhouette('silhouette-6', AvatarBackground.grey, HairStyle.none),
    AvatarChoice.silhouette('silhouette-7', AvatarBackground.ink, HairStyle.short),
    AvatarChoice.silhouette('silhouette-8', AvatarBackground.lime, HairStyle.long),
    AvatarChoice.silhouette('silhouette-9', AvatarBackground.pink, HairStyle.curly),
    AvatarChoice.initials('initials-1', AvatarBackground.lime),
    AvatarChoice.initials('initials-2', AvatarBackground.ink),
    AvatarChoice.initials('initials-3', AvatarBackground.violet),
  ];

  /// Avatarul implicit al unui cont nou (ca pe server).
  static const String defaultId = 'initials-1';

  /// Fără cont: silueta fără păr, pe gri.
  static const String guestId = 'silhouette-6';

  /// Un id necunoscut (ex. dintr-o versiune mai nouă) devine avatarul implicit.
  static AvatarChoice byId(String id) =>
      all.firstWhere((a) => a.id == id, orElse: () => all.firstWhere((a) => a.id == defaultId));

  /// „AP” pentru Andrei Popescu, „A” fără nume de familie.
  static String initialsOf(String firstName, String? lastName) {
    String first(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first).toUpperCase();
    }

    return '${first(firstName)}${first(lastName ?? '')}';
  }
}
