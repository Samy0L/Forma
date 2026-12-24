import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment_search.dart';

void main() {
  test('fără diacritice și fără majuscule', () {
    expect(EquipmentSearch.fold('Bancă romană 45° ȘȚÎ şţ'), 'banca romana 45° sti st');
  });

  test('fiecare cuvânt trebuie să apară', () {
    const texts = ['Bancă romană 45°', 'Pentru hiperextensii'];
    expect(EquipmentSearch.matches('', texts), isTrue);
    expect(EquipmentSearch.matches('  ', texts), isTrue);
    expect(EquipmentSearch.matches('romana', texts), isTrue);
    expect(EquipmentSearch.matches('BANCĂ hiper', texts), isTrue);
    expect(EquipmentSearch.matches('banca scripete', texts), isFalse);
  });
}
