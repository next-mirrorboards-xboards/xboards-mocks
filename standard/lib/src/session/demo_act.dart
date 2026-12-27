/// Jeden ruch osoby w demie. Wykonuje go widoczny palec na prawdziwym ekranie.
sealed class DemoAct {
  const DemoAct();

  Duration get duration;
}

/// Naciska przycisk, kartę albo zakładkę z tym napisem.
class DemoTap extends DemoAct {
  const DemoTap(this.label, {this.isQuick = false, this.opensNextStep = false});

  final String label;

  /// Kolejny z serii takich samych ruchów, więc nie trzeba na niego długo patrzeć.
  final bool isQuick;

  /// Skutek pokazuje dopiero następny krok, na przykład na innej tablicy.
  final bool opensNextStep;

  @override
  Duration get duration => Duration(milliseconds: isQuick ? 1800 : 2600);
}

/// Wpisuje tekst w pole z tym podpisem, litera po literze.
class DemoType extends DemoAct {
  const DemoType(this.label, this.text);

  final String label;
  final String text;

  static const letterTime = Duration(milliseconds: 55);

  @override
  Duration get duration => const Duration(milliseconds: 1500) + letterTime * text.length;
}
