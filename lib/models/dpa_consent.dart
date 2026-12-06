/// Akceptacja umowy powierzenia przetwarzania danych (art. 28 RODO) przez
/// przedstawiciela jednostki — przy zakładaniu jednostki (docs/085).
///
/// Jednostka OSP jest administratorem danych, które jej członkowie wpisują
/// do aplikacji; autor aplikacji przechowuje je na serwerze w jej imieniu.
/// Zapis trafia do `units/{u}/consents` razem z jednostką i zostaje tam
/// także po jej usunięciu — jako dowód zawarcia umowy.
///
/// Pola to dowód, z kim zawarto umowę i kto ją zaakceptował — żadnego nie
/// wymaga RODO wprost. Od fix/096 (Dawid 6.12.2026: „możesz uprościć”):
/// adres siedziby zawsze, KRS nieobowiązkowy, bez funkcji w jednostce.
class DpaConsent {
  /// Wersja wzoru umowy (`docs/umowa-powierzenia.html`). Zmiana treści
  /// umowy = nowa wersja.
  static const String version = '2026-12-06';

  final String unitName;

  /// Adres siedziby — razem z nazwą wskazuje, z którą jednostką zawarto
  /// umowę (nazwy OSP się powtarzają).
  final String address;

  /// Numer KRS jednostki — 10 cyfr; `null`, gdy go nie podano.
  final String? krs;

  /// Kto zaakceptował umowę — przy wspólnym koncie jednostki adres e-mail
  /// konta tego nie mówi.
  final String personName;

  const DpaConsent({
    required this.unitName,
    required this.address,
    this.krs,
    required this.personName,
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
