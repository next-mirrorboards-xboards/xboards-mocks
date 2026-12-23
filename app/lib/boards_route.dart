import 'package:flutter/widgets.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

/// Pulpit albo otwarta tablica. Gdy osoba przechodzi gdzie indziej, zmienia się też adres strony.
class BoardsRoute extends StatefulWidget {
  const BoardsRoute(this.boards, this.address, {super.key});

  final OpenBoards boards;
  final String address;

  @override
  State<BoardsRoute> createState() => _BoardsRouteState();
}

class _BoardsRouteState extends State<BoardsRoute> {
  @override
  void initState() {
    super.initState();
    widget.boards
      ..showAddress(widget.address)
      ..addListener(_follow);
  }

  @override
  void dispose() {
    widget.boards.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final address = widget.boards.address;
    if (address == widget.address) {
      setState(() {});
      return;
    }
    Navigator.of(context).pushReplacementNamed(address);
  }

  @override
  Widget build(BuildContext context) => MockFrame(session: widget.boards.session, onRestart: widget.boards.restart);
}
