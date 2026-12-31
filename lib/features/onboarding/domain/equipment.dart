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

  /// Rack (half rack) cu bară de tracțiuni sus și brațe de siguranță.
  powerRack,

  /// Scripete fixat pe perete, cu cablu sus și jos (discuri pe tijă).
  wallCable,

  /// Bancă romană la 45° (hiperextensii).
  romanChair,

  /// Atașamentul pentru picioare la bancă: extensii și flexii (discuri pe tijă).
  benchLegAttachment,
  abWheel,
  resistanceBands,

  /// Folosită doar la încălzire și la cardio-ul de recuperare, nu în exerciții.
  exerciseBike,

  /// Folosită doar la încălzire (mers alert), nu în exerciții.
  treadmill,

  /// Bancă plată cu suporturi fixe pentru bară, fără brațe de siguranță.
  benchPressStation,

  /// Bancă declinată cu role pentru picioare (abdomene, ridicări de genunchi).
  sitUpBench,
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

  /// Scripetele de sală sau cel de perete: amândouă au cablu sus și jos.
  static const Set<EquipmentType> cable = {EquipmentType.cableStation, EquipmentType.wallCable};
  static const Set<EquipmentType> rack = {EquipmentType.powerRack};

  /// Împinsul la piept cu bara: o bancă și un rack sau doar banca cu suport, care le are pe amândouă.
  /// Banca cu suport nu intră în [rack] (genuflexiunile cer brațe de siguranță) și nici în [anyBench]
  /// (cu stâlpii la capăt, pentru restul exercițiilor rămân băncile obișnuite).
  static const Set<EquipmentType> pressBench = {...anyBench, EquipmentType.benchPressStation};
  static const Set<EquipmentType> pressSupport = {...rack, EquipmentType.benchPressStation};
  static const Set<EquipmentType> sitUpBench = {EquipmentType.sitUpBench};
  static const Set<EquipmentType> ezBar = {EquipmentType.ezBar};
  static const Set<EquipmentType> romanChair = {EquipmentType.romanChair};
  static const Set<EquipmentType> legAttachment = {EquipmentType.benchLegAttachment};
  static const Set<EquipmentType> abWheel = {EquipmentType.abWheel};
  static const Set<EquipmentType> bands = {EquipmentType.resistanceBands};
}
