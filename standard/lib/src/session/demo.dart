import 'demo_act.dart';
import 'mock_session.dart';

/// Gotowa opowieść: ten sam proces widziany po kolei oczami różnych osób, także na różnych tablicach.
class Demo {
  const Demo({required this.title, required this.description, required this.steps});

  final String title;
  final String description;
  final List<DemoStep> steps;
}

/// Jedna chwila opowieści: kto patrzy, na co i co potem robi.
class DemoStep {
  const DemoStep({
    required this.boardId,
    required this.personId,
    required this.title,
    required this.text,
    required this.show,
    this.acts = _noActs,
    this.finish,
    this.isOnPhone = false,
  });

  static List<DemoAct> _noActs(MockSession session) => const [];

  final String boardId;
  final String personId;
  final String title;

  /// Co tu widać i co się zaraz stanie.
  final String text;

  /// Otwiera ekran, o którym mówi ten krok.
  final void Function(MockSession session) show;

  /// Ruchy, które widać w trakcie odtwarzania. Lista zależy od danych, na przykład od wolnych terminów.
  final List<DemoAct> Function(MockSession session) acts;

  /// Osoba patrzy na telefon, więc na dużym ekranie też widać telefon.
  final bool isOnPhone;

  /// Skutek całego kroku, na którym opiera się następny. Działa bez ekranu, więc krok można też przeskoczyć.
  /// Brak znaczy, że osoba tylko patrzy.
  final void Function(MockSession session)? finish;
}

/// Trwające demo.
class DemoRun {
  DemoRun(this.demo, {this.index = 0, this.isPlaying = false});

  final Demo demo;
  final int index;

  /// Czy kroki zmieniają się same.
  bool isPlaying;

  DemoStep get step => demo.steps[index];

  /// Od poprzedniego kroku zmieniła się osoba, więc trzeba ją przedstawić.
  bool get hasNewPerson {
    if (isFirst) {
      return true;
    }
    final before = demo.steps[index - 1];
    return before.personId != step.personId || before.boardId != step.boardId;
  }

  /// W menu są wtedy tylko osoby z opowieści, bo pozostałe nie mają w niej żadnych danych.
  bool isInStory(String boardId, String personId) =>
      demo.steps.any((step) => step.boardId == boardId && step.personId == personId);

  bool get isFirst => index == 0;
  bool get isLast => index == demo.steps.length - 1;
}
