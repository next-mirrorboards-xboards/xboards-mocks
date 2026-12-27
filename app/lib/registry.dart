import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';
import 'package:xestates_mockup/firm_start_mockup.dart';
import 'package:xestates_mockup/xestates_mockup.dart';
import 'package:xnotariat_mockup/xnotariat_mockup.dart';

/// Rejestr tablic. Nowa tablica to jeden wpis tutaj i zależność w `pubspec.yaml`.
final List<BoardMock> boards = [xestatesMock, xnotariatMock, firmStartMock];
