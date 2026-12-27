import 'package:flutter/widgets.dart';

/// Kolory makiet: słoneczna żółć, niebieski do działania i spokojne tło. Wersja ciemna jest fioletowa.
/// Aplikacja z własnym wyglądem podaje własny zestaw, a ekrany tablic zostają te same.
class Palette {
  const Palette({
    required this.sun,
    required this.sunDeep,
    required this.sunLight,
    required this.background,
    required this.card,
    required this.soft,
    required this.linen,
    required this.linenDeep,
    required this.ink,
    required this.muted,
    required this.line,
    required this.edge,
    required this.go,
    required this.goInk,
    required this.bad,
    required this.badSoft,
    required this.off,
    required this.current,
    required this.shade,
    required this.rim,
    required this.bar,
    required this.scene,
  });

  final Color sun;
  final Color sunDeep;

  /// Poświata w rogu żółtego tła.
  final Color sunLight;
  final Color background;
  final Color card;
  final Color soft;
  final Color linen;
  final Color linenDeep;
  final Color ink;
  final Color muted;
  final Color line;
  final Color edge;
  final Color go;
  final Color goInk;
  final Color bad;
  final Color badSoft;
  final Color off;

  /// Etap, który trwa.
  final Color current;
  final Color shade;
  final Color rim;

  /// Pasek makiety, który nie należy do aplikacji.
  final Color bar;

  /// Kolory używane tylko w rysunkach, według nazw z ich zapisu.
  final Map<String, String> scene;

  /// Każdy zestaw poza jasnym leży na ciemnym tle.
  bool get isDark => !identical(this, light);

  Color get info => Color.lerp(card, linen, 0.62)!;

  /// Kartę unosi cień, a nie obwódka. Obwódkę mają tylko pola, w które się pisze.
  List<BoxShadow> get lift => [
    BoxShadow(color: rim, spreadRadius: 1),
    BoxShadow(color: shade, blurRadius: 24, spreadRadius: -14, offset: const Offset(0, 12)),
  ];

  static const barInk = Color(0xfff5f2fc);
  static const barMark = Color(0xffffd45e);

  /// Kółka z inicjałem. Litera jest w nich zawsze ciemna.
  static const teamYellow = Color(0xffffd45e);
  static const teamBlue = Color(0xffbcd3ff);
  static const teamGreen = Color(0xffb9e3cb);
  static const newsDot = Color(0xffe5484d);

  /// Papier nie zmienia koloru z motywem.
  static const paper = Color(0xfffffdf5);
  static const paperInk = Color(0xff241f33);
  static const paperMuted = Color(0xff5a5369);
  static const paperGo = Color(0xff2447d8);
  static const paperNew = Color(0xffdfe9ff);
  static const paperBad = Color(0xffffe0da);
  static const paperBadInk = Color(0xff8f1d16);

  static const light = Palette(
    sun: Color(0xffffd45e),
    sunDeep: Color(0xfff5bd2e),
    sunLight: Color(0xffffe395),
    background: Color(0xfff7f6fb),
    card: Color(0xffffffff),
    soft: Color(0xfffff5d6),
    linen: Color(0xffcfe0ff),
    linenDeep: Color(0xff9fbef5),
    ink: Color(0xff241f33),
    muted: Color(0xff5a5369),
    line: Color(0xffeae7f1),
    edge: Color(0xff857d92),
    go: Color(0xff2447d8),
    goInk: Color(0xffffffff),
    bad: Color(0xffa8231b),
    badSoft: Color(0xffffe6e1),
    off: Color(0xffe9e5ee),
    current: Color(0xfff2b92e),
    shade: Color(0x33241f33),
    rim: Color(0x0d241f33),
    bar: Color(0xff241f33),
    scene: {
      'sun': '#ffd45e',
      'sun-deep': '#f5bd2e',
      'soft': '#fff5d6',
      'card': '#ffffff',
      'off': '#e9e5ee',
      'bad': '#a8231b',
      'background': '#f7f6fb',
      'edge': '#857d92',
      'sky': '#a8cdfb',
      'linen': '#cfe0ff',
      'linen-deep': '#9fbef5',
      'ink': '#241f33',
      'go': '#2447d8',
      'go-ink': '#ffffff',
      'glow': '#fff3c4',
      'beam': 'rgba(255,243,196,0.4)',
      'trim': '#fff3dc',
      'window': '#5579ab',
      'leaf': '#4e8f5b',
      'sheet': '#ffffff',
      'wood': '#b9743f',
      'wall-red': '#cf6f58',
      'wall-blue': '#8c9fd8',
      'wall-green': '#7fae9c',
      'roof-red': '#7a3b2e',
      'roof-blue': '#5a4a72',
    },
  );

  static const dark = Palette(
    sun: Color(0xff352c63),
    sunDeep: Color(0xff4a3f82),
    sunLight: Color(0xff54488e),
    background: Color(0xff141026),
    card: Color(0xff231d40),
    soft: Color(0xff2a2350),
    linen: Color(0xff33427d),
    linenDeep: Color(0xff5168b8),
    ink: Color(0xfff5f2fc),
    muted: Color(0xffc2bad6),
    line: Color(0xff3a325c),
    edge: Color(0xff8d84ab),
    go: Color(0xffb3c3ff),
    goInk: Color(0xff121a45),
    bad: Color(0xffffb7ac),
    badSoft: Color(0xff4d2434),
    off: Color(0xff37305a),
    current: Color(0xffffd45e),
    shade: Color(0x99000000),
    rim: Color(0x12ffffff),
    bar: Color(0xff0b0818),
    scene: {
      'sun': '#352c63',
      'sun-deep': '#4a3f82',
      'soft': '#2a2350',
      'card': '#231d40',
      'off': '#37305a',
      'bad': '#ffb7ac',
      'background': '#141026',
      'edge': '#8d84ab',
      'sky': '#221b4a',
      'linen': '#33427d',
      'linen-deep': '#5168b8',
      'ink': '#f5f2fc',
      'go': '#b3c3ff',
      'go-ink': '#121a45',
      'glow': '#ffe39a',
      'beam': 'rgba(255,227,154,0.1)',
      'trim': '#d8cfee',
      'window': '#2f3f78',
      'leaf': '#2e5f52',
      'sheet': '#dcd6ee',
      'wood': '#7a4d45',
      'wall-red': '#854250',
      'wall-blue': '#4b5799',
      'wall-green': '#3f6b68',
      'roof-red': '#3b1f35',
      'roof-blue': '#1d1638',
    },
  );
}
