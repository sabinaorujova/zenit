import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zenit/core/utils/chart_time.dart';
import 'package:zenit/core/utils/money.dart';

void main() {
  final now = DateTime(2026, 12, 28, 18);

  setUpAll(() => initializeDateFormatting('en'));

  test('the axis runs from the start of the span to now', () {
    expect(ChartTime.axis(const Duration(days: 1), 'en', now: now), [
      '18:00',
      '06:00',
      '18:00',
    ]);
    expect(ChartTime.axis(const Duration(days: 30), 'en', now: now), [
      '28 Nov',
      '13 Dec',
      '28 Dec',
    ]);
  });

  test('typed amounts are grouped and keep unfinished decimals', () {
    expect(Money.typed(''), r'$0');
    expect(Money.typed('4313.9'), r'$4,313.9');
    expect(Money.typed('12.'), r'$12.');
  });
}
