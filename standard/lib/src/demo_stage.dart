import 'dart:async';

import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'components/fields.dart';
import 'frame.dart';
import 'page_hero.dart';
import 'session/demo.dart';
import 'session/demo_act.dart';
import 'session/mock_person.dart';
import 'session/mock_session.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Scena dema: przedstawia osobę, a potem palec wykonuje jej ruchy na prawdziwych ekranach.
/// Każdy krok ma własną scenę (klucz), więc zatrzymanie i przeskoczenie kroku urywa wszystko, co było w toku.
class DemoStage extends StatefulWidget {
  const DemoStage(this.run, {required this.layout, super.key});

  final DemoRun run;
  final FrameLayout layout;

  static const introTime = Duration(milliseconds: 2200);
  static const readingTime = Duration(milliseconds: 2200);
  static const resultTime = Duration(milliseconds: 2600);

  /// Najdłużej, ile może trwać ten krok.
  static Duration timeOf(DemoRun run, MockSession session) =>
      run.step.acts(session).fold(introTime + readingTime + resultTime, (sum, act) => sum + act.duration);

  @override
  State<DemoStage> createState() => _DemoStageState();
}

class _DemoStageState extends State<DemoStage> {
  final _stageKey = GlobalKey();
  Timer? _pause;

  late bool _hasIntro = run.isPlaying && run.hasNewPerson;
  Offset? _finger;
  bool _isPressing = false;

  static const _moveTime = Duration(milliseconds: 750);
  static const _pressTime = Duration(milliseconds: 300);
  static const _quickTime = Duration(milliseconds: 350);

  /// Po naciśnięciu, żeby zdążyć zobaczyć, co się zmieniło.
  static const _lookTime = Duration(milliseconds: 1200);

  DemoRun get run => widget.run;
  MockSession get _session => MockScope.of(context);

  @override
  void initState() {
    super.initState();
    if (run.isPlaying) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(DemoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!run.isPlaying) {
      _stop();
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  void _stop() {
    _pause?.cancel();
    _hasIntro = false;
    _finger = null;
    _isPressing = false;
  }

  /// Po zatrzymaniu nigdy się nie kończy, więc dalsze ruchy już się nie wykonają.
  Future<void> _wait(Duration duration) {
    final isOver = Completer<void>();
    _pause = Timer(duration, isOver.complete);
    return isOver.future;
  }

  Future<void> _play() async {
    if (!mounted) {
      return;
    }
    final acts = run.step.acts(_session);

    if (_hasIntro) {
      await _wait(DemoStage.introTime);
      setState(() => _hasIntro = false);
    }
    await _wait(DemoStage.readingTime);
    if (acts.isNotEmpty) {
      await _bringFinger();
    }

    for (final act in acts) {
      switch (act) {
        case DemoTap():
          await _tap(act);
        case DemoType():
          await _type(act);
      }
    }

    final hasShownResult = acts.isNotEmpty && acts.last is DemoTap && (acts.last as DemoTap).opensNextStep;
    if (!hasShownResult) {
      setState(() => _finger = null);
      await _wait(DemoStage.resultTime);
    }
    if (mounted && !run.isLast) {
      _session.boards!.showDemoStep(run.index + 1, isPlaying: true);
    }
  }

  /// Palec wchodzi od dołu ekranu, żeby było widać, skąd się bierze.
  Future<void> _bringFinger() async {
    final stage = _stageKey.currentContext!.size!;
    setState(() => _finger = stage.bottomCenter(Offset.zero));
    await _wait(const Duration(milliseconds: 40));
  }

  Future<void> _tap(DemoTap act) async {
    final target = _findPressable(act.label);
    assert(target != null, 'Demo nie znajduje przycisku „${act.label}”');
    if (target == null) {
      return;
    }
    await _moveTo(target.context);

    target.showDown(true);
    setState(() => _isPressing = true);
    await _wait(_pressTime);
    if (!target.mounted) {
      return;
    }

    target.showDown(false);
    setState(() => _isPressing = false);
    if (act.opensNextStep) {
      await _wait(_pressTime);
      return;
    }
    target.press();
    await _wait(act.isQuick ? _quickTime : _lookTime);
  }

  Future<void> _type(DemoType act) async {
    final field = _findField(act.label);
    assert(field != null, 'Demo nie znajduje pola „${act.label}”');
    if (field == null) {
      return;
    }
    final name = (field.widget as MockField).name;
    await _moveTo(field);

    for (var length = 1; length <= act.text.length; length += 1) {
      _session.run(() => _session.draft[name] = act.text.substring(0, length));
      await _wait(DemoType.letterTime);
    }
    await _wait(_quickTime);
  }

  /// Przewija ekran, żeby było widać cel, i przesuwa nad niego palec.
  Future<void> _moveTo(BuildContext target) async {
    unawaited(Scrollable.ensureVisible(target, alignment: 0.5, duration: _pressTime));
    await _wait(_pressTime + const Duration(milliseconds: 40));
    if (!target.mounted) {
      return;
    }

    final box = target.findRenderObject()! as RenderBox;
    final stage = _stageKey.currentContext!.findRenderObject();
    // Obok środka, żeby palec nie zasłaniał napisu.
    final touched = Offset(box.size.width * 0.74, box.size.height * 0.62);
    setState(() => _finger = box.localToGlobal(touched, ancestor: stage));
    await _wait(_moveTime);
  }

  /// Dokładny napis wygrywa z podobnym, a otwarty ekran z listą obok niego.
  PressableState? _findPressable(String wanted) {
    final label = _withPlainSpaces(wanted);
    final found = <({PressableState state, bool isExact, bool isInList})>[];
    _visitStage((element) {
      if (element case StatefulElement(state: final PressableState state) when state.widget.onPressed != null) {
        final texts = _textsIn(element);
        final isExact = texts.contains(label);
        if (isExact || texts.any((text) => text.startsWith(label))) {
          found.add((state: state, isExact: isExact, isInList: ListPane.contains(element)));
        }
      }
    });

    final exact = found.where((one) => one.isExact);
    final best = exact.isNotEmpty ? exact : found;
    return (best.where((one) => !one.isInList).firstOrNull ?? best.firstOrNull)?.state;
  }

  Element? _findField(String label) {
    Element? found;
    _visitStage((element) {
      final widget = element.widget;
      if (found == null && widget is MockField && widget.label == label) {
        found = element;
      }
    });
    return found;
  }

  void _visitStage(void Function(Element element) onElement) {
    void visit(Element element) {
      onElement(element);
      element.visitChildElements(visit);
    }

    _stageKey.currentContext!.visitChildElements(visit);
  }

  /// Na ekranach są twarde spacje, a scenariusz nie musi o nich pamiętać.
  String _withPlainSpaces(String text) => text.replaceAll('\u00a0', ' ');

  List<String> _textsIn(Element element) {
    final texts = <String>[];
    void visit(Element child) {
      if (child.widget case RichText(:final text)) {
        texts.add(_withPlainSpaces(text.toPlainText()));
      }
      child.visitChildElements(visit);
    }

    element.visitChildElements(visit);
    return texts;
  }

  @override
  Widget build(BuildContext context) {
    final person = _session.person;
    final showsPhone = run.step.isOnPhone && widget.layout != FrameLayout.phone;

    return Listener(
      // Kto dotknie ekranu, przejmuje sterowanie.
      onPointerDown: (_) {
        if (run.isPlaying) {
          _session.boards!.pauseDemo();
        }
      },
      child: Stack(
        key: _stageKey,
        fit: StackFit.expand,
        children: [
          if (showsPhone)
            _PhoneScene(person, hasCaption: widget.layout == FrameLayout.desktop)
          else
            MockScreens(layout: widget.layout),
          if (_finger case final finger?) _Finger(finger, isPressing: _isPressing, moveTime: _moveTime),
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _hasIntro ? 1 : 0,
              duration: const Duration(milliseconds: 350),
              child: _Intro(person, title: run.step.title, isRunning: _hasIntro),
            ),
          ),
        ],
      ),
    );
  }
}

