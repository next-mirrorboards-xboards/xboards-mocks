import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Historia przeglądarki w teście: te same wiadomości, które Flutter wymienia z prawdziwą.
class FakeBrowser {
  FakeBrowser(this.tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, _onCall);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
  }

  final WidgetTester tester;
  final List<({String address, Object? state})> entries = [(address: '/', state: null)];
  int index = 0;

  String get address => entries[index].address;

  Future<Object?> _onCall(MethodCall call) async {
    if (call.method != 'routeInformationUpdated') {
      return null;
    }
    final arguments = call.arguments as Map<Object?, Object?>;
    final entry = (address: arguments['uri']! as String, state: arguments['state']);

    if (arguments['replace']! as bool) {
      entries[index] = entry;
    } else {
      index += 1;
      entries
        ..removeRange(index, entries.length)
        ..add(entry);
    }
    return null;
  }

  /// Tak jak w przeglądarce, za końcem historii nic się nie dzieje.
  void go(int steps) {
    final target = index + steps;
    if (target < 0 || target >= entries.length) {
      return;
    }
    index = target;
    _send(tester, entries[index].address, entries[index].state);
  }

  Future<void> swipe(int steps) async {
    go(steps);
    await tester.pumpAndSettle();
  }

  static Future<void> enterAddress(WidgetTester tester, String address) async {
    _send(tester, address, null);
    await tester.pumpAndSettle();
  }

  static void _send(WidgetTester tester, String address, Object? state) {
    final message = const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': address, 'state': state}),
    );
    tester.binding.defaultBinaryMessenger
        .handlePlatformMessage(SystemChannels.navigation.name, message, (_) {})
        .ignore();
  }
}
