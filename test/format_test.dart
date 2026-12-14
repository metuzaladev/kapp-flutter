import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kapp/l10n/format.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('distances follow the language', () {
    expect(const KappFormat('et').km(1.2), '1,2 km');
    expect(const KappFormat('en').km(1.2), '1.2 km');
    expect(const KappFormat('ru').km(8), '8 км');
  });

  test('prices follow the language', () {
    expect(const KappFormat('et').price(6.9), '6,90 €');
    expect(const KappFormat('et').price(35), '35 €');
    expect(const KappFormat('en').price(14.5), '€14.50');
  });

  test('Estonian writes the time with a dot', () {
    final t = DateTime(2026, 9, 30, 17);
    expect(const KappFormat('et').time(t), '17.00');
    expect(const KappFormat('en').time(t), '17:00');
    expect(const KappFormat('et').timeRange(t, t.add(const Duration(hours: 1))), '17.00–18.00');
  });

  test('a long date starts with a capital letter', () {
    expect(const KappFormat('et').weekdayDate(DateTime(2026, 9, 30)), 'Kolmapäev, 30. september');
  });
}