/// Palec, który pokazuje, co osoba naciska.
class _Finger extends StatelessWidget {
  const _Finger(this.place, {required this.isPressing, required this.moveTime});

  final Offset place;
  final bool isPressing;
  final Duration moveTime;

  static const _size = 64.0;

  @override
  Widget build(BuildContext context) => AnimatedPositioned(
    left: place.dx - _size / 2,
    top: place.dy - _size / 2,
    width: _size,
    height: _size,
    duration: moveTime,
    curve: Curves.easeInOutCubic,
    child: IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: isPressing ? _size : 30,
            height: isPressing ? _size : 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Palette.barMark.withValues(alpha: isPressing ? 0.45 : 0),
            ),
          ),
          AnimatedScale(
            scale: isPressing ? 0.8 : 1,
            duration: const Duration(milliseconds: 160),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Palette.barMark,
                border: Border.all(color: Palette.paperInk, width: 3),
                boxShadow: const [BoxShadow(color: Color(0x55241f33), blurRadius: 14, offset: Offset(0, 6))],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Zapowiedź: czyimi oczami patrzymy od teraz.
class _Intro extends StatelessWidget {
  const _Intro(this.person, {required this.title, required this.isRunning});

  final MockPerson person;
  final String title;
  final bool isRunning;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: sunDecoration(context.palette.sun, context.palette.sunLight),
    child: Center(
      child: AnimatedScale(
        scale: isRunning ? 1 : 1.06,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Portrait(person, size: 104),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: headFont(34, color: context.palette.ink, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Portrait extends StatelessWidget {
  const _Portrait(this.person, {required this.size});

  final MockPerson person;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: context.palette.card, shape: BoxShape.circle, boxShadow: context.palette.lift),
        child: Text(person.name()[0], style: headFont(size * 0.46, color: context.palette.ink)),
      ),
      Text(
        '${person.name()}, ${person.role}',
        textAlign: TextAlign.center,
        style: bodyFont(20, weight: FontWeight.w600, color: context.palette.ink),
      ),
    ],
  );
}

/// Telefon osoby na dużym ekranie. Pokazuje te same ekrany w układzie telefonu.
class _PhoneScene extends StatelessWidget {
  const _PhoneScene(this.person, {required this.hasCaption});

  final MockPerson person;
  final bool hasCaption;

  static const _screen = Size(390, 720);
  static const _bezel = 12.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: sunDecoration(context.palette.sun, context.palette.sunLight),
    child: Row(
      children: [
        if (hasCaption) Expanded(child: Center(child: _Portrait(person, size: 120))),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FittedBox(fit: BoxFit.scaleDown, child: _phone(context)),
          ),
        ),
        if (hasCaption) const Spacer(),
      ],
    ),
  );

  Widget _phone(BuildContext context) => Container(
    padding: const EdgeInsets.all(_bezel),
    decoration: BoxDecoration(
      color: Palette.paperInk,
      borderRadius: BorderRadius.circular(48),
      boxShadow: const [BoxShadow(color: Color(0x44241f33), blurRadius: 40, offset: Offset(0, 18))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(48 - _bezel),
      child: SizedBox.fromSize(
        size: _screen,
        child: ColoredBox(
          color: context.palette.background,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: _screen, padding: EdgeInsets.zero),
            child: const MockScreens(layout: FrameLayout.phone),
          ),
        ),
      ),
    ),
  );
}
