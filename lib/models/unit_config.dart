import 'package:hive/hive.dart';

part 'unit_config.g.dart';

@HiveType(typeId: 5)
class UnitConfig extends HiveObject {
  @HiveField(0)
  String namePrefix;

  @HiveField(1)
  String locality;

  @HiveField(2)
  bool onboardingCompleted;

  @HiveField(3)
  bool isAdmin;

  @HiveField(4, defaultValue: '')
  String ownerEmail;

  /// Adres MAC sparowanej drukarki termicznej Bluetooth (eksperymentalne).
  @HiveField(5)
  String? btPrinterMac;

  /// Nazwa sparowanej drukarki Bluetooth, do wyświetlenia w ustawieniach.
  @HiveField(6)
  String? btPrinterName;

  /// Pełna nazwa jednostki wpisana ręcznie, np. „Ochotnicza Straż Pożarna
  /// w Kielnie". Wprowadzona, bo sklejanie prefiksu z miejscownikiem dawało
  /// niepoprawne gramatycznie „Ochotnicza Straż Pożarna Kielno" — polska
  /// odmiana nazw miejscowości nie da się sensownie zautomatyzować.
  ///
  /// Puste/`null` oznacza starą konfigurację — wtedy nazwę składamy po
  /// staremu z [namePrefix] i [locality].
  @HiveField(7)
  String? unitFullName;

  /// Ulica i numer siedziby jednostki, np. „Oliwska 12”.
  ///
  /// Razem z [locality] składa się na adres remizy, od której zaczyna się
  /// większość przejazdów. Trzymane osobno od miejscowości, bo miejscowość
  /// jest potrzebna sama — trafia do stopki „Miejscowość… dnia…” na drukach.
  ///
  /// Puste oznacza konfigurację sprzed wprowadzenia pola — wtedy jako adres
  /// siedziby wystarcza sama miejscowość.
  @HiveField(8, defaultValue: '')
  String unitStreet;

  /// E-mail stanowiska kierowania (PSK/MSK), do którego idzie raport
  /// z wyjazdu (feature/108). Wpisuje administrator; trafia do całej
  /// jednostki. Puste — bez wysyłki e-mailem.
  @HiveField(9, defaultValue: '')
  String pskEmail;

  /// Dodatkowi odbiorcy raportu (np. gmina) — adresy po przecinku, najwyżej
  /// pięć. Idą „do wiadomości”, a bez adresu PSK —
  /// jako główni odbiorcy.
  @HiveField(10, defaultValue: '')
  String extraEmails;

  /// Ile egzemplarzy potwierdzenia udziału drukować (1 albo 2) — ustawienie
  /// telefonu, jak drukarka; nie idzie na serwer. Plik do wysłania ma zawsze
  /// jeden egzemplarz (Dawid, 22.12.2026).
  @HiveField(11, defaultValue: 1)
  int reportCopies;

  /// Ile egzemplarzy przekazania mienia drukować — domyślnie 2: papier
  /// dostają i odbiorca mienia, i straż.
  @HiveField(12, defaultValue: 2)
  int handoverCopies;

  /// Potwierdzenie udziału: osobna karta na każdy wóz. Domyślnie wszystkie
  /// wozy są na jednej (Dawid, 22.12.2026). Dotyczy druku i pliku do
  /// wysłania; ustawienie telefonu, nie idzie na serwer.
  @HiveField(13, defaultValue: false)
  bool separateCrewCards;

  UnitConfig({
    this.namePrefix = 'Ochotnicza Straż Pożarna',
    this.locality = '',
    this.onboardingCompleted = false,
    this.isAdmin = true,
    this.ownerEmail = '',
    this.btPrinterMac,
    this.btPrinterName,
    this.unitFullName,
    this.unitStreet = '',
    this.pskEmail = '',
    this.extraEmails = '',
    this.reportCopies = 1,
    this.handoverCopies = 2,
    this.separateCrewCards = false,
  });

  String get fullName {
    final custom = unitFullName?.trim();
    if (custom != null && custom.isNotEmpty) return custom;
    if (locality.isEmpty) return namePrefix;
    return '$namePrefix $locality';
  }

  /// Adres siedziby do wstawienia jako „Skąd” w ewidencji przejazdów.
  ///
  /// Pusty, gdy nie podano nawet miejscowości — wtedy pole zostaje puste
  /// do ręcznego wpisania, zamiast podpowiadać zmyśloną wartość.
  String get stationAddress {
    final city = locality.trim();
    final street = unitStreet.trim();
    if (city.isEmpty) return street;
    if (street.isEmpty) return city;
    return '$city, $street';
  }

  UnitConfig copyWith({
    String? namePrefix,
    String? locality,
    bool? onboardingCompleted,
    bool? isAdmin,
    String? ownerEmail,
    String? btPrinterMac,
    String? btPrinterName,
    String? unitFullName,
    String? unitStreet,
    String? pskEmail,
    String? extraEmails,
    int? reportCopies,
    int? handoverCopies,
    bool? separateCrewCards,
  }) {
    return UnitConfig(
      namePrefix: namePrefix ?? this.namePrefix,
      locality: locality ?? this.locality,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isAdmin: isAdmin ?? this.isAdmin,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      btPrinterMac: btPrinterMac ?? this.btPrinterMac,
      btPrinterName: btPrinterName ?? this.btPrinterName,
      unitFullName: unitFullName ?? this.unitFullName,
      unitStreet: unitStreet ?? this.unitStreet,
      pskEmail: pskEmail ?? this.pskEmail,
      extraEmails: extraEmails ?? this.extraEmails,
      reportCopies: reportCopies ?? this.reportCopies,
      handoverCopies: handoverCopies ?? this.handoverCopies,
      separateCrewCards: separateCrewCards ?? this.separateCrewCards,
    );
  }
}
