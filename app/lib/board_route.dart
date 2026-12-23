import 'package:flutter/widgets.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

/// Otwarta makieta jednej tablicy. „Zacznij od nowa” zakłada jej świeży przebieg.
class BoardRoute extends StatefulWidget {
  const BoardRoute(this.board, {super.key});

  final BoardMock board;

  @override
  State<BoardRoute> createState() => _BoardRouteState();
}

class _BoardRouteState extends State<BoardRoute> {
  late MockSession _session = widget.board.start();

  void _restart() {
    final personId = _session.person.id;
    setState(() => _session = widget.board.start()..switchTo(personId));
  }

  @override
  Widget build(BuildContext context) =>
      MockFrame(session: _session, onClose: () => Navigator.of(context).pop(), onRestart: _restart);
}
