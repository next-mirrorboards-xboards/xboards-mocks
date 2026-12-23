import 'dart:async';

import 'package:flutter/widgets.dart';

import 'session/mock_session.dart';

/// Gdy ktoś na coś czeka, co chwilę przesuwa czas makiety o jeden krok.
class SessionClock extends StatefulWidget {
  const SessionClock({required this.session, required this.child, super.key});

  final MockSession session;
  final Widget child;

  static const step = Duration(seconds: 3);

  @override
  State<SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<SessionClock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(SessionClock.step, (_) => _tick());
  }

  void _tick() {
    final session = widget.session;
    if (session.isTimeMoving) {
      session.run(session.passTime);
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
