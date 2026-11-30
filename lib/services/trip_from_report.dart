import '../core/utils/time_format.dart';
import '../models/models.dart';

/// Tworzenie wpisów ewidencji przejazdów z zapisanego wyjazdu alarmowego.
///
/// Ustalenie z rozmowy: karta drogowa obejmuje **wszystkie** wyjazdy, także
/// alarmowe, i „im więcej wypełni się samo, tym lepiej". Z raportu da się
/// odtworzyć 7 z 11 kolumn druku — zostaje licznik, dysponent i minuty pracy
/// urządzeń specjalnych.
///
/// Jeden raport może obejmować kilka pojazdów, a każdy pojazd ma własną kartę,
/// więc powstaje tyle przejazdów, ile zastępów wyjechało.
class TripFromReport {
  const TripFromReport._();

  /// Buduje przejazdy dla wszystkich zastępów z [report].
  ///
  /// [existingTripReportIds] chroni przed dopisaniem tego samego wyjazdu drugi
  /// raz przy edycji raportu — bez tego każde otwarcie i zapisanie raportu
  /// mnożyłoby wiersze w karcie.
  static List<VehicleTrip> build({
    required Report report,
    required String stationAddress,
    required String Function(String firefighterId)? resolveDriverName,
    required Set<String> existingVehicleIdsForReport,
    String createdBy = '',
    DateTime? timestamp,
  }) {
    final trips = <VehicleTrip>[];
    // Przy uzupełnianiu historii podajemy znacznik z raportu, a nie „teraz".
    // Dzięki temu każde urządzenie wygeneruje identyczny rekord i serwer nie
    // wpadnie w pętlę „mój wpis jest nowszy" przy każdej synchronizacji.
    final now = timestamp ?? DateTime.now();

    for (final crew in report.crewAssignments) {
      if (crew.vehicleId.isEmpty) continue;
      if (existingVehicleIdsForReport.contains(crew.vehicleId)) continue;

      final driverId = crew.driverId;
      final driverName = (driverId != null && resolveDriverName != null)
          ? resolveDriverName(driverId)
          : '';
      final times = _timesOf(report, crew);

      trips.add(VehicleTrip(
        // Identyfikator wyprowadzony z raportu i pojazdu, żeby ponowny zapis
        // tego samego raportu trafiał w ten sam wpis, a nie tworzył kolejny.
        id: 'trip_${report.id}_${crew.vehicleId}',
        vehicleId: crew.vehicleId,
        date: times.date,
        routeFrom: stationAddress,
        routeTo: _destination(report),
        purpose: TripPurposes.alarm,
        driverName: driverName,
        driverId: driverId,
        departureTime: times.departure,
        returnTime: times.returnTime,
        reportId: report.id,
        createdAt: now,
        updatedAt: now,
        createdBy: createdBy,
      ));
    }

    return trips;
  }

