import 'package:flutter/material.dart';

/// Same colours as the website.
class AC {
  static const malam = Color(0xFF14163A);
  static const malam2 = Color(0xFF1C1F4D);
  static const malam3 = Color(0xFF2A2E70);
  static const garis = Color(0xFF30357A);
  static const teks = Color(0xFFEDEFFF);
  static const redup = Color(0xFFA7ACDB);
  static const es = Color(0xFF74E6F5);
  static const esTerang = Color(0xFFA6F1FA);
  static const ungu = Color(0xFFA98BFF);
  static const mawar = Color(0xFFFF9ACB);
  static const hijau = Color(0xFF7CF0A9);

  static const prism = LinearGradient(colors: [es, ungu, mawar]);

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: malam,
      colorScheme: const ColorScheme.dark(
        primary: es,
        secondary: mawar,
        surface: malam2,
        onSurface: teks,
        onPrimary: malam,
        outline: garis,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: teks, displayColor: teks),
      dividerColor: garis,
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: malam,
        hintStyle: const TextStyle(color: redup),
        prefixIconColor: redup,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: garis)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: garis)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: es)),
      ),
    );
  }
}

/// Cut corners, like the buttons on the website.
class ChamferBorder extends OutlinedBorder {
  final double cut;
  const ChamferBorder([this.cut = 10, BorderSide side = BorderSide.none])
      : super(side: side);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  Path _path(Rect r) => Path()
    ..moveTo(r.left + cut, r.top)
    ..lineTo(r.right, r.top)
    ..lineTo(r.right, r.bottom - cut)
    ..lineTo(r.right - cut, r.bottom)
    ..lineTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + cut)
    ..close();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width));
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_path(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ChamferBorder scale(double t) => ChamferBorder(cut * t, side.scale(t));
  @override
  ChamferBorder copyWith({BorderSide? side}) =>
      ChamferBorder(cut, side ?? this.side);
}

/// Two hues from the game slug, so every cover looks different.
List<Color> coverColors(String slug) {
  var h = 0;
  for (final c in slug.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final a = (h % 360).toDouble();
  final b = (a + 70) % 360;
  return [
    HSLColor.fromAHSL(1, a, 0.55, 0.42).toColor(),
    HSLColor.fromAHSL(1, b, 0.6, 0.28).toColor(),
  ];
}
