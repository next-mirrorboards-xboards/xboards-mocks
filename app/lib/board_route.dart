import 'package:flutter/widgets.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

/// Otwarta makieta jednej tablicy. Gdy osoba przechodzi na inną tablicę, zmienia się też adres strony.
class BoardRoute extends StatefulWidget {
  const BoardRoute(this.boards, this.boardId, {super.key});

  final OpenBoards boards;
  final String boardId;

  @override
  State<BoardRoute> createState() => _BoardRouteState();
}

class _BoardRouteState extends State<BoardRoute> {
  @override
  void initState() {
    super.initState();
    widget.boards
      ..show(widget.boardId)
      ..addListener(_follow);
  }

  @override
  void dispose() {
    widget.boards.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final currentId = widget.boards.current.id;
    if (currentId == widget.boardId) {
      setState(() {});
      return;
    }
    Navigator.of(context).pushReplacementNamed('/$currentId');
  }

  @override
  Widget build(BuildContext context) => MockFrame(
    session: widget.boards.sessionOf(widget.boards.boardWith(widget.boardId)),
    onClose: () => Navigator.of(context).pop(),
    onRestart: widget.boards.restart,
  );
}
