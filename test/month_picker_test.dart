import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/widgets/month_picker.dart';

/// Wybór miesiąca karty (feature/113): kartę drukuje się po zakończeniu
/// miesiąca, więc poprzedni musi być na liście także bez przejazdów.
void main() {
  test('bieżący i poprzedni miesiąc zawsze, reszta tylko z wpisami', () {
    expect(monthOptions(const [], DateTime(2027, 1, 2)),
        [(year: 2027, month: 1), (year: 2026, month: 12)]);
    expect(
      monthOptions(
        const [(year: 2026, month: 12), (year: 2026, month: 9)],
        DateTime(2027, 1, 31),
      ),
      [
        (year: 2027, month: 1),
        (year: 2026, month: 12),
        (year: 2026, month: 9),
      ],
    );
  });

  test('wpis z datą w przyszłości nie wypada z listy', () {
    expect(
      monthOptions(const [(year: 2027, month: 3)], DateTime(2027, 2, 1)),
      [
        (year: 2027, month: 3),
        (year: 2027, month: 2),
        (year: 2027, month: 1),
      ],
    );
  });
}
