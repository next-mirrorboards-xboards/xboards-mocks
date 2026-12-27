/// Ścieżka `x` jednego ekranu: czym się go czyta i jakie polecenie stoi za każdym przyciskiem na dole.
/// Ekran bez ścieżki pokazuje, czego w `x` jeszcze brakuje.
class XPath {
  const XPath(this.service, {required this.read, this.actions = const {}});

  /// Tożsamość usługi, na przykład `dobry-klucz/agencja`.
  final String service;

  /// Akcja odczytu, na przykład `offer show --sale okopowa --offer 21`.
  final String read;

  /// Akcje dostępne teraz, według napisu na przycisku.
  final Map<String, String> actions;

  String get readCommand => 'x call $service $read';
  String? commandOf(String label) => switch (actions[label]) {
    final action? => 'x call $service $action',
    null => null,
  };
}
