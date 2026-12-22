import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/threat_types.dart';
import '../core/utils/time_format.dart';
import '../models/models.dart';
import 'crew_times.dart';
import 'report_numbers.dart';
import 'sync_json.dart';
import 'trip_from_report.dart';
import 'trip_odometer.dart';

class DatabaseService {
  static const String _vehiclesBox = 'vehicles';
  static const String _firefightersBox = 'firefighters';
  static const String _reportsBox = 'reports';
  static const String _configBox = 'config';
  static const String _threatsBox = 'threats';
  static const String _settingsBox = 'settings';
  static const String _handoversBox = 'property_handovers';
  static const String _tripsBox = 'vehicle_trips';
  static const String _equipmentBox = 'equipment';
  static const String _equipmentWorkBox = 'equipment_work';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    registerAdapters();
    await openBoxes();
  }

  /// Adaptery wszystkich modeli. Można wołać wiele razy — testy rejestrują
  /// je przed każdym plikiem.
  static void registerAdapters() {
    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter(adapter);
      }
    }

    register(VehicleAdapter());
    register(FirefighterAdapter());
    register(CrewAssignmentAdapter());
    register(ThreatEntryAdapter());
    register(ReportAdapter());
    register(UnitConfigAdapter());
    register(PropertyHandoverAdapter());
    register(VehicleTripAdapter());
    register(TripEquipmentUseAdapter());
    register(EquipmentAdapter());
    register(EquipmentWorkAdapter());
  }

  /// Otwiera wszystkie boksy aplikacji. Testy otwierają je tym samym
  /// kodem, więc nowy boks nie zostanie w nich pominięty.
  static Future<void> openBoxes() async {
    await Future.wait([
      Hive.openBox<Vehicle>(_vehiclesBox),
      Hive.openBox<Firefighter>(_firefightersBox),
      Hive.openBox<Report>(_reportsBox),
      Hive.openBox<UnitConfig>(_configBox),
      Hive.openBox<ThreatEntry>(_threatsBox),
      Hive.openBox<dynamic>(_settingsBox),
      Hive.openBox<PropertyHandover>(_handoversBox),
      Hive.openBox<VehicleTrip>(_tripsBox),
      Hive.openBox<Equipment>(_equipmentBox),
      Hive.openBox<EquipmentWork>(_equipmentWorkBox),
    ]);
  }

  // --- Config ---

  Box<UnitConfig> get configBox => Hive.box<UnitConfig>(_configBox);

  /// General-purpose key-value box for app settings (booleans, strings, etc.).
  Box<dynamic> get settingsBox => Hive.box<dynamic>(_settingsBox);

  UnitConfig getConfig() {
    return configBox.get('main') ?? UnitConfig();
  }

  Future<void> saveConfig(UnitConfig config) async {
    await configBox.put('main', config);
  }

  // --- Podpowiedź „Pierwsze kroki" na ekranie głównym ---
  //
  // Trzymana lokalnie (settingsBox), a nie w UnitConfig, bo to preferencja
  // widoku konkretnego telefonu — nie ma powodu, żeby zamknięcie karty na
  // jednym urządzeniu synchronizowało się przez serwer na wszystkie inne.
  static const String _gettingStartedDismissedKey = 'gettingStartedDismissed';

  bool get isGettingStartedDismissed =>
      settingsBox.get(_gettingStartedDismissedKey) as bool? ?? false;

  Future<void> dismissGettingStarted() =>
      settingsBox.put(_gettingStartedDismissedKey, true);

  // --- Administratorzy jednostki (kopia lokalna) ---
  //
  // Źródłem prawdy są role członków na serwerze, ale trzymamy też kopię
  // lokalnie: bez niej po restarcie aplikacji — a zwłaszcza bez
  // zasięgu — nikt nie byłby administratorem i własna jednostka stałaby
  // się nieedytowalna.
  static const String _adminEmailsKey = 'adminEmails';

  List<String> get cachedAdminEmails =>
      (settingsBox.get(_adminEmailsKey) as List?)
          ?.map((e) => e.toString())
          .toList() ??
      const [];

  Future<void> cacheAdminEmails(List<String> emails) =>
      settingsBox.put(_adminEmailsKey, emails);

  /// Konto założyciela jest wspólne — z tego samego powodu co lista
  /// administratorów trzymane też lokalnie: tablet bez zasięgu nie może po
  /// restarcie wrócić do uprawnień administratora.
  static const String _sharedFounderKey = 'sharedFounder';

  bool get cachedSharedFounder => settingsBox.get(_sharedFounderKey) == true;

  Future<void> cacheSharedFounder(bool shared) =>
      settingsBox.put(_sharedFounderKey, shared);

  static const String _unitDeletionKey = 'unitDeletion';

  /// Zlecone usunięcie jednostki ([SyncState.unitDeleteAt], feature/092) —
  /// pasek widać także bez zasięgu, a po usunięciu telefon wie, że
  /// jednostki już nie ma (zamiast „odebrano dostęp").
  ({DateTime at, String by})? get cachedUnitDeletion {
    final raw = settingsBox.get(_unitDeletionKey);
    if (raw is! Map) return null;
    final at = DateTime.tryParse('${raw['at']}');
    return at == null ? null : (at: at, by: '${raw['by'] ?? ''}');
  }

  Future<void> cacheUnitDeletion(DateTime? at, String? by) => at == null
      ? settingsBox.delete(_unitDeletionKey)
      : settingsBox.put(
          _unitDeletionKey, {'at': at.toIso8601String(), 'by': by ?? ''});

  /// Pozostałe wspólne urządzenia ([SyncState.sharedEmails]) — tablet bez
  /// zasięgu po restarcie dalej pyta, kto wpisuje.
  static const String _sharedEmailsKey = 'sharedEmails';

  List<String> get cachedSharedEmails =>
      (settingsBox.get(_sharedEmailsKey) as List?)
          ?.map((e) => e.toString())
          .toList() ??
      const [];

  Future<void> cacheSharedEmails(List<String> emails) =>
      settingsBox.put(_sharedEmailsKey, emails);

  /// Zaproszeni, którzy jeszcze nie dołączyli ([SyncState.invitedEmails]) —
  /// po restarcie bez zasięgu tablet ze wspólnym kontem dalej wie, czy jest
  /// administrator na własnym koncie.
  static const String _invitedEmailsKey = 'invitedEmails';

  List<String> get cachedInvitedEmails =>
      (settingsBox.get(_invitedEmailsKey) as List?)
          ?.map((e) => e.toString())
          .toList() ??
      const [];

  Future<void> cacheInvitedEmails(List<String> emails) =>
      settingsBox.put(_invitedEmailsKey, emails);

  // --- Dane jednostki: kiedy ostatnio zmienione na tym telefonie ---
  //
  // Nazwa jednostki i adres remizy są wspólne dla wszystkich telefonów.
  // Bez stempla pobranie z Dysku nadpisywało zmianę wpisaną tu przed chwilą,
  // zanim zdążyła zostać wysłana.
  static const String _unitConfigEditedAtKey = 'unitConfigEditedAt';

  DateTime? get unitConfigEditedAt {
    final raw = settingsBox.get(_unitConfigEditedAtKey);
    return raw is String ? DateTime.tryParse(raw) : null;
  }

  Future<void> markUnitConfigEdited([DateTime? at]) => settingsBox.put(
      _unitConfigEditedAtKey, (at ?? DateTime.now()).toIso8601String());

  /// Przy dołączaniu do jednostki: nazwa i adres wpisane wcześniej na tym
  /// telefonie (np. w trybie offline) nie są zmianą danych tej jednostki.
  Future<void> clearUnitConfigEdited() =>
      settingsBox.delete(_unitConfigEditedAtKey);


  // --- Znaczniki usunięcia (synchronizacja) ---
  //
  // Usunięty rekord znika z bazy, ale ślad po nim musi zostać: inaczej przy
  // najbliższej synchronizacji wracał z Dysku, bo plik nadal tam leżał, a
  // telefony kolegów wysyłały swoją kopię z powrotem. Znacznik to sam
  // identyfikator i chwila usunięcia (`SyncJson.tombstone`) — trafia na serwer
  // w miejsce rekordu. Od fix/062 bez treści rekordu, także te starsze.
  //
  // Trzymany jako tekst JSON: Hive oddaje zagnieżdżone mapy jako
  // Map<dynamic, dynamic>, a znacznik ma wyglądać dokładnie jak wpis na serwerze.
  static const String _tombstonesKey = 'syncTombstones';

  Map<String, String> get _tombstoneStore =>
      ((settingsBox.get(_tombstonesKey) as Map?) ?? const {})
          .map((k, v) => MapEntry(k.toString(), v.toString()));

  static String _tombstoneKey(String kind, String id) => '$kind:$id';

  /// Znacznik usunięcia rekordu albo `null`, gdy rekordu nie usuwano.
  Map<String, dynamic>? tombstoneOf(String kind, String id) {
    final raw = _tombstoneStore[_tombstoneKey(kind, id)];
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  /// Wszystkie znaczniki danego rodzaju.
  List<Map<String, dynamic>> tombstonesOf(String kind) => [
        for (final e in _tombstoneStore.entries)
          if (e.key.startsWith('$kind:'))
            jsonDecode(e.value) as Map<String, dynamic>,
      ];

  /// Zapisuje znacznik — zawsze bez treści rekordu, także gdy z serwera
  /// przyszedł stary, pełny znacznik.
  Future<void> saveTombstone(
      String kind, String id, Map<String, dynamic> json) async {
    final store = Map<String, String>.of(_tombstoneStore);
    store[_tombstoneKey(kind, id)] = jsonEncode(SyncJson.slimTombstone(json));
    await settingsBox.put(_tombstonesKey, store);
  }

  /// Usuwa treść rekordów ze znaczników zapisanych przed fix/062. Kolejna
  /// synchronizacja wyśle te odchudzone znaczniki na serwer w miejsce starych
  /// plików z pełną treścią.
  Future<void> slimStoredTombstones() async {
    final store = _tombstoneStore;
    var changed = false;
    final slim = <String, String>{};
    for (final e in store.entries) {
      final json = jsonDecode(e.value) as Map<String, dynamic>;
      final thin = SyncJson.slimTombstone(json);
      if (thin.length != json.length) changed = true;
      slim[e.key] = jsonEncode(thin);
    }
    if (changed) await settingsBox.put(_tombstonesKey, slim);
  }

  /// Zdejmuje znacznik — rekord wrócił, bo ktoś edytował go później, niż
  /// został usunięty.
  Future<void> removeTombstone(String kind, String id) async {
    final store = Map<String, String>.of(_tombstoneStore);
    if (store.remove(_tombstoneKey(kind, id)) == null) return;
    await settingsBox.put(_tombstonesKey, store);
  }

  Future<void> _tombstone(String kind, String id, Map<String, dynamic> json) =>
      saveTombstone(kind, id, SyncJson.tombstone(json, DateTime.now()));

  /// Usunięcie, które przyszło z serwera: kasuje rekord bez wystawiania
  /// nowego znacznika — zapisuje ten, który przyszedł.
  Future<void> applyRemoteDeletion(
      String kind, String id, Map<String, dynamic> tombstone) async {
    switch (kind) {
      case SyncKind.report:
        await reportsBox.delete(id);
      case SyncKind.handover:
        await handoversBox.delete(id);
      case SyncKind.trip:
        final trip = tripsBox.get(id);
        await tripsBox.delete(id);
        if (trip != null) await _rechainVehicle(trip.vehicleId);
      case SyncKind.firefighter:
        await firefightersBox.delete(id);
      case SyncKind.vehicle:
        await vehiclesBox.delete(id);
      case SyncKind.equipment:
        await equipmentBox.delete(id);
      case SyncKind.equipmentWork:
        await equipmentWorkBox.delete(id);
    }
    await saveTombstone(kind, id, tombstone);
  }

  /// Zostawia na liście ratowników albo pojazdów tylko wpisy o podanych
  /// identyfikatorach — przy dołączaniu do jednostki obowiązuje jej lista.
  ///
  /// Bez znaczników usunięcia: tych wpisów jednostka nigdy nie miała, więc
  /// nie ma czego usuwać na serwerze. Wcześniej lokalne wpisy (np. testowy wóz
  /// z trybu offline) przy pierwszej synchronizacji dopisywały się do listy
  /// całej jednostki — także z telefonu bez uprawnień administratora.
  Future<void> keepOnlyListEntries(String kind, Set<String> ids) async {
    final Box box = switch (kind) {
      SyncKind.firefighter => firefightersBox,
      SyncKind.vehicle => vehiclesBox,
      SyncKind.equipment => equipmentBox,
      _ => throw ArgumentError.value(kind, 'kind'),
    };
    await box.deleteAll(box.keys.where((k) => !ids.contains(k)).toList());

    final store = Map<String, String>.of(_tombstoneStore);
    final before = store.length;
    store.removeWhere((key, _) =>
        key.startsWith('$kind:') && !ids.contains(key.substring(kind.length + 1)));
    if (store.length != before) await settingsBox.put(_tombstonesKey, store);
  }

  // --- Usunięcie danych jednostki z telefonu ---

  /// Klucze `settings`, które opisują telefon, a nie jednostkę — zostają po
  /// usunięciu danych. Wszystko inne w `settings` jest danymi jednostki,
  /// więc nowy klucz zniknie razem z nimi bez dopisywania go tutaj.
  static const Set<String> _phoneSettingsKeys = {_gettingStartedDismissedKey};

  /// „Wyloguj i usuń dane z telefonu": ratownicy, pojazdy, wyjazdy,
  /// przekazania mienia, przejazdy, słownik zagrożeń, dane jednostki
  /// i wszystko, co synchronizacja o niej pamięta.
  ///
  /// Zostaje to, co należy do telefonu: sparowana drukarka Bluetooth, liczba
  /// egzemplarzy i zamknięta karta „Pierwsze kroki". Wcześniej jedynym sposobem na
  /// usunięcie danych jednostki po odejściu z niej było odinstalowanie
  /// aplikacji.
  Future<void> wipeUnitData() async {
    final config = getConfig();
    await Future.wait([
      vehiclesBox.clear(),
      equipmentBox.clear(),
      equipmentWorkBox.clear(),
      firefightersBox.clear(),
      reportsBox.clear(),
      handoversBox.clear(),
      tripsBox.clear(),
      threatsBox.clear(),
      configBox.clear(),
      settingsBox.deleteAll(settingsBox.keys
          .where((k) => !_phoneSettingsKeys.contains(k))
          .toList()),
    ]);
    await saveConfig(UnitConfig(
      btPrinterMac: config.btPrinterMac,
      btPrinterName: config.btPrinterName,
      reportCopies: config.reportCopies,
      handoverCopies: config.handoverCopies,
      separateCrewCards: config.separateCrewCards,
    ));
    await ensureDefaultThreats();
  }

  // --- Vehicles ---

  Box<Vehicle> get vehiclesBox => Hive.box<Vehicle>(_vehiclesBox);

  List<Vehicle> getAllVehicles() => vehiclesBox.values.toList();

  Future<void> addVehicle(Vehicle vehicle) async {
    await vehiclesBox.put(vehicle.id, vehicle);
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await vehiclesBox.put(vehicle.id, vehicle);
  }

  Future<void> deleteVehicle(String id) async {
    final v = vehiclesBox.get(id);
    if (v != null) await _tombstone(SyncKind.vehicle, id, SyncJson.vehicleToJson(v));
    await vehiclesBox.delete(id);
  }

  Vehicle? getVehicle(String id) => vehiclesBox.get(id);

  // --- Sprzęt ---

  Box<Equipment> get equipmentBox => Hive.box<Equipment>(_equipmentBox);

  /// Cały sprzęt, alfabetycznie.
  List<Equipment> getAllEquipment() => equipmentBox.values.toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Equipment? getEquipment(String id) => equipmentBox.get(id);

  Future<void> addEquipment(Equipment equipment) =>
      equipmentBox.put(equipment.id, equipment);

  Future<void> updateEquipment(Equipment equipment) =>
      equipmentBox.put(equipment.id, equipment);

  Future<void> deleteEquipment(String id) async {
    final e = equipmentBox.get(id);
    if (e != null) {
      await _tombstone(SyncKind.equipment, id, SyncJson.equipmentToJson(e));
    }
    await equipmentBox.delete(id);
  }

  // --- Praca sprzętu poza przejazdami (rozruchy) ---

  Box<EquipmentWork> get equipmentWorkBox =>
      Hive.box<EquipmentWork>(_equipmentWorkBox);

  /// Wszystkie wpisy, od najnowszego.
  List<EquipmentWork> getAllEquipmentWork() => equipmentWorkBox.values.toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  EquipmentWork? getEquipmentWork(String id) => equipmentWorkBox.get(id);

  Future<void> addEquipmentWork(EquipmentWork work) =>
      equipmentWorkBox.put(work.id, work);

  Future<void> deleteEquipmentWork(String id) async {
    final w = equipmentWorkBox.get(id);
    if (w != null) {
      await _tombstone(
          SyncKind.equipmentWork, id, SyncJson.equipmentWorkToJson(w));
    }
    await equipmentWorkBox.delete(id);
  }

  // --- Firefighters ---

  Box<Firefighter> get firefightersBox =>
      Hive.box<Firefighter>(_firefightersBox);

  List<Firefighter> getAllFirefighters() => firefightersBox.values.toList();

  Future<void> addFirefighter(Firefighter firefighter) async {
    await firefightersBox.put(firefighter.id, firefighter);
  }

  Future<void> updateFirefighter(Firefighter firefighter) async {
    await firefightersBox.put(firefighter.id, firefighter);
  }

  Future<void> deleteFirefighter(String id) async {
    final ff = firefightersBox.get(id);
    if (ff != null) {
      await _tombstone(SyncKind.firefighter, id, SyncJson.firefighterToJson(ff));
    }
    await firefightersBox.delete(id);
  }

  Firefighter? getFirefighter(String id) => firefightersBox.get(id);

  List<Firefighter> searchFirefighters(String query) {
    if (query.isEmpty) return getAllFirefighters();
    final lower = query.toLowerCase();
    return getAllFirefighters()
        .where((f) =>
            f.lastNameFirst.toLowerCase().contains(lower) ||
            f.fullName.toLowerCase().contains(lower))
        .toList();
  }

  // --- Reports ---

  Box<Report> get reportsBox => Hive.box<Report>(_reportsBox);

  List<Report> getAllReports() {
    final reports = reportsBox.values.toList();
    // Po godzinie wyjazdu, nie po samej dacie: raporty z jednego dnia
    // układały się inaczej przy każdym odczycie.
    reports.sort((a, b) => b.departureTime.compareTo(a.departureTime));
    return reports;
  }

  Future<void> addReport(Report report) async {
    await reportsBox.put(report.id, report);
  }

  Future<void> updateReport(Report report) async {
    await reportsBox.put(report.id, report);
  }

  Future<void> deleteReport(String id) async {
    final r = reportsBox.get(id);
    if (r != null) await _tombstone(SyncKind.report, id, SyncJson.reportToJson(r));
    await reportsBox.delete(id);
  }

  Report? getReport(String id) => reportsBox.get(id);

  /// Pierwszy wolny numer wyjazdu w roku [year] (domyślnie bieżącym).
  String getNextReportNumber({int? year}) {
    year ??= DateTime.now().year;
    final reportsThisYear = reportsBox.values
        .where((r) => r.year == year)
        .toList();
    int maxNum = 0;
    for (final r in reportsThisYear) {
      final parts = r.reportNumber.split('/');
      final num = int.tryParse(parts.first) ?? 0;
      if (num > maxNum) maxNum = num;
    }
    return '${(maxNum + 1).toString().padLeft(4, '0')}/$year';
  }

  /// Returns a list of report numbers that appear more than once in the given
  /// year (or current year if not specified). Used after sync to detect conflicts.
  List<String> findDuplicateReportNumbers({int? year}) {
    final y = year ?? DateTime.now().year;
    final reportsThisYear = reportsBox.values
        .where((r) => r.year == y)
        .toList();
    // Ten sam numer także w innym zapisie („96/2026” i „0096/2026”).
    final groups = <String, List<String>>{};
    for (final r in reportsThisYear) {
      groups
          .putIfAbsent(ReportNumbers.key(r.reportNumber), () => [])
          .add(r.reportNumber);
    }
    return [
      for (final g in groups.values)
        if (g.length > 1) g.first,
    ];
  }

  /// Wyjazdy z numerem [number] (numer zawiera rok, np. 0002/2026), poza
  /// wyjazdem [exceptId]. Ten sam numer także w innym zapisie
  /// ([ReportNumbers.sameNumber]).
  List<Report> reportsWithNumber(String number, {String? exceptId}) =>
      reportsBox.values
          .where((r) =>
              ReportNumbers.sameNumber(r.reportNumber, number) &&
              r.id != exceptId)
          .toList();

  /// Rok z numeru wyjazdu („0002/2026" → 2026).
  static int? yearOfReportNumber(String number) =>
      int.tryParse(number.split('/').last);

  /// Pierwszy wolny numer w roku, z którego jest [number] — dla wyjazdu,
  /// którego numer okazał się zajęty. [fallbackYear], gdy numer nie ma roku.
  String nextReportNumberFor(String number, {int? fallbackYear}) =>
      getNextReportNumber(year: yearOfReportNumber(number) ?? fallbackYear);

  // --- Property handovers (przekazanie mienia) ---

  Box<PropertyHandover> get handoversBox =>
      Hive.box<PropertyHandover>(_handoversBox);

  List<PropertyHandover> getAllHandovers() {
    final handovers = handoversBox.values.toList();
    handovers.sort((a, b) => b.eventDate.compareTo(a.eventDate));
    return handovers;
  }

  Future<void> addHandover(PropertyHandover handover) async {
    await handoversBox.put(handover.id, handover);
  }

  Future<void> updateHandover(PropertyHandover handover) async {
    await handoversBox.put(handover.id, handover);
  }

  Future<void> deleteHandover(String id) async {
    final h = handoversBox.get(id);
    if (h != null) {
      await _tombstone(SyncKind.handover, id, SyncJson.handoverToJson(h));
    }
    await handoversBox.delete(id);
  }

  PropertyHandover? getHandover(String id) => handoversBox.get(id);

  // --- Ewidencja przejazdów pojazdu (karta drogowa) ---

  Box<VehicleTrip> get tripsBox => Hive.box<VehicleTrip>(_tripsBox);

  /// Wszystkie przejazdy, najnowsze pierwsze.
  List<VehicleTrip> getAllTrips() {
    final trips = tripsBox.values.toList();
    trips.sort((a, b) => b.departureTime.compareTo(a.departureTime));
    return trips;
  }

  /// Przejazdy jednego pojazdu w danym miesiącu — zawartość jednej karty.
  ///
  /// W kolejności chronologicznej, bo tak wygląda druk: pierwszy wiersz to
  /// pierwszy przejazd miesiąca.
  List<VehicleTrip> getTripsForCard({
    required String vehicleId,
    required int year,
    required int month,
  }) {
    final ofCard = tripsBox.values.where(
      (t) => t.vehicleId == vehicleId && t.year == year && t.month == month,
    );
    return TripOdometer.inChainOrder(ofCard);
  }

  /// Miesiące, w których pojazd ma jakiekolwiek przejazdy — do listy kart.
  /// Najnowsze pierwsze.
  List<({int year, int month})> getMonthsWithTrips(String vehicleId) {
    final seen = <String, ({int year, int month})>{};
    for (final t in tripsBox.values) {
      if (t.vehicleId != vehicleId) continue;
      seen['${t.year}-${t.month}'] = (year: t.year, month: t.month);
    }
    final months = seen.values.toList()
      ..sort((a, b) {
        final byYear = b.year.compareTo(a.year);
        return byYear != 0 ? byYear : b.month.compareTo(a.month);
      });
    return months;
  }

  VehicleTrip? getTrip(String id) => tripsBox.get(id);

  Future<void> addTrip(VehicleTrip trip) async {
    await tripsBox.put(trip.id, trip);
    await _rechainVehicle(trip.vehicleId);
  }

  Future<void> updateTrip(VehicleTrip trip) async {
    trip.updatedAt = DateTime.now();
    await tripsBox.put(trip.id, trip);
    await _rechainVehicle(trip.vehicleId);
  }

  Future<void> deleteTrip(String id) async {
    final trip = tripsBox.get(id);
    if (trip != null) await _tombstone(SyncKind.trip, id, SyncJson.tripToJson(trip));
    await tripsBox.delete(id);
    if (trip != null) await _rechainVehicle(trip.vehicleId);
  }

  /// Przelicza łańcuch licznika po każdej zmianie i zapisuje to, co się
  /// przesunęło.
  ///
  /// Konieczne, bo wpis dodany wstecz zmienia stan początkowy wszystkich
  /// późniejszych przejazdów tego pojazdu.
  Future<void> _rechainVehicle(String vehicleId) async {
    final changed = TripOdometer.rechain(
      tripsBox.values,
      vehicleId: vehicleId,
    );
    for (final trip in changed) {
      await tripsBox.put(trip.id, trip);
    }
  }

  /// Jednorazowe uzupełnienie ewidencji o wyjazdy sprzed jej wprowadzenia.
  ///
  /// Przejazd powstaje w chwili zapisania raportu, więc wyjazdy zapisane
  /// zanim ewidencja istniała nie mają swojego wiersza w karcie. Ta migracja
  /// domyka tę lukę — jednorazowo, bo od tego momentu nowe wyjazdy dopisują
  /// się same.
  ///
  /// Bezpieczna do powtórzenia: identyfikator przejazdu jest wyprowadzony
  /// z raportu i pojazdu, więc ponowne przejście trafia w istniejące wpisy
  /// zamiast tworzyć nowe.
  ///
  /// Zwraca liczbę dopisanych przejazdów.
  Future<int> backfillTripsFromReports({
    required String stationAddress,
  }) async {
    final processed = _backfilledReportIds;
    final existingIds = tripsBox.keys.map((k) => k.toString()).toSet();
    final affectedVehicles = <String>{};
    var added = 0;

    for (final report in reportsBox.values) {
      // Raport przerabiamy raz. Gdybyśmy przechodzili po wszystkich przy
      // każdym starcie, przejazd skasowany ręcznie wracałby po restarcie.
      if (processed.contains(report.id)) continue;
      processed.add(report.id);

      final trips = TripFromReport.build(
        report: report,
        stationAddress: stationAddress,
        resolveDriverName: _driverNameOf,
        existingVehicleIdsForReport: const {},
        createdBy: report.createdBy,
        // Znacznik z raportu, nie „teraz" — patrz komentarz w TripFromReport.
        timestamp: report.updatedAt,
      );

      for (final trip in trips) {
        if (existingIds.contains(trip.id)) continue;
        // Usunięty ręcznie — na innym telefonie albo przed reinstalacją —
        // nie może wrócić tylko dlatego, że raport jest nadal na miejscu.
        if (tombstoneOf(SyncKind.trip, trip.id) != null) continue;
        await tripsBox.put(trip.id, trip);
        affectedVehicles.add(trip.vehicleId);
        added++;
      }
    }

    for (final vehicleId in affectedVehicles) {
      await _rechainVehicle(vehicleId);
    }

    await settingsBox.put(_backfilledReportIdsKey, processed.toList());
    return added;
  }

  /// Uzgadnia istniejące przejazdy z ich raportami.
  ///
  /// Dane z raportu trafiają do przejazdu w chwili **zapisania raportu**.
  /// Wszystko, co rozjechało się wcześniej — na przykład godzina powrotu
  /// dopisana w wersji sprzed tej synchronizacji — zostawało rozjechane na
  /// zawsze, bo sama aktualizacja aplikacji niczego wstecz nie naprawia.
  /// Ten przebieg to leczy.
  ///
  /// Zmieniamy wyłącznie kolumny, których źródłem jest raport. Licznik,
  /// dysponent, minuty pracy urządzeń, uwagi i „skąd" zostają nietknięte.
  ///
  /// Zwraca liczbę uzgodnionych przejazdów.
  Future<int> reconcileTripsWithReports() async {
    final byReport = <String, Report>{
      for (final r in reportsBox.values) r.id: r,
    };

    final affectedVehicles = <String>{};
    var changed = 0;

    for (final trip in tripsBox.values.toList()) {
      final reportId = trip.reportId;
      if (reportId == null) continue;
      final report = byReport[reportId];
      if (report == null) continue;

      final updated = TripFromReport.applyReportFields(
        trip,
        report,
        resolveDriverName: _driverNameOf,
      );
      if (!updated) continue;

      await tripsBox.put(trip.id, trip);
      affectedVehicles.add(trip.vehicleId);
      changed++;
    }

    for (final vehicleId in affectedVehicles) {
      await _rechainVehicle(vehicleId);
    }
    return changed;
  }

  /// Zapis przejazdu poprawionego ręcznie w ewidencji, gdy jest powiązany
  /// z raportem wyjazdu.
  ///
  /// Dotąd synchronizacja szła tylko w jedną stronę: raport → przejazd.
  /// Godzina uzupełniona w ewidencji nie trafiała do raportu, a przy
  /// następnym starcie aplikacji uzgadnianie cofało ją po cichu do wartości
  /// z raportu — często pustej.
  ///
  /// Teraz:
  /// * godziny, które użytkownik zmienił ([touched]), wracają do raportu —
  ///   gdy [canEditReport] i przejazd należy do akcji (z dnia raportu albo
  ///   wóz wyjechał po północy nocnej akcji, fix/088) — jako godziny
  ///   zastępu tego wozu (feature/090); raport ma odjazd pierwszego
  ///   i powrót ostatniego zastępu,
  /// * zmiana godzin jednego wozu **nigdy** nie zmienia przejazdu drugiego:
  ///   jego dotychczasowe godziny zostają zamrożone jako poprawka ręczna.
  ///   Inaczej powrót jednego wozu wpisywał się jako zmyślony powrót
  ///   drugiego, który jeszcze był na akcji,
  /// * pole dotknięte w formularzu, a nadal różne od raportu, trafia do
  ///   [VehicleTrip.overriddenFields] i uzgadnianie już go nie ruszy.
  ///
  /// Godzina w raporcie nigdy nie zmienia się na pustą — brak powrotu we
  /// wszystkich przejazdach znaczy „nie wiadomo", a nie „nie wrócił".
  ///
  /// Zwraca raport, jeśli jego godziny się zmieniły — żeby ekran mógł o tym
  /// powiedzieć.
  Future<Report?> saveTripEditedByUser(
    VehicleTrip trip, {
    required Set<String> touched,
    required bool canEditReport,
  }) async {
    final reportId = trip.reportId;
    final report = reportId == null ? null : getReport(reportId);
    if (report == null) {
      // Raportu chwilowo nie ma (np. skasowany tu, a wróci z serwera) —
      // poprawki muszą przetrwać do jego powrotu.
      trip.overriddenFields = ReportLinkedField.all
          .where((f) => trip.overriddenFields.contains(f) || touched.contains(f))
          .toList();
      await updateTrip(trip);
      return null;
    }

    // Rodzeństwo mogło nie przejść uzgadniania (np. raport przyszedł przez
    // szybkie pobranie przed kreatorem) — bez tego suma godzin liczyłaby
    // się z nieaktualnych wartości.
    final siblings = tripsBox.values
        .where((t) => t.reportId == report.id && t.id != trip.id)
        .toList();
    final affectedVehicles = <String>{trip.vehicleId};
    for (final s in siblings) {
      if (TripFromReport.applyReportFields(s, report,
          resolveDriverName: _driverNameOf)) {
        await tripsBox.put(s.id, s);
        affectedVehicles.add(s.vehicleId);
      }
    }

    Report? changedReport;
    final writeBack = touched.intersection(
        {ReportLinkedField.departure, ReportLinkedField.returnTime});
    final crew = report.crewAssignments
        .where((c) => c.vehicleId == trip.vehicleId)
        .firstOrNull;
    if (canEditReport &&
        writeBack.isNotEmpty &&
        crew != null &&
        TripFromReport.tripsOfAction([trip, ...siblings],
                reportDate: report.date)
            .any((t) => t.id == trip.id)) {
      // Godziny wracają do zastępu tego wozu (feature/090), a raport ma
      // wyjazd pierwszego i powrót ostatniego zastępu. Godziny pozostałych
      // zastępów w raporcie zostają, jakie były.
      final times = CrewTimes.of(report);
      final was = times[crew.vehicleId]!;
      times[crew.vehicleId] = (
        departure: writeBack.contains(ReportLinkedField.departure)
            ? trip.departureTime
            : was.departure,
        returnTime: writeBack.contains(ReportLinkedField.returnTime)
            ? (trip.returnTime ?? was.returnTime)
            : was.returnTime,
      );

      if (CrewTimes.apply(report, times)) {
        final now = DateTime.now();
        // Zamrożenie musi być ściśle nowsze od raportu. Przy remisie inny
        // telefon, który już uzgodnił przejazd z nowym raportem (ten sam
        // stempel), nie przyjąłby zamrożenia i wpisałby cudzą godzinę.
        final frozenStamp = now.add(const Duration(milliseconds: 1));
        for (final s in siblings) {
          final frozen = TripFromReport.overridesAgainst(s, report,
                  resolveDriverName: _driverNameOf)
              .toSet()
              .intersection(
                  {ReportLinkedField.departure, ReportLinkedField.returnTime})
              .difference(s.overriddenFields.toSet());
          if (frozen.isEmpty) continue;
          s
            ..overriddenFields = [...s.overriddenFields, ...frozen]
            ..updatedAt = frozenStamp;
          await tripsBox.put(s.id, s);
        }

        report
          ..updatedAt = now
          ..syncStatus = 'local';
        await reportsBox.put(report.id, report);
        changedReport = report;
      }
    }

    final differing = TripFromReport.overridesAgainst(
      trip,
      report,
      resolveDriverName: _driverNameOf,
    ).toSet();
    final flags = trip.overriddenFields.toSet()
      ..removeAll(touched)
      ..addAll(touched.intersection(differing));
    trip.overriddenFields = ReportLinkedField.all.where(flags.contains).toList();

    // Pola niedotknięte, a nieaktualne (formularz wczytał stare wartości),
    // od razu wyrównujemy z raportem.
    TripFromReport.applyReportFields(trip, report,
        resolveDriverName: _driverNameOf);
    await tripsBox.put(trip.id, trip);

    for (final vehicleId in affectedVehicles) {
      await _rechainVehicle(vehicleId);
    }
    return changedReport;
  }

  /// Naprawia raporty, w których powrót wypada przed wyjazdem.
  ///
  /// Kreator składał godzinę powrotu zawsze z datą wyjazdu, więc akcja od
  /// 23:10 do 1:30 zapisywała się jako powrót 21 godzin **przed** wyjazdem —
  /// ujemny czas w statystykach i taka sama godzina w ewidencji. Przesuwamy
  /// o dobę według [OvernightReturn.adjust]; literówki (np. 14:50 → 14:05)
  /// zostają, żeby statystyki dalej pokazywały je jako do poprawki.
  ///
  /// Bez zmiany `updatedAt`: każde urządzenie liczy to samo, więc nie ma
  /// czego rozsyłać, a stempel „teraz" wywołałby lawinę zapisów na serwer.
  Future<int> fixOvernightReturnTimes() async {
    var fixed = 0;
    for (final report in reportsBox.values.toList()) {
      final ret = report.returnTime;
      if (ret == null) continue;
      final adjusted = OvernightReturn.adjust(report.departureTime, ret);
      if (adjusted == ret) continue;
      report.returnTime = adjusted;
      await reportsBox.put(report.id, report);
      fixed++;
    }
    return fixed;
  }

  String _driverNameOf(String firefighterId) =>
      getFirefighter(firefighterId)?.lastNameFirst ?? '';

  /// Uzupełnia „skąd" w przejazdach, które powstały, zanim jednostka miała
  /// zapisany adres remizy.
  ///
  /// Adres jest przepisywany do przejazdu w chwili jego utworzenia, więc
  /// wpisanie go w ustawieniach nie naprawiało wstecz pustej kolumny. Ruszamy
  /// wyłącznie puste pola — trasa wpisana ręcznie zostaje.
  Future<int> fillMissingRouteFrom(String stationAddress) async {
    final address = stationAddress.trim();
    if (address.isEmpty) return 0;

    var changed = 0;
    for (final trip in tripsBox.values.toList()) {
      if (trip.routeFrom.trim().isNotEmpty) continue;
      trip.routeFrom = address;
      await tripsBox.put(trip.id, trip);
      changed++;
    }
    return changed;
  }

  /// Raporty już przepisane do ewidencji.
  ///
  /// Lista, a nie pojedyncza flaga „zrobione": raporty potrafią dojść później
  /// z serwera i one też muszą trafić do ewidencji, a jednocześnie przejazd
  /// skasowany ręcznie nie może wracać przy każdym uruchomieniu.
  static const String _backfilledReportIdsKey = 'tripsBackfilledReportIds';

  Set<String> get _backfilledReportIds =>
      ((settingsBox.get(_backfilledReportIdsKey) as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();

  /// Stan licznika podpowiadany przy nowym przejeździe pojazdu.
  int? suggestedOdometerStart({
    required String vehicleId,
    required DateTime departureTime,
    String? excludeTripId,
  }) {
    return TripOdometer.previousReading(
      tripsBox.values,
      vehicleId: vehicleId,
      before: departureTime,
      excludeTripId: excludeTripId,
    );
  }

  // --- Threats ---

  Box<ThreatEntry> get threatsBox => Hive.box<ThreatEntry>(_threatsBox);

  List<ThreatEntry> getAllThreats() => threatsBox.values.toList();

  Future<void> addThreat(ThreatEntry threat) async {
    await threatsBox.put(threat.category, threat);
  }

  Future<void> initializeDefaultThreats() => ensureDefaultThreats();

  /// Uzgadnia słownik zagrożeń ze stałą listą [ThreatTypes.defaults]:
  /// - trzy stałe kategorie zawsze istnieją, z domyślnymi podtypami
  ///   w zadanej kolejności,
  /// - podtypy dodane ręcznie przez użytkownika zostają (na końcu listy),
  /// - podtypy z wycofanych list domyślnych i kategorie spoza stałej
  ///   trójki są usuwane.
  Future<void> ensureDefaultThreats() async {
    for (final entry in ThreatTypes.defaults.entries) {
      final existing = threatsBox.get(entry.key);
      final customSubtypes = existing == null
          ? const <String>[]
          : existing.subtypes
                .where(
                  (s) =>
                      !entry.value.contains(s) &&
                      !ThreatTypes.retiredSubtypes.contains(s),
                )
                .toList();
      final subtypes = [...entry.value, ...customSubtypes];
      // Zapisujemy tylko wtedy, gdy coś się faktycznie zmienia. Bez tego
      // migracja przepisywała trzy rekordy przy **każdym** starcie aplikacji
      // i po **każdym** pobraniu z Dysku, mimo że wynik był identyczny.
      if (existing != null && _sameSubtypes(existing.subtypes, subtypes)) {
        continue;
      }
      await threatsBox.put(
        entry.key,
        ThreatEntry(category: entry.key, subtypes: subtypes),
      );
    }
    final extraCategories = threatsBox.keys
        .where((k) => !ThreatTypes.defaults.containsKey(k))
        .toList();
    if (extraCategories.isNotEmpty) {
      await threatsBox.deleteAll(extraCategories);
    }
  }

  /// Czy dwie listy podtypów są identyczne co do kolejności i zawartości.
  static bool _sameSubtypes(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
