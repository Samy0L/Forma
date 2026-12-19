import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lunile care au poze ale corpului, de la cea mai veche (subtitlul „Compară pozele” din Progres).
///
/// Deocamdată pozele de start stau doar în memorie, deci nu există nicio lună salvată;
/// stocarea criptată le aduce în pasul următor al Etapei 4.
final photoMonthsProvider = Provider<List<DateTime>>((ref) => const []);
