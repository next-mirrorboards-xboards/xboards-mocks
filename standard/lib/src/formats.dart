/// Polskie daty, kwoty i liczebniki, wspólne dla makiet.
library;

const _months = [
  'stycznia',
  'lutego',
  'marca',
  'kwietnia',
  'maja',
  'czerwca',
  'lipca',
  'sierpnia',
  'września',
  'października',
  'listopada',
  'grudnia',
];
const _weekdays = ['poniedziałek', 'wtorek', 'środa', 'czwartek', 'piątek', 'sobota', 'niedziela'];

/// Dzień bez godziny. Czas UTC, żeby zmiana czasu nie przesuwała dat.
DateTime dayOf(int year, int month, int day) => DateTime.utc(year, month, day);

String monthOf(DateTime day) => _months[day.month - 1];
String weekdayOf(DateTime day) => _weekdays[day.weekday - 1];
String longDay(DateTime day) => '${day.day}\u00a0${monthOf(day)}';
bool isWorkday(DateTime day) => day.weekday <= DateTime.friday;

String capital(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Liczba z rzeczownikiem: 1 sprawa, 2 sprawy, 5 spraw.
String plural(int count, String one, String few, String many) {
  if (count == 1) {
    return '$count $one';
  }

  final isTeen = count % 100 > 11 && count % 100 < 15;
  final isFew = count % 10 > 1 && count % 10 < 5;
  return '$count ${isFew && !isTeen ? few : many}';
}

/// Kwota w groszach jako złote, na przykład `1 585 zł` albo `792,50 zł`.
String money(int grosze) {
  if (grosze < 0) {
    return '−${money(-grosze)}';
  }

  final whole = '${grosze ~/ 100}'.replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => '\u00a0');
  final rest = grosze % 100;
  return rest == 0 ? '$whole\u00a0zł' : '$whole,${'$rest'.padLeft(2, '0')}\u00a0zł';
}
