/// Echipamentul: tipurile de aparate, profilurile (Sală/Acasă) și lista confirmată.
library;

/// Tipurile de echipament pe care le știe aplicația (recunoaștere + adăugare manuală).
enum EquipmentType {
  chestPressMachine,
  shoulderPressMachine,
  latPulldownMachine,
  seatedRowMachine,
  cableStation,
  legPressMachine,
  legExtensionMachine,
  legCurlMachine,
  adjustableBench,
  flatBench,
  dumbbells,
  adjustableDumbbells,
  barbell,
  ezBar,

  /// Folosită doar la încălzire („bicicletă + mobilitate”), nu în exerciții.
  exerciseBike,
}

/// Profilul de echipament activ. „+ Profil nou” e amânat; rămân doar Sală și Acasă.
enum EquipmentProfileKind { gym, home }

/// Un aparat din lista „Echipamentul tău”.
///
/// [alternatives] nu e gol când recunoașterea nu e sigură (ex. bară dreaptă sau EZ):
/// aparatul apare cu „Confirmă” și nu intră în plan până nu e confirmat.
class EquipmentItem {
  const EquipmentItem.confirmed(this.type) : alternatives = const [];

  /// [alternatives]: cel puțin două variante.
  const EquipmentItem.unsure(this.type, this.alternatives);

  /// Varianta cea mai probabilă.
  final EquipmentType type;

  /// Variantele între care alege utilizatorul la confirmare.
  final List<EquipmentType> alternatives;

  bool get isConfirmed => alternatives.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is EquipmentItem && other.type == type && _sameList(other.alternatives, alternatives);

  @override
  int get hashCode => Object.hash(type, Object.hashAll(alternatives));

  @override
  String toString() => isConfirmed ? 'EquipmentItem($type)' : 'EquipmentItem($type?, $alternatives)';
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Grupuri „oricare dintre”: un exercițiu cere un aparat din fiecare grup pe care îl folosește.
abstract final class EquipmentGroups {
  static const Set<EquipmentType> dumbbells = {
    EquipmentType.dumbbells,
    EquipmentType.adjustableDumbbells,
  };
  static const Set<EquipmentType> anyBench = {EquipmentType.adjustableBench, EquipmentType.flatBench};
  static const Set<EquipmentType> inclineBench = {EquipmentType.adjustableBench};
  static const Set<EquipmentType> anyBar = {EquipmentType.barbell, EquipmentType.ezBar};
  static const Set<EquipmentType> straightBar = {EquipmentType.barbell};
  static const Set<EquipmentType> cable = {EquipmentType.cableStation};
}
