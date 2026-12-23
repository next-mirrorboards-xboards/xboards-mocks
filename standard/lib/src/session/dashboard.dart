import 'package:flutter/foundation.dart';

import '../components/cards.dart';
import '../theme/drawing.dart';

/// Pulpit osoby na jednej tablicy: co na nią czeka i jej najważniejsze liczby. Skróty do zakładek dodaje ramka.
class Dashboard {
  const Dashboard({
    required this.day,
    required this.drawing,
    required this.tasks,
    required this.numbers,
    this.calmTitle = 'Nic na Ciebie nie czeka',
  });

  /// Dzisiejszy dzień na tej tablicy.
  final String day;
  final Drawing drawing;

  /// Od najpilniejszej. Karta otwiera ekran, na którym da się to załatwić.
  final List<TaskCard> tasks;
  final List<DashboardNumber> numbers;

  /// Nagłówek, gdy nic nie czeka.
  final String calmTitle;
}

/// Liczba, która prowadzi do swojej listy.
class DashboardNumber {
  const DashboardNumber(this.value, this.label, this.onPressed, {this.isAlarm = false});

  DashboardNumber.count(int count, this.label, this.onPressed, {bool isAlarming = false})
    : value = '$count',
      isAlarm = isAlarming && count > 0;

  final String value;
  final String label;
  final VoidCallback onPressed;
  final bool isAlarm;
}
