# Procedury na serwerze (konsola Firebase)

Dokument wewnętrzny — **nie** w `docs/`. Dla właściciela projektu Firebase
`osp-app-2026` (Dawid Mionskowski). Wszystko robi się w konsoli: Firebase →
Firestore Database → Dane. Wersja z 30.11.2026 (feature/092).

Zasady bezpieczeństwa dotyczą aplikacji, nie konsoli — w konsoli da się
zmienić wszystko, więc każdą zmianę robić ostrożnie i zapisać w rejestrze
(`units/{jednostka}/consents`, punkt 4).

## 1. Ręczne przekazanie jednostki (założyciel nieosiągalny)

Kiedy: założyciel zgubił konto, odszedł bez przekazania jednostki i nie
odpowiada, a jednostka ma działać dalej.

**Najpierw sprawdzić, kto prosi.** Prośba ma przyjść od zarządu jednostki —
najlepiej pismo (skan) podpisane przez prezesa albo dwóch członków zarządu,
z nazwą jednostki, numerem KRS (albo adresem siedziby) i adresem e-mail konta,
na które ma przejść jednostka. To konto musi już być członkiem jednostki
(dołączyło w aplikacji).

Kroki:

1. `units` → znaleźć jednostkę (pole `name`, `inviteCode`).
2. W podkolekcji `members` znaleźć rekord nowego założyciela (pole `email`)
   — jego identyfikator dokumentu to `uid`.
3. W dokumencie jednostki ustawić:
   - `ownerUid` = `uid` nowego założyciela,
   - `ownerEmail` = jego `email` (dokładnie jak w rekordzie członka),
   - `sharedOwner` = `true`, jeśli to wspólne konto jednostki (rola
     `shared`), inaczej `false`.
4. W `members`: nowemu założycielowi `role` = `owner`; dawnemu — `admin`
   (albo usunąć jego rekord, jeśli ma stracić dostęp).
5. W `consents` dodać dokument: `type` = `transfer`, `toEmail` = adres nowego
   założyciela, `email` = `raporty.osp@gmail.com`, `uid` = `konsola`,
   `acceptedAt` = bieżący czas (typ timestamp), `appVersion` = `konsola`.
6. Odpisać jednostce, że zmiana jest zrobiona. Telefony zobaczą nowego
   założyciela przy następnej synchronizacji.

## 2. Zaległe usunięcia jednostek — raz w miesiącu

Aplikacja usuwa jednostkę 7 dni po zleceniu, ale robi to dopiero urządzenie
jednostki, które połączy się po terminie. Jeśli żadne się nie połączy, dane
zostają. Umowa powierzenia (§ 6 pkt 8) obiecuje usunięcie w ciągu 30 dni od
zakończenia umowy — stąd przegląd.

1. `units` → filtr: `deleteRequestedAt` jest ustawione i starsze niż 7 dni.
2. Dla każdej takiej jednostki usunąć dokument jednostki razem z
   podkolekcjami (w konsoli: „Usuń dokument" → zaznaczyć usuwanie
   podkolekcji) **z wyjątkiem `consents`** — rejestr zostaje jako dowód
   umowy. Najprościej: najpierw usunąć podkolekcje `members`, `invites`,
   `reports`, `handovers`, `trips`, `equipmentWork`, `firefighters`,
   `vehicles`, `equipment`, `threatTypes`, potem sam dokument jednostki.
3. Usunąć kod: `inviteCodes/{inviteCode}`.

## 3. Usunięcie jednostki na prośbę e-mailem

Jak w punkcie 2, po sprawdzeniu, kto prosi (jak w punkcie 1). Gdy jednostka
dalej z aplikacji korzysta, a prosi tylko jedna osoba — najpierw zapytać
pozostałych administratorów.

## 4. Zapis w rejestrze

Każdą zmianę z punktów 1–3 zapisać w `units/{jednostka}/consents` (dopóki
jednostka istnieje) i krótko w `prawne/rejestr-czynnosci-przetwarzania.md`,
jeśli dotyczyła naruszenia albo nietypowej prośby.
