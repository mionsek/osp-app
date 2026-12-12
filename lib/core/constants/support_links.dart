/// Adres zbiórki „na kawę".
///
/// Jedno miejsce dla obu wejść — stopki ekranu głównego i sekcji „Kontakt"
/// w „O aplikacji". Pusty adres oznacza, że zbiórka nie jest uruchomiona:
/// przyciski wtedy zostają, ale mówią o tym wprost, zamiast prowadzić donikąd.
///
/// Link zewnętrzny, **nie** płatność w aplikacji — płatność wewnątrz aplikacji
/// wchodzi w regulamin rozliczeń Google, czyli dokładnie tę komplikację,
/// dla której uniknięcia zrezygnowaliśmy z reklam.
const String kCoffeeUrl = 'https://buycoffee.to/mionsek';

/// Podpis autora — ekran główny, „O aplikacji", strona i polityka prywatności.
/// Wszędzie to samo (Dawid, 27.11.2026: imię i nazwisko zamiast „mionsek";
/// „mionsek" zostaje tylko w adresach GitHub i zbiórki, bo to nazwy kont).
const String kAuthorName = 'Dawid Mionskowski';

/// Publiczny adres kontaktowy aplikacji — „Zgłoś problem", „Zaproponuj
/// usprawnienie", strona i polityka prywatności, a także e-mail dewelopera
/// w sklepie Play. Osobne konto, żeby nie pokazywać prywatnego adresu
/// autora (decyzja Dawida z 18.11.2026).
const String kContactEmail = 'raporty.osp@gmail.com';

/// Strona aplikacji i polityka prywatności (GitHub Pages z folderu `docs/`).
///
/// Sklep Play wymaga linku do polityki prywatności także w samej aplikacji,
/// nie tylko w opisie w sklepie. Po przejściu na własną domenę wystarczy
/// zmienić adres tutaj.
const String kWebsiteUrl = 'https://mionsek.github.io/osp-app/';
const String kPrivacyPolicyUrl = '${kWebsiteUrl}polityka-prywatnosci.html';

/// Wzór umowy powierzenia przetwarzania danych (art. 28 RODO), którą
/// przedstawiciel jednostki akceptuje przy zakładaniu jednostki.
const String kDpaUrl = '${kWebsiteUrl}umowa-powierzenia.html';

/// Aplikacja w Sklepie Play — przycisk „Zaktualizuj”, gdy wersja jest
/// starsza niż najniższa obsługiwana przez serwer (`config/app.minVersion`).
/// Zawsze wersja ze Sklepu, także w wersji testowej (`pl.osp.osp_app.test`
/// w Sklepie nie ma).
const String kPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=pl.osp.osp_app';

/// Regulamin aplikacji (art. 8 ustawy o świadczeniu usług drogą
/// elektroniczną) — przy logowaniu i w „O aplikacji" (docs/095).
const String kTermsUrl = '${kWebsiteUrl}regulamin.html';

/// Komunikat pokazywany, gdy zbiórka nie ma jeszcze adresu.
const String kCoffeeNotReadyMessage =
    'Zbiórka nie jest jeszcze uruchomiona — dzięki za chęci!';
