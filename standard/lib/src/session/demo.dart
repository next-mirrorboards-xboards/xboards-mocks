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
    this.finish,
  });

  final String boardId;
  final String personId;
  final String title;

  /// Co tu widać i co się zaraz stanie.
  final String text;

  /// Otwiera ekran, o którym mówi ten krok.
  final void Function(MockSession session) show;

  /// To, co osoba robi na końcu kroku. Brak znaczy, że tylko patrzy.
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

  /// W menu są wtedy tylko osoby z opowieści, bo pozostałe nie mają w niej żadnych danych.
  bool isInStory(String boardId, String personId) =>
      demo.steps.any((step) => step.boardId == boardId && step.personId == personId);

  bool get isFirst => index == 0;
  bool get isLast => index == demo.steps.length - 1;
}
