/// Akceptacja umowy powierzenia przetwarzania danych (art. 28 RODO) przez
/// przedstawiciela jednostki — przy zakładaniu jednostki (docs/085).
///
/// Jednostka OSP jest administratorem danych, które jej członkowie wpisują
/// do aplikacji; autor aplikacji przechowuje je na serwerze w jej imieniu.
/// Zapis trafia do `units/{u}/consents` razem z jednostką i zostaje tam
/// także po jej usunięciu — jako dowód zawarcia umowy.
class DpaConsent {
  /// Wersja wzoru umowy (`docs/umowa-powierzenia.html`). Zmiana treści
  /// umowy = nowa wersja.
  static const String version = '2026-12';

  final String unitName;

  /// Numer KRS jednostki — 10 cyfr; `null`, gdy jednostka go nie ma.
  final String? krs;

  /// Adres siedziby — zamiast KRS, gdy jednostka nie ma numeru (fix/088,
  /// pytanie Dawida 30.11.2026). Umowa wymaga tylko, żeby stronę dało się
  /// wskazać; nazwa z adresem to robią.
  final String? address;
  final String personName;

  /// Funkcja osoby akceptującej w jednostce, np. prezes, naczelnik.
  final String personFunction;

  const DpaConsent({
    required this.unitName,
    this.krs,
    this.address,
    required this.personName,
    required this.personFunction,
  });

  /// Numer KRS z wpisanego tekstu: same cyfry, uzupełnione zerami z przodu
  /// do 10 (`123456` → `0000123456`); `null`, gdy to nie numer KRS.
  static String? normalizeKrs(String input) {
    final digits = input.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\d{1,10}$').hasMatch(digits)) return null;
    if (int.parse(digits) == 0) return null;
    return digits.padLeft(10, '0');
  }
}
