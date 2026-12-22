import '../models/models.dart';

/// Godziny jednego zastępu: wyjazd i powrót (powrót może być nieznany).
typedef CrewTime = ({DateTime departure, DateTime? returnTime});

/// Godziny każdego zastępu osobno (feature/090).
///
/// Dawid, 30.11.2026: „jeden wóz jechał na akcję o 13, a drugi o 16 — nie
/// możemy dać obydwu tej samej godziny". Na potwierdzeniu udziału każda
/// osoba ma własny „czas udziału w działaniach ratowniczych", a z niego
/// liczy się ekwiwalent.
///
/// Zapis: godziny raportu to cała akcja — wyjazd pierwszego zastępu
/// i powrót ostatniego. Zastęp ma własne godziny tylko tam, gdzie różnią się
/// od raportu; bez nich ma godziny całej akcji. Dzięki temu dawne raporty
/// (bez godzin zastępów) znaczą dokładnie to samo co przedtem.
class CrewTimes {
  CrewTimes._();

  /// Godziny każdego zastępu z [report] — własne albo całej akcji.
  static Map<String, CrewTime> of(Report report) => {
        for (final c in report.crewAssignments)
          c.vehicleId: (
            departure: report.departureOf(c),
            returnTime: report.returnOf(c),
          ),
      };

  /// Zastępy [report] od najwcześniejszego wyjazdu — tak idą na kartę
  /// (Dawid, 22.12.2026). Przy tej samej godzinie zostaje kolejność
  /// zaznaczania wozów w kreatorze.
  static List<CrewAssignment> byDeparture(Report report) {
    final crews = report.crewAssignments.indexed.toList()
      ..sort((a, b) {
        final time =
            report.departureOf(a.$2).compareTo(report.departureOf(b.$2));
        // List.sort nie gwarantuje kolejności równych elementów.
        return time != 0 ? time : a.$1.compareTo(b.$1);
      });
    return [for (final (_, crew) in crews) crew];
  }

  /// Zapisuje w [report] godziny zastępów [times] (klucz — pojazd).
  ///
  /// Raport dostaje wyjazd pierwszego i powrót ostatniego zastępu, a zastęp
  /// własną godzinę tylko wtedy, gdy różni się od raportu. Powrotu nieznanego
  /// w żadnym zastępie nie zmyślamy — raport zostaje bez powrotu. Zastępów
  /// spoza [times] nie rusza.
  ///
  /// Zwraca `true`, gdy cokolwiek się zmieniło.
  static bool apply(Report report, Map<String, CrewTime> times) {
    final known = [
      for (final c in report.crewAssignments)
        if (times[c.vehicleId] != null) times[c.vehicleId]!,
    ];
    if (known.isEmpty) return false;

    final (:departure, :returnTime) = span(known);
    var changed = report.departureTime != departure ||
        report.returnTime != returnTime;
    report
      ..departureTime = departure
      ..returnTime = returnTime;

    for (final c in report.crewAssignments) {
      final t = times[c.vehicleId];
      if (t == null) continue;
      final ownDeparture = t.departure == departure ? null : t.departure;
      final ownReturn =
          (t.returnTime == null || t.returnTime == returnTime) ? null : t.returnTime;
      if (c.departureTime != ownDeparture || c.returnTime != ownReturn) {
        changed = true;
      }
      c
        ..departureTime = ownDeparture
        ..returnTime = ownReturn;
    }
    return changed;
  }

  /// Cała akcja: wyjazd pierwszego i powrót ostatniego zastępu. Powrót
  /// pusty tylko wtedy, gdy nie znamy go w żadnym zastępie. [times] nie
  /// może być puste.
  static CrewTime span(Iterable<CrewTime> times) {
    var departure = times.first.departure;
    DateTime? returnTime;
    for (final t in times) {
      if (t.departure.isBefore(departure)) departure = t.departure;
      final r = t.returnTime;
      if (r != null && (returnTime == null || r.isAfter(returnTime))) {
        returnTime = r;
      }
    }
    return (departure: departure, returnTime: returnTime);
  }
}
