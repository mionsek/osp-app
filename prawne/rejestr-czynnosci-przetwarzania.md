# Rejestr kategorii czynności przetwarzania (art. 30 ust. 2 RODO)

Prowadzi: **Dawid Mionskowski** — podmiot przetwarzający, autor aplikacji
Raporty OSP. Kontakt: raporty.osp@gmail.com.

Dokument wewnętrzny — **nie** w `docs/` (ten folder jest publikowany jako
strona). Aktualizować przy każdej zmianie danych, dostawców albo środków
bezpieczeństwa. Wersja z 30.11.2026 (feature/092; pierwsza — docs/085).

## 1. Administratorzy, w imieniu których przetwarzam dane

Jednostki OSP, które zaakceptowały
[umowę powierzenia](../docs/umowa-powierzenia.html) w aplikacji. Lista z datą,
wersją umowy, numerem KRS (albo adresem siedziby, gdy jednostka nie ma KRS)
i osobą akceptującą jest w bazie:
`units/{jednostka}/consents` (konsola Firebase → Firestore, projekt
`osp-app-2026`). Wpis zostaje także po usunięciu jednostki — jako dowód
zawarcia umowy. W tym samym miejscu (od feature/092) zdarzenia
`type: transfer` (kto przekazał jednostkę i komu) i `type: deletionRequested`
(kto zlecił usunięcie jednostki i kiedy).

## 2. Kategorie przetwarzania

| Czynność | Dane | Gdzie |
|---|---|---|
| Przechowywanie i synchronizacja dokumentacji jednostki | ratownicy (imię, nazwisko, stopień, funkcje, termin badań — dana o zdrowiu, art. 9), pojazdy i sprzęt, wyjazdy (adresy, obsada), przekazania mienia (imię, nazwisko, adres, telefon przejmującego), przejazdy i praca sprzętu, autor wpisu | Cloud Firestore, `europe-central2` (Warszawa) |
| Członkostwo i role | adres e-mail, imię i nazwisko z konta Google, rola, data dołączenia, ostatnia synchronizacja, wersja aplikacji; lista zaproszonych | Cloud Firestore |
| Logowanie | adres e-mail, imię i nazwisko, link do zdjęcia, identyfikator konta | Firebase Authentication |
| Przekazanie jednostki | zmiana założyciela (konto), role obu osób, wpis w rejestrze; przy usunięciu konta założyciela — automatycznie na następcę | Cloud Firestore |
| Usuwanie | usunięcie konta, rekordu członka; całej jednostki — 7 dni po zleceniu przez założyciela (do tego czasu administratorzy mogą anulować), przy pierwszym połączeniu urządzenia jednostki po terminie, albo na prośbę e-mailem; znaczniki usunięcia bez treści. Przegląd zaległych usunięć raz w miesiącu — [procedury](procedury-serwera.md) | Cloud Firestore, Firebase Authentication |

## 3. Dalsi podmioty przetwarzające i przekazywanie poza EOG

- **Google Ireland Limited** — Cloud Firestore (region Warszawa), Firebase
  Authentication. Podstawa: umowa powierzenia Google (Cloud Data Processing
  Addendum) zaakceptowana w konsoli Google Cloud dla projektu `osp-app-2026`.
- Firebase Authentication może przetwarzać dane logowania poza EOG — standardowe
  klauzule umowne w umowie Google.

## 4. Środki bezpieczeństwa (art. 32)

- TLS w przesyle; szyfrowanie danych w spoczynku przez Google.
- Zasady bezpieczeństwa bazy (`firebase/firestore.rules`): dostęp tylko dla
  członków jednostki, uprawnienia według roli, tylko konta z potwierdzonym
  adresem e-mail; testy każdej roli i testy mutacyjne na emulatorze
  (`firebase/test`).
- Usunięty wpis nie zostawia treści na serwerze.
- Dostęp administracyjny (konsola Firebase / Google Cloud) tylko dla mnie;
  konto Google właściciela projektu chronione weryfikacją dwuetapową
  (**do potwierdzenia — BACKLOG**).
- Kopii zapasowych serwera nie ma (decyzja z 4.12.2026); dane jednostki są także na urządzeniach jej członków. Gdyby powstały — retencja najwyżej 30 dni.
- Naruszenie: zawiadomienie administratora (jednostki) w ciągu 36 godzin od
  stwierdzenia — na adres konta, które zaakceptowało umowę, i administratorów
  jednostki (umowa, § 6 pkt 7). Ewidencja naruszeń — w tym pliku, sekcja 5.

## 5. Ewidencja naruszeń

Brak.