  /// Odświeża w istniejącym przejeździe te kolumny, których źródłem jest
  /// raport. Zwraca `true`, gdy cokolwiek się zmieniło.
  ///
  /// Potrzebne, bo dopisanie godziny powrotu w wyjeździe nie trafiało do
  /// ewidencji — przejazd powstawał raz i już nigdy się nie aktualizował.
  ///
  /// Świadomie **nie ruszamy** licznika, dysponenta, minut pracy urządzeń,
  /// uwag ani pola „skąd": to dane wpisywane w ewidencji, o których raport nic
  /// nie wie. Nadpisanie ich kasowałoby pracę kierowcy.
  ///
  /// Z tego samego powodu pomijamy grupy z [VehicleTrip.overriddenFields] —
  /// poprawione ręcznie w ewidencji. Wyjątkiem jest [force]: grupy, które
  /// ktoś właśnie zmienił w samym raporcie. Wtedy wygrywa ostatnia edycja,
  /// a ochrona z przejazdu zostaje zdjęta.
  static bool applyReportFields(
    VehicleTrip trip,
    Report report, {
    String Function(String firefighterId)? resolveDriverName,
    Set<String> force = const {},
  }) {
    final v = _reportValues(trip, report, resolveDriverName);
    bool applies(String group) =>
        force.contains(group) || !trip.overriddenFields.contains(group);

    var changed = false;

    if (applies(ReportLinkedField.departure) &&
        (trip.date != v.date || trip.departureTime != v.departureTime)) {
      trip.date = v.date;
      trip.departureTime = v.departureTime;
      changed = true;
    }
    if (applies(ReportLinkedField.returnTime) &&
        trip.returnTime != v.returnTime) {
      trip.returnTime = v.returnTime;
      changed = true;
    }
    if (applies(ReportLinkedField.routeTo) && trip.routeTo != v.routeTo) {
      trip.routeTo = v.routeTo;
      changed = true;
    }
    if (applies(ReportLinkedField.driver) &&
        (trip.driverId != v.driverId || trip.driverName != v.driverName)) {
      trip.driverId = v.driverId;
      trip.driverName = v.driverName;
      changed = true;
    }

    if (force.isNotEmpty &&
        trip.overriddenFields.any(force.contains)) {
      trip.overriddenFields =
          trip.overriddenFields.where((f) => !force.contains(f)).toList();
      changed = true;
    }

    // Nie „teraz": uzgadnianie biegnie w tle na każdym telefonie. Stempel
    // „teraz" robił z automatycznej zmiany wersję nowszą od prawdziwej
    // edycji z innego telefonu, więc ta przepadała przy synchronizacji.
    // Stempel raportu jest wszędzie ten sam, a przy zapisie raportu w
    // kreatorze i tak równa się „teraz".
    if (changed && report.updatedAt.isAfter(trip.updatedAt)) {
      trip.updatedAt = report.updatedAt;
    }
    return changed;
  }

  /// Grupy, w których przejazd różni się od tego, co wynika z raportu.
  ///
  /// Wołane po zapisie przejazdu z formularza: różnica oznacza ręczną
  /// poprawkę, którą uzgadnianie ma odtąd omijać. Pole przywrócone do
  /// wartości z raportu wypada z listy, więc cofnięcie poprawki zdejmuje
  /// ochronę.
  static List<String> overridesAgainst(
    VehicleTrip trip,
    Report report, {
    String Function(String firefighterId)? resolveDriverName,
  }) {
    final v = _reportValues(trip, report, resolveDriverName);
    return [
      if (!_sameDay(trip.date, v.date) || trip.departureTime != v.departureTime)
        ReportLinkedField.departure,
      if (trip.returnTime != v.returnTime) ReportLinkedField.returnTime,
      if (trip.routeTo.trim() != v.routeTo.trim()) ReportLinkedField.routeTo,
      if (trip.driverId != v.driverId ||
          trip.driverName.trim() != v.driverName.trim())
        ReportLinkedField.driver,
    ];
  }

  /// Grupy, które zmieniły się między dwiema wersjami raportu — z punktu
  /// widzenia przejazdu pojazdu [vehicleId].
  ///
  /// Kierowca liczony per pojazd: zmiana kierowcy w jednym zastępie nie
  /// może zdejmować ręcznej poprawki z karty drugiego wozu.
  static Set<String> changedBetween(
    Report before,
    Report after, {
    required String vehicleId,
  }) {
    CrewAssignment? crewIn(Report r) =>
        r.crewAssignments.where((c) => c.vehicleId == vehicleId).firstOrNull;
    final was = _timesOf(before, crewIn(before));
    final now = _timesOf(after, crewIn(after));

    return {
      // Godziny zastępu tego wozu (feature/090): zmiana godzin innego
      // zastępu nie zdejmuje poprawki z karty tego wozu.
      if (!_sameDay(was.date, now.date) || was.departure != now.departure)
        ReportLinkedField.departure,
      if (was.returnTime != now.returnTime) ReportLinkedField.returnTime,
      if (_destination(before) != _destination(after))
        ReportLinkedField.routeTo,
      if (crewIn(before)?.driverId != crewIn(after)?.driverId)
        ReportLinkedField.driver,
    };
  }

  /// Data, wyjazd i powrót przejazdu wozu [crew] — godziny jego zastępu
  /// (feature/090), a bez nich całej akcji. Zastęp, który wyjechał po
  /// północy, ma przejazd z datą następnego dnia.
  static ({DateTime date, DateTime departure, DateTime? returnTime}) _timesOf(
      Report report, CrewAssignment? crew) {
    final own = crew?.departureTime;
    return (
      date: own == null ? report.date : DateTime(own.year, own.month, own.day),
      departure: own ?? report.departureTime,
      returnTime: crew == null ? report.returnTime : report.returnOf(crew),
    );
  }

