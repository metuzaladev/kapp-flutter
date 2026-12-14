import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'translations.dart';

/// Short access from any widget: `context.format.km(1.2)`.
extension KappFormatContext on BuildContext {
  KappFormat get format => KappFormat(languageCode);
}

/// Numbers, prices, dates and times in the format of the selected language.
///
/// Estonian writes "1,2 km", "17.00" and "30. september"; English "1.2 km", "17:00" and
/// "30 September"; Russian "1,2 км", "17:00" and "30 сентября".
class KappFormat {
  const KappFormat(this.languageCode);

  final String languageCode;

  String km(double km) {
    final number = NumberFormat('0.#', languageCode).format(km);
    return languageCode == 'ru' ? '$number км' : '$number km';
  }

  String price(double euros) {
    final hasCents = euros != euros.roundToDouble();
    final number = NumberFormat(hasCents ? '0.00' : '0', languageCode).format(euros);
    return languageCode == 'en' ? '€$number' : '$number €';
  }

  String rating(double value) => NumberFormat('0.0', languageCode).format(value);

  String number(int value) => NumberFormat.decimalPattern(languageCode).format(value);

  /// "17.00" in Estonian, "17:00" otherwise.
  String time(DateTime t) => DateFormat(languageCode == 'et' ? 'HH.mm' : 'HH:mm').format(t);

  /// "17.00–18.00"
  String timeRange(DateTime from, DateTime to) => '${time(from)}–${time(to)}';

  /// "12.07.2026"
  String date(DateTime d) => DateFormat('dd.MM.yyyy').format(d);

  /// "30. september" / "30 September" / "30 сентября"
  String dayMonth(DateTime d) => DateFormat(languageCode == 'et' ? 'd. MMMM' : 'd MMMM', languageCode).format(d);

  /// "28. sept" style short date used in lists.
  String shortDate(DateTime d) => DateFormat(languageCode == 'et' ? 'd. MMM' : 'd MMM', languageCode).format(d);

  /// "Kolmapäev, 30. september"
  String weekdayDate(DateTime d) => _capitalize('${DateFormat.EEEE(languageCode).format(d)}, ${dayMonth(d)}');

  /// "E", "T", "K"… — one letter per weekday, Monday first.
  String weekdayLetter(DateTime d) => DateFormat.E(languageCode).format(d).substring(0, 1).toUpperCase();

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
