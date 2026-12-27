import 'package:material_ui/material_ui.dart' as material;
import 'package:flutter/widgets.dart';

import '../session/mock_session.dart';
import '../theme/mock_theme.dart';
import 'buttons.dart';
import 'fill_scope.dart';

/// Pole tekstowe. Treść trafia do [MockSession.draft] pod nazwą [name].
class MockField extends StatefulWidget {
  const MockField({
    required this.name,
    required this.label,
    this.example,
    this.lines = 1,
    this.isNumber = false,
    super.key,
  });

  final String name;
  final String label;

  /// Gotowa treść, żeby w makiecie nie trzeba było pisać.
  final String? example;
  final int lines;
  final bool isNumber;

  @override
  State<MockField> createState() => _MockFieldState();
}

class _MockFieldState extends State<MockField> {
  final _controller = TextEditingController();
  FillScopeState? _fillScope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fillScope = FillScope.maybeOf(context)?..add(widget);

    // Przykład wpisuje treść z zewnątrz, więc pole musi ją przejąć.
    final text = MockScope.of(context).draft[widget.name] as String? ?? '';
    if (_controller.text != text) {
      _controller.text = text;
    }
  }

  @override
  void dispose() {
    _fillScope?.remove(widget.name);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final session = MockScope.of(context);
    material.OutlineInputBorder border(Color color, double width) => material.OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: context.type.strong)),
        Semantics(
          label: widget.label,
          child: material.TextField(
            controller: _controller,
            onChanged: (text) => session.run(() => session.draft[widget.name] = text),
            minLines: widget.lines,
            maxLines: widget.lines,
            keyboardType: widget.isNumber ? TextInputType.number : null,
            style: context.type.body,
            cursorColor: palette.go,
            decoration: material.InputDecoration(
              filled: true,
              fillColor: palette.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              enabledBorder: border(palette.edge, 1),
              focusedBorder: border(palette.go, 2),
            ),
          ),
        ),
        // Tam, gdzie cały ekran uzupełnia jeden przycisk, pole nie ma własnego.
        if (widget.example case final example? when _fillScope == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: MockButton('Wstaw przykład', () => session.draft[widget.name] = example, kind: ButtonKind.second),
          ),
      ],
    );
  }
}