  /// Przejazdy, których poprawka godzin wraca do raportu (fix/088): z dnia
  /// raportu, a przy nocnej akcji także z następnego dnia — wóz, który
  /// wyjechał po północy, najpóźniej [OvernightReturn.maxNightAction] po
  /// pierwszym zastępie. Dawniej taki przejazd w ogóle się nie liczył
  /// i raport kończył się powrotem pierwszego wozu.
  ///
  /// Przejazd przeniesiony na zupełnie inny dzień dalej się nie liczy.
  static List<VehicleTrip> tripsOfAction(
    Iterable<VehicleTrip> linked, {
    required DateTime reportDate,
  }) {
    final sameDay = linked.where((t) => _sameDay(t.date, reportDate)).toList();
    if (sameDay.isEmpty) return const [];
    final start = sameDay
        .map((t) => t.departureTime)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final nextDay =
        DateTime(reportDate.year, reportDate.month, reportDate.day + 1);
    return [
      ...sameDay,
      for (final t in linked)
        if (_sameDay(t.date, nextDay) &&
            !t.departureTime.isBefore(start) &&
            t.departureTime.difference(start) <= OvernightReturn.maxNightAction)
          t,
    ];
  }

  /// Dzień odjazdu przejazdu z raportu po wpisaniu godziny [hour]:[minute]
  /// w ewidencji (fix/088). Drugi wóz nocnej akcji wyjeżdża często po
  /// północy: 0:30 przy akcji od 23:00 to następny dzień — ta sama reguła
  /// co powrót po północy ([OvernightReturn]). Dawniej przejazd zostawał
  /// w dniu raportu, wóz „wyjeżdżał” prawie dobę przed akcją, a raport
  /// cofał godzinę wyjazdu na 0:30.
  ///
  /// Zmienia tylko datę z dwóch dni akcji; data poprawiona ręcznie na inny
  /// dzień ([current]) zostaje.
  static DateTime departureDay(
    Report report, {
    required DateTime current,
    required int hour,
    required int minute,
  }) {
    final day = report.date;
    final nextDay = DateTime(day.year, day.month, day.day + 1);
    if (!_sameDay(current, day) && !_sameDay(current, nextDay)) return current;
    final actual = OvernightReturn.adjust(report.departureTime,
        DateTime(day.year, day.month, day.day, hour, minute));
    return DateTime(actual.year, actual.month, actual.day);
  }

  static ({
    DateTime date,
    DateTime departureTime,
    DateTime? returnTime,
    String routeTo,
    String? driverId,
    String driverName,
  }) _reportValues(
    VehicleTrip trip,
    Report report,
    String Function(String firefighterId)? resolveDriverName,
  ) {
    final crew = report.crewAssignments
        .where((c) => c.vehicleId == trip.vehicleId)
        .firstOrNull;
    final driverId = crew?.driverId;
    // Raport bez kierowcy dla tego wozu nie ma czego podpowiedzieć —
    // zostawiamy nazwisko z przejazdu, zamiast je kasować. Tak samo, gdy
    // ratownika usunięto z kartoteki: pusty wynik kasował nazwisko we
    // wszystkich jego dawnych przejazdach i karty drukowały się bez kierowcy.
    final resolved = (driverId != null && resolveDriverName != null)
        ? resolveDriverName(driverId)
        : '';
    final driverName = resolved.isNotEmpty ? resolved : trip.driverName;
    final times = _timesOf(report, crew);

    return (
      date: times.date,
      departureTime: times.departure,
      returnTime: times.returnTime,
      routeTo: _destination(report),
      driverId: driverId,
      driverName: driverName,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Cel wyjazdu w formacie kolumny „dokąd": ulica z numerem, a gdy jej brak —
  /// sama miejscowość. Opis miejsca pomijamy, bo w kratce karty i tak się nie
  /// mieści.
  static String _destination(Report report) {
    final locality = report.addressLocality.trim();
    final street = report.addressStreet.trim();
    if (street.isEmpty) return locality;
    if (locality.isEmpty) return street;
    return '$locality, $street';
  }
}
