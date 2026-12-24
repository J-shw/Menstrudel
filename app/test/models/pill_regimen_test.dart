import 'package:flutter_test/flutter_test.dart';
import 'package:menstrudel/models/birth_control/pills/pill_regimen.dart';

void main() {
  PillRegimen regimen(DateTime startDate) =>
      PillRegimen(name: 'Pack', activePills: 21, placeboPills: 7, startDate: startDate, isActive: true);

  test('the pill number changes at midnight, not at the time the regimen was set up', () {
    final r = regimen(DateTime(2026, 1, 5, 22, 30));

    expect(r.pillNumberOn(DateTime(2026, 1, 4, 23, 59)), 0);
    expect(r.pillNumberOn(DateTime(2026, 1, 5, 8)), 1);
    expect(r.pillNumberOn(DateTime(2026, 1, 6, 0, 1)), 2);
  });

  test('the pack restarts after the last pill', () {
    final r = regimen(DateTime(2026, 1, 5));

    expect(r.pillNumberOn(DateTime(2026, 2, 1, 12)), 28);
    expect(r.packStartOn(DateTime(2026, 2, 1, 12)), DateTime(2026, 1, 5));
    expect(r.pillNumberOn(DateTime(2026, 2, 2, 12)), 1);
    expect(r.packStartOn(DateTime(2026, 2, 2, 12)), DateTime(2026, 2, 2));
  });

  test('every day of the year gets the next pill number, including clock changes', () {
    final r = regimen(DateTime(2026, 1, 5));

    for (var i = 0; i < 365; i++) {
      expect(r.pillNumberOn(DateTime(2026, 1, 5 + i)), i % 28 + 1, reason: 'day $i');
      expect(r.pillNumberOn(DateTime(2026, 1, 5 + i, 23, 59)), i % 28 + 1, reason: 'day $i, late');
    }
  });
}
