import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:maalem/format.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_MA');
    await initializeDateFormatting('ar_MA');
  });

  test('amounts are centimes of MAD', () {
    expect(Fmt.mad(25000, 'fr'), contains('250'));
    expect(Fmt.mad(25000, 'fr'), contains('MAD'));
    expect(Fmt.mad(25050, 'fr'), contains('250,50'));
    expect(Fmt.mad(null, 'fr'), '—');
    expect(Fmt.mad(10000, 'ar'), contains('د.م.'));
  });

  test('typed amounts', () {
    expect(Fmt.parseMad('250'), 25000);
    expect(Fmt.parseMad('250,5'), 25050);
    expect(Fmt.parseMad(' 1 200.75 '), 120075);
    expect(Fmt.parseMad('abc'), isNull);
    expect(Fmt.parseMad('-3'), isNull);
    expect(Fmt.madInput(25000), '250');
    expect(Fmt.madInput(25050), '250.50');
  });

  test('times are shown and sent in Tangier time', () {
    final iso = Fmt.isoInTangier(DateTime(2026, 12, 18, 10, 30));
    expect(iso, matches(RegExp(r'^2026-12-18T10:30:00[+-]\d\d:\d\d$')));
    // Whatever the offset that day, the instant reads back as the same wall-clock time.
    expect(Fmt.time(DateTime.parse(iso), 'fr'), '10:30');
  });
}
