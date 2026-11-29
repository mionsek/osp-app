import 'package:hive/hive.dart';
import 'trip_equipment_use.dart';

part 'vehicle_trip.g.dart';

/// Rodzaje przejazdów wpisywanych do ewidencji.
///
/// Odpowiadają kolumnie „Cel jazdy" na papierowej karcie drogowej, ale są
/// zamkniętą listą, żeby dało się po nich filtrować i liczyć statystyki.
/// [inny] zostawia miejsce na wszystko, czego nie przewidzieliśmy — opis
/// trafia wtedy do [VehicleTrip.purpose].
class TripPurposes {
  /// Przejazd dopisany sam z wyjazdu alarmowego. Zostaje w zapisie jako
  /// znacznik, bo znają go starsze wersje aplikacji u kolegów, ale się nie
  /// pokazuje: na ekranie i karcie stoi rodzaj zdarzenia z raportu
  /// („Pożar", „Miejscowe Zagrożenie") — [TripLabels.purpose].
  static const String alarm = 'Wyjazd alarmowy';

  /// Rodzaje zdarzeń jak w raporcie ([ThreatTypes.categories]) — do wyboru
  /// przy przejeździe wpisanym bez raportu (Dawid, 18.11.2026: „Wyjazd
  /// alarmowy" tak nie może być, musi być Pożar albo Miejscowe Zagrożenie).
  static const String localThreat = 'Miejscowe Zagrożenie';
  static const String fire = 'Pożar';
  static const String falseAlarm = 'Fałszywy Alarm';

  static const String economic = 'Wyjazd gospodarczy';
  static const String refuelling = 'Tankowanie';
  static const String training = 'Ćwiczenia';

  /// Inspekcja gotowości operacyjnej (IGO) — niezapowiedziana kontrola
  /// jednostki przez komendę powiatową PSP, często z wyjazdem (Dawid,
  /// 29.11.2026).
  static const String inspection = 'Inspekcja gotowości operacyjnej';
  static const String service = 'Przegląd / naprawa';
  static const String other = 'Inny';

  /// Cele do wyboru w formularzu — bez [alarm].
  static const List<String> all = [
    localThreat,
    fire,
    falseAlarm,
    economic,
    refuelling,
    training,
    inspection,
    service,
    other,
  ];

  /// Wyjazdy do zdarzeń — znacznik z raportu i rodzaje zdarzeń.
  static bool isAlarm(String purpose) =>
      purpose == alarm ||
      purpose == localThreat ||
      purpose == fire ||
      purpose == falseAlarm;
}

/// Grupy kolumn przejazdu, których źródłem jest raport z wyjazdu alarmowego.
///
/// Grupy, a nie pojedyncze pola, bo niektóre pola zmieniają się tylko razem:
/// data i godzina odjazdu to jedna chwila, a kierowca to para id + nazwisko.
class ReportLinkedField {
  static const String departure = 'departure';
  static const String returnTime = 'return';
  static const String routeTo = 'routeTo';
  static const String driver = 'driver';

  static const List<String> all = [departure, returnTime, routeTo, driver];
}

/// Jeden przejazd pojazdu — dwa wiersze miesięcznej karty drogowej.
///
/// Karta to nie osobny byt, tylko widok: para *pojazd + miesiąc* nad zbiorem
/// przejazdów. Dzięki temu nie trzeba niczego „zakładać" na początku miesiąca
/// ani „zamykać" na końcu.
///
/// Wypełniona karta Kielna (zdjęcie z 7.08.2026, wyjaśnione przez Dawida
/// 5.11.2026) ma na każdy wyjazd **dwa wiersze**: „OSP – Kielno · MZ"
/// (odjazd z remizy, przyjazd na miejsce) i „Kielno – OSP · Powrót" (wyjazd
/// z miejsca, przyjazd do remizy). Wcześniej zakładaliśmy jeden wiersz na
/// całą jazdę — tak wyglądały puste druki z trzech gmin. Pobyt na miejscu
/// ([sceneArrivalTime], [sceneOdometer], [sceneDepartureTime]) jest
/// opcjonalny: nieznany zostaje na wydruku pusty.
@HiveType(typeId: 7)
class VehicleTrip extends HiveObject {
  @HiveField(0)
  String id;

  /// Pojazd, którego dotyczy przejazd (Vehicle.id). Wyznacza kartę.
  @HiveField(1)
  String vehicleId;

  /// Data przejazdu — kolumna 1. Wyznacza miesiąc karty.
  @HiveField(2)
  DateTime date;

  /// Nazwisko dysponenta — kolumna 2. Osoba, która zadysponowała pojazd.
  @HiveField(3)
  String dispatcherName;

