import 'package:flutter/widgets.dart';

import 'fields.dart';

/// Zbiera pola widoczne na ekranie, żeby jeden przycisk uzupełnił je wszystkie.
class FillScope extends StatefulWidget {
  const FillScope({required this.builder, super.key});

  /// Rysuje ekran. Dostaje pola, które na nim teraz są.
  final Widget Function(BuildContext context, List<MockField> fields) builder;

  static FillScopeState? maybeOf(BuildContext context) => context.findAncestorStateOfType<FillScopeState>();

  @override
  State<FillScope> createState() => FillScopeState();
}

class FillScopeState extends State<FillScope> {
  final Map<String, MockField> _fields = {};
  bool _isRefreshPlanned = false;

  void add(MockField field) {
    if (!_fields.containsKey(field.name)) {
      _refreshLater();
    }
    _fields[field.name] = field;
  }

  void remove(String name) {
    _fields.remove(name);
    _refreshLater();
  }

  /// Pola zgłaszają się w trakcie rysowania, więc przycisk może się pojawić dopiero w następnej klatce.
  void _refreshLater() {
    if (_isRefreshPlanned) {
      return;
    }
    _isRefreshPlanned = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isRefreshPlanned = false;
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, [..._fields.values]);
}
