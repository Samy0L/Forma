import 'package:forma/features/account/data/locality_atlas_source.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/locality_atlas.dart';

/// Câteva localități reale din jurul Clujului (coordonatele din `assets/data/localities.tsv`), ca
/// testele de widget să nu încarce fișierul întreg.
class FakeLocalityAtlas implements LocalityAtlas {
  FakeLocalityAtlas([List<LocalityPoint>? points]) : _points = points ?? cluj;

  static LocalityPoint _point(int siruta, String name, String uat, UatKind kind, double lat, double lon) =>
      LocalityPoint(Locality(siruta: siruta, name: name, uatName: uat, uatKind: kind, countyName: 'Cluj'), lat, lon);

  static final List<LocalityPoint> cluj = [
    _point(54984, 'Cluj-Napoca', 'Cluj-Napoca', UatKind.municipality, 46.7800, 23.5594),
    _point(55268, 'Turda', 'Turda', UatKind.municipality, 46.5667, 23.7833),
    _point(55696, 'Apahida', 'Apahida', UatKind.commune, 46.8078, 23.7400),
    _point(55847, 'Baciu', 'Baciu', UatKind.commune, 46.7928, 23.5250),
    _point(56997, 'Chinteni', 'Chinteni', UatKind.commune, 46.8500, 23.5333),
    _point(57715, 'Florești', 'Florești', UatKind.commune, 46.7475, 23.4908),
    _point(57911, 'Gilău', 'Gilău', UatKind.commune, 46.7500, 23.3833),
  ];

  final List<LocalityPoint> _points;
  int loads = 0;

  @override
  Future<List<LocalityPoint>> points() async {
    loads++;
    return _points;
  }
}
