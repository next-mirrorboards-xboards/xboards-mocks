/// Przesuwa historię przeglądarki o podaną liczbę wpisów. Poza przeglądarką (w testach) nic nie robi.
library;

export 'go_in_history_elsewhere.dart' if (dart.library.js_interop) 'go_in_history_web.dart';
