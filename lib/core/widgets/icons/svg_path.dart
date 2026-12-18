import 'dart:ui';

/// Parser minimal pentru atributul `d` al unui `<path>` SVG.
///
/// Acoperă comenzile folosite în design (M L H V C S Q T A Z, absolute și relative),
/// ca iconițele să fie desenate exact din path-urile din `.dc.html`, fără alt pachet.
Path parseSvgPath(String data) => _SvgPathParser(data).parse();

class _SvgPathParser {
  _SvgPathParser(this._src);

  final String _src;
  int _i = 0;

  final Path _path = Path();
  double _x = 0, _y = 0; // punctul curent
  double _startX = 0, _startY = 0; // începutul subpath-ului
  double? _ctrlX, _ctrlY; // ultimul punct de control (pentru S/T)
  String _lastCommand = '';

  Path parse() {
    while (true) {
      _skipSeparators();
      if (_i >= _src.length) break;
      final ch = _src[_i];
      if (_isCommand(ch)) {
        _i++;
        _run(ch);
      } else {
        throw FormatException('Comandă SVG lipsă la poziția $_i', _src, _i);
      }
    }
    return _path;
  }

  void _run(String cmd) {
    final rel = cmd == cmd.toLowerCase() && cmd != 'Z' && cmd != 'z';
    switch (cmd.toUpperCase()) {
      case 'M':
        var first = true;
        while (_hasNumber()) {
          final x = _num() + (rel ? _x : 0);
          final y = _num() + (rel ? _y : 0);
          if (first) {
            _path.moveTo(x, y);
            _startX = x;
            _startY = y;
            first = false;
          } else {
            _path.lineTo(x, y);
          }
          _setPoint(x, y);
        }
      case 'L':
        while (_hasNumber()) {
          final x = _num() + (rel ? _x : 0);
          final y = _num() + (rel ? _y : 0);
          _path.lineTo(x, y);
          _setPoint(x, y);
        }
      case 'H':
        while (_hasNumber()) {
          final x = _num() + (rel ? _x : 0);
          _path.lineTo(x, _y);
          _setPoint(x, _y);
        }
      case 'V':
        while (_hasNumber()) {
          final y = _num() + (rel ? _y : 0);
          _path.lineTo(_x, y);
          _setPoint(_x, y);
        }
      case 'C':
        while (_hasNumber()) {
          final x1 = _num() + (rel ? _x : 0), y1 = _num() + (rel ? _y : 0);
          final x2 = _num() + (rel ? _x : 0), y2 = _num() + (rel ? _y : 0);
          final x = _num() + (rel ? _x : 0), y = _num() + (rel ? _y : 0);
          _path.cubicTo(x1, y1, x2, y2, x, y);
          _setPoint(x, y, cx: x2, cy: y2);
        }
      case 'S':
        while (_hasNumber()) {
          final reflect = _lastCommand == 'C' || _lastCommand == 'S';
          final x1 = reflect ? 2 * _x - _ctrlX! : _x;
          final y1 = reflect ? 2 * _y - _ctrlY! : _y;
          final x2 = _num() + (rel ? _x : 0), y2 = _num() + (rel ? _y : 0);
          final x = _num() + (rel ? _x : 0), y = _num() + (rel ? _y : 0);
          _path.cubicTo(x1, y1, x2, y2, x, y);
          _setPoint(x, y, cx: x2, cy: y2);
          _lastCommand = 'S';
        }
      case 'Q':
        while (_hasNumber()) {
          final x1 = _num() + (rel ? _x : 0), y1 = _num() + (rel ? _y : 0);
          final x = _num() + (rel ? _x : 0), y = _num() + (rel ? _y : 0);
          _path.quadraticBezierTo(x1, y1, x, y);
          _setPoint(x, y, cx: x1, cy: y1);
        }
      case 'T':
        while (_hasNumber()) {
          final reflect = _lastCommand == 'Q' || _lastCommand == 'T';
          final x1 = reflect ? 2 * _x - _ctrlX! : _x;
          final y1 = reflect ? 2 * _y - _ctrlY! : _y;
          final x = _num() + (rel ? _x : 0), y = _num() + (rel ? _y : 0);
          _path.quadraticBezierTo(x1, y1, x, y);
          _setPoint(x, y, cx: x1, cy: y1);
          _lastCommand = 'T';
        }
      case 'A':
        while (_hasNumber()) {
          final rx = _num(), ry = _num(), rotation = _num();
          final largeArc = _flag(), sweep = _flag();
          final x = _num() + (rel ? _x : 0), y = _num() + (rel ? _y : 0);
          _path.arcToPoint(
            Offset(x, y),
            radius: Radius.elliptical(rx.abs(), ry.abs()),
            rotation: rotation,
            largeArc: largeArc,
            clockwise: sweep,
          );
          _setPoint(x, y);
        }
      case 'Z':
        _path.close();
        _setPoint(_startX, _startY);
    }
    if (cmd.toUpperCase() != 'S' && cmd.toUpperCase() != 'T') {
      _lastCommand = cmd.toUpperCase();
    }
  }

  void _setPoint(double x, double y, {double? cx, double? cy}) {
    _x = x;
    _y = y;
    _ctrlX = cx;
    _ctrlY = cy;
  }

  static bool _isCommand(String ch) => 'MmLlHhVvCcSsQqTtAaZz'.contains(ch);

  static bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

  void _skipSeparators() {
    while (_i < _src.length) {
      final c = _src[_i];
      if (c == ' ' || c == ',' || c == '\n' || c == '\t' || c == '\r') {
        _i++;
      } else {
        break;
      }
    }
  }

  bool _hasNumber() {
    _skipSeparators();
    if (_i >= _src.length) return false;
    final c = _src.codeUnitAt(_i);
    return _isDigit(c) || c == 0x2D /* - */ || c == 0x2B /* + */ || c == 0x2E /* . */;
  }

  double _num() {
    _skipSeparators();
    final start = _i;
    if (_i < _src.length && (_src[_i] == '-' || _src[_i] == '+')) _i++;
    var seenDot = false;
    var seenExp = false;
    while (_i < _src.length) {
      final c = _src.codeUnitAt(_i);
      if (_isDigit(c)) {
        _i++;
      } else if (c == 0x2E && !seenDot && !seenExp) {
        seenDot = true;
        _i++;
      } else if ((c == 0x65 || c == 0x45) && !seenExp) {
        seenExp = true;
        _i++;
        if (_i < _src.length && (_src[_i] == '-' || _src[_i] == '+')) _i++;
      } else {
        break;
      }
    }
    if (start == _i) throw FormatException('Număr așteptat la poziția $_i', _src, _i);
    return double.parse(_src.substring(start, _i));
  }

  /// Flag-urile arcului pot fi lipite de numărul următor („0 0 1-10 0”).
  bool _flag() {
    _skipSeparators();
    final c = _src[_i];
    _i++;
    if (c != '0' && c != '1') {
      throw FormatException('Flag de arc invalid la poziția ${_i - 1}', _src, _i - 1);
    }
    return c == '1';
  }
}
