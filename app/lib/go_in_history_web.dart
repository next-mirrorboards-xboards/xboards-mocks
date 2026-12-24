import 'dart:js_interop';

@JS('history.go')
external void _go(int steps);

/// Zewnętrznej funkcji nie można przekazać jako wartości, dlatego ma tę osłonę.
void goInHistory(int steps) => _go(steps);
