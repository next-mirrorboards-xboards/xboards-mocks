import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

/// Zapisuje każde przejście w historii przeglądarki, więc gesty i przyciski „wstecz” i „dalej” działają jak na
/// zwykłej stronie. Przeglądarka trzyma tylko numer wpisu, a miejsca są tutaj.
class BrowserHistory with WidgetsBindingObserver {
  BrowserHistory(this.boards, {required this.goInHistory});

  final OpenBoards boards;
  final void Function(int steps) goInHistory;

  /// Odróżnia nasze wpisy od tych, które zostały po odświeżeniu strony.
  late String _runId;
  late List<VisiblePlace> _places;
  int _index = 0;

  bool _isWaitingToFollow = false;

  /// Trzeba wywołać przed zbudowaniem aplikacji, bo o adres pyta się pierwszego obserwatora.
  void start() {
    final address = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    WidgetsBinding.instance.addObserver(this);
    unawaited(SystemNavigator.selectMultiEntryHistory());

    _startAt(address);
    boards.addListener(_followSoon);
  }

  void dispose() {
    boards.removeListener(_followSoon);
    WidgetsBinding.instance.removeObserver(this);
  }

  /// Adres wpisany ręcznie albo wpis sprzed odświeżenia: znamy tylko tablicę.
  void _startAt(String address) {
    boards.showAddress(address);

    _runId = '${DateTime.now().microsecondsSinceEpoch}';
    _places = [boards.place];
    _index = 0;
    _tellBrowser(isReplacing: true);
  }

  /// Jedno naciśnięcie może zmienić miejsce kilka razy, a do historii trafia tylko ostatnie.
  void _followSoon() {
    if (_isWaitingToFollow) {
      return;
    }
    _isWaitingToFollow = true;
    scheduleMicrotask(() {
      _isWaitingToFollow = false;
      _follow();
    });
  }

  void _follow() {
    final place = boards.place;
    final current = _places[_index];

    if (place.isSameAs(current)) {
      _places[_index] = place;
      return;
    }

    // „Wróć” na ekranie cofa historię, zamiast dopisywać do niej poprzednie miejsce jeszcze raz.
    final isStepBack = _index > 0 && place.isSameAs(_places[_index - 1]);
    if (isStepBack) {
      _index -= 1;
      goInHistory(-1);
      return;
    }

    // Demo zmienia miejsca samo, więc całe zajmuje jeden wpis.
    final isNextDemoPlace = place.isInDemo && current.isInDemo;
    if (isNextDemoPlace) {
      _places[_index] = place;
      _tellBrowser(isReplacing: true);
      return;
    }

    _index += 1;
    _places = [..._places.take(_index), place];
    _tellBrowser(isReplacing: false);
  }

  void _tellBrowser({required bool isReplacing}) {
    unawaited(
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse(boards.address),
        state: {'run': _runId, 'index': _index},
        replace: isReplacing,
      ),
    );
  }

  /// Przeglądarka przeszła na inny wpis.
  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    if (routeInformation.state case {'run': final String runId, 'index': final num index} when runId == _runId) {
      _showEntry(index.toInt());
    } else {
      _startAt(routeInformation.uri.toString());
      boards.lookAs(boards.current, boards.session.person);
    }
    return true;
  }

  void _showEntry(int index) {
    if (index == _index) {
      return;
    }
    final step = index < _index ? -1 : 1;
    final before = boards.place;

    _index = index;
    boards.restorePlace(_places[index]);
    _places[index] = boards.place;

    // Wpis po załatwionym formularzu pokazuje to samo, co już widać, więc idziemy od razu do następnego.
    final next = index + step;
    final hasNext = next >= 0 && next < _places.length;
    if (hasNext && _places[index].isSameAs(before)) {
      goInHistory(step);
      return;
    }
    _tellBrowser(isReplacing: true);
  }
}