  /// Trasa „skąd" — pierwsza połowa kolumny 3. Domyślnie siedziba jednostki.
  @HiveField(4)
  String routeFrom;

  /// Trasa „dokąd" — druga połowa kolumny 3.
  @HiveField(5)
  String routeTo;

  /// Cel jazdy — kolumna 4. Jedna z [TripPurposes.all] albo
  /// [TripPurposes.alarm] przy przejeździe z raportu.
  @HiveField(6)
  String purpose;

  /// Kierowca — kolumna 5. Trzymamy nazwisko, a nie tylko id ratownika, bo
  /// karta bywa wypełniana za kogoś spoza kartoteki, a druk i tak wymaga
  /// wpisanego nazwiska.
  @HiveField(7)
  String driverName;

  /// Powiązanie z kartoteką ratowników, gdy kierowca z niej pochodzi.
  @HiveField(8)
  String? driverId;

  /// Godzina odjazdu — kolumna 6 (pełna data i godzina).
  @HiveField(9)
  DateTime departureTime;

  /// Godzina przyjazdu — kolumna 8. `null`, gdy pojazd jeszcze nie wrócił.
  @HiveField(10)
  DateTime? returnTime;

  /// Stan licznika przy odjeździe — kolumna 7.
  ///
  /// Normalnie **nie jest wpisywany ręcznie**: to stan po poprzednim
  /// przejeździe tego pojazdu, podstawiany przez [odometerStartFor].
  /// Kierowca oddaje kartę często w środku akcji, więc licznik notuje dopiero
  /// po powrocie do jednostki — i ten stan staje się stanem przed następnym
  /// wyjazdem.
  @HiveField(11)
  int? odometerStart;

  /// Stan licznika przy przyjeździe — kolumna 9. Jedyna liczba, o którą
  /// aplikacja pyta przy zwykłym przejeździe.
  @HiveField(12)
  int? odometerEnd;

  /// Czy [odometerStart] został wpisany ręcznie, zamiast wynikać z łańcucha.
  ///
  /// Potrzebne, bo jeden pominięty przejazd rozjeżdża licznik do końca
  /// miesiąca — musi istnieć sposób, żeby wpisać stan faktyczny i nie dać
  /// aplikacji nadpisać go z powrotem.
  @HiveField(13)
  bool odometerStartManual;

  /// Minuty pracy urządzeń specjalnych (autopompa, agregat) — kolumna 10.
  @HiveField(14)
  int? specialEquipmentMinutes;

  /// Uwagi własne — nie mają odpowiednika na druku.
  @HiveField(15)
  String? notes;

  /// Powiązanie z wyjazdem alarmowym (Report.id), gdy przejazd powstał
  /// automatycznie po zapisaniu raportu.
  @HiveField(16)
  String? reportId;

  @HiveField(17)
  DateTime createdAt;

  @HiveField(18)
  DateTime updatedAt;

  /// E-mail autora wpisu — decyduje, kto może go edytować (autor lub admin).
  @HiveField(19)
  String createdBy;

  /// Status synchronizacji: 'local', 'queued', 'sent'.
  @HiveField(20)
  String syncStatus;

  /// Kolumna „Dodatki*" z druku karty drogowej.
  ///
  /// Na papierze to wolna rubryka na dopiski wpływające na rozliczenie
  /// (np. dodatek zimowy). Trzymamy ją jako tekst, bo druk nie narzuca
  /// formatu, a zgadywanie reguły naliczania byłoby wróżeniem.
  @HiveField(21, defaultValue: '')
  String extras;

  /// Kolumna „Praca silnika na postoju min." — osobna od minut pracy
  /// urządzeń specjalistycznych, bo w rozliczeniu ma własną normę
  /// (litry na minutę) i własną pozycję.
  @HiveField(22)
  int? idleMinutes;

  /// Rozbicie pracy urządzeń specjalnych na poszczególne urządzenia.
  ///
  /// Zastępuje samo [specialEquipmentMinutes], które pozwalało wpisać liczbę
  /// minut, ale nie **czego** dotyczy — przez co rubryka była w praktyce
  /// nie do użycia i ludzie wpisywali „autopompa 2h" w uwagach.
  @HiveField(23, defaultValue: <TripEquipmentUse>[])
  List<TripEquipmentUse> equipmentUse;

  /// Pola pochodzące z raportu, które ktoś poprawił ręcznie w ewidencji —
  /// wartości z [ReportLinkedField].
  ///
  /// Uzgadnianie z raportem (przy starcie i po każdym pobraniu z serwera) ich
  /// nie nadpisuje. Bez tego godzina czy kierowca poprawione w przejeździe
  /// wracały po cichu do wartości z raportu przy następnym uruchomieniu.
  @HiveField(24, defaultValue: <String>[])
  List<String> overriddenFields;

