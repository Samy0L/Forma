import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Un bundle din care nicio imagine nu se poate citi (rezerva cu iconiță).
class BrokenImagesBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      key.endsWith('.webp') ? throw FlutterError('lipsă: $key') : rootBundle.load(key);
}