  /// Przyjazd na miejsce — „Przyjazdy, godz." wiersza wyjazdu.
  @HiveField(25)
  DateTime? sceneArrivalTime;

  /// Stan licznika na miejscu — „Przyjazdy, stan licznika" wiersza wyjazdu
  /// i „Odjazdy, stan licznika" wiersza „Powrót".
  @HiveField(26)
  int? sceneOdometer;

  /// Wyjazd z miejsca w drogę powrotną — „Odjazdy, godz." wiersza „Powrót".
  @HiveField(27)
  DateTime? sceneDepartureTime;

  VehicleTrip({
    required this.id,
    required this.vehicleId,
    required this.date,
    this.dispatcherName = '',
    this.routeFrom = '',
    this.routeTo = '',
    this.purpose = TripPurposes.economic,
    this.driverName = '',
    this.driverId,
    required this.departureTime,
    this.returnTime,
    this.odometerStart,
    this.odometerEnd,
    this.odometerStartManual = false,
    this.specialEquipmentMinutes,
    this.notes,
    this.reportId,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy = '',
    this.syncStatus = 'local',
    this.extras = '',
    this.idleMinutes,
    List<TripEquipmentUse>? equipmentUse,
    List<String>? overriddenFields,
    this.sceneArrivalTime,
    this.sceneOdometer,
    this.sceneDepartureTime,
  })  : equipmentUse = equipmentUse ?? <TripEquipmentUse>[],
        overriddenFields = overriddenFields ?? <String>[];

  /// Rok i miesiąc, do którego przejazd należy — klucz karty.
  int get year => date.year;
  int get month => date.month;

  /// Przejechane kilometry, gdy znane są oba stany licznika.
  ///
  /// `null` zamiast 0, żeby „jeszcze nie wiadomo" nie wyglądało jak
  /// „przejechano zero kilometrów" w podsumowaniu miesiąca.
  int? get distance {
    final start = odometerStart;
    final end = odometerEnd;
    if (start == null || end == null) return null;
    return end - start;
  }

  /// Czy przejazd jest domknięty — wrócił i ma zapisany licznik.
  bool get isClosed => returnTime != null && odometerEnd != null;

  /// Czy dane licznika są wewnętrznie sprzeczne (stan po < stan przed).
  ///
  /// Nie blokujemy zapisu takiego przejazdu — ostrzegamy. Papierowa karta
  /// jest dokumentem źródłowym i czasem trzeba w aplikacji odwzorować to,
  /// co ktoś już wpisał długopisem.
  bool get hasOdometerConflict {
    final d = distance;
    return d != null && d < 0;
  }

  /// Licznik na miejscu poza zakresem „przed wyjazdem – po powrocie" —
  /// ostrzeżenie jak przy [hasOdometerConflict], bez blokady.
  bool get hasSceneOdometerConflict =>
      sceneOdometerOutOfRange(sceneOdometer, odometerStart, odometerEnd);

  /// Licznik na miejscu, którego nikt nie wpisał: połowa drogi, a przy
  /// nieparzystej liczbie kilometrów w dół (Dawid, 18.11.2026 — 1200 i 1221
  /// dają 1210). `null`, gdy brakuje któregoś stanu albo są sprzeczne.
  static int? halfwayOdometer(int? start, int? end) {
    if (start == null || end == null || end < start) return null;
    return start + (end - start) ~/ 2;
  }

  /// To samo dla wartości jeszcze niezapisanych — formularz przejazdu.
  static bool sceneOdometerOutOfRange(int? scene, int? start, int? end) {
    if (scene == null) return false;
    return (start != null && scene < start) || (end != null && scene > end);
  }

  /// Łączny czas pracy urządzeń specjalnych — kolumna 10 karty drogowej.
  ///
  /// Na druku jest jedna liczba, więc sumujemy rozbicie. Gdy rozbicia nie ma,
  /// bierzemy starą wartość [specialEquipmentMinutes] — przejazdy zapisane
  /// przed wprowadzeniem listy urządzeń mają tylko ją i nie mogą przez to
  /// zniknąć z wydruku.
  int get totalEquipmentMinutes {
    if (equipmentUse.isEmpty) return specialEquipmentMinutes ?? 0;
    return equipmentUse.fold(0, (sum, e) => sum + e.minutes);
  }

  /// Trasa w formacie z druku: „skąd – dokąd".
  String get routeLabel {
    final from = routeFrom.trim();
    final to = routeTo.trim();
    if (from.isEmpty && to.isEmpty) return '';
    if (from.isEmpty) return to;
    if (to.isEmpty) return from;
    return '$from – $to';
  }
}
