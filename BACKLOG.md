# OSP App — Backlog

## Zrobione (feature/002)
- [x] Google Sign-In + OAuth
- [x] Tworzenie jednostki z kodem zaproszenia
- [x] Dołączanie do jednostki kodem
- [x] Auto-sync co 5 minut + przy zmianie połączenia
- [x] Naprawiono: crew assignment — automatyczne tworzenie ratowników przy wpisaniu ręcznym
- [x] Naprawiono: adres — limity znaków (miejscowość 50, ulica 100)
- [x] Naprawiono: report detail — brak nawigacji do menu głównego
- [x] Naprawiono: ustawienia — potencjalne zawieszanie się

## Zrobione (feature/003-ux-polish)
- [x] Liczba ratowników na ekranie głównym: `Ratownicy (n)`
- [x] Walidacja składu zastępu: ostrzeżenie + pop-up gdy brak kierowcy/dowódcy lub <3 osoby
- [x] Ikona fałszywego alarmu: `Icons.block` na szarym tle
- [x] Ikona miejscowego zagrożenia: żółte tło (`#F9A825`)
- [x] Potwierdzenie zapisu raportu: SnackBar z info o sync
- [x] Naprawiono: case matching ikon zagrożeń (wielkie/małe litery)
- [x] Naprawiono: getNextReportNumber — szuka max numeru zamiast count+1
- [x] Naprawiono: ustawienia — layout crash (RenderFlex overflow)
- [x] Drive: unit_config.json w config/, threat_types.json zamiast threats.json

## Zrobione (feature/004-multi-account)
- [x] Nowy onboarding: wybór ścieżki (Utwórz/Dołącz) na ekranie powitalnym — bez logowania
- [x] Wybór konta Google: jednostki [zalecane] / prywatne / tryb offline
- [x] Ścieżka dołączania: logowanie Google przed kodem zaproszenia
- [x] Badge "zalecane" na karcie wyboru konta

## Zrobione (feature/005-info-and-feedback)
- [x] Ekran "O aplikacji" (`/info`): opis, instrukcja użytkowania, wersja (dynamiczna), autor
- [x] Kontakt: zgłoszenie problemu / propozycja usprawnienia (mailto:)
- [x] Kafelek "O aplikacji" na ekranie głównym
- [x] Ustawienia: dynamiczna wersja (package_info_plus) + link "Więcej o aplikacji"

## Zrobione (feature/006-badania-lekarskie)
- [x] **Ważność badań lekarskich strażaka**: Opcjonalne pole daty ważności badań lekarskich przy dodawaniu/edycji strażaka (DatePicker, placeholder daty, kolor statusu)
- [x] **Ostrzeżenie przy tworzeniu wyjazdu**: Status badań lekarskich widoczny dla każdego pola w kroku Zastępy
- [x] **Wizualna informacja na liście strażaków**: Ikony funkcji (kierowca, dowódca, KPP) + status badań pod nazwiskiem, klikalne z wyjaśnieniem
- [x] **Doprecyzowanie etykiet uprawnień w zastępach**: `✓`/`✗` tylko dla danej roli pola, `✓ KPP` opcjonalnie, status badań dla każdego
- [x] **Naprawiono: overflow na ekranie głównym** (RenderFlex — Spacer → SingleChildScrollView)

## Zrobione (feature/007-monetization)
- [x] Integracja AdMob (`google_mobile_ads`)
- [x] Baner reklamowy na ekranie głównym, liście wyjazdów, ratowników i pojazdów
- [x] **NIE** wyświetlać reklam w: kroku dodawania wyjazdu, ekranie szczegółów raportu
- [x] Hardcoded wyłączenie reklam dla konta `ospkielno@gmail.com` — sprawdzanie `ownerEmail` zapisanego z Drive (`unit_config.json`)
- [x] In-app purchase „Wyłącz reklamy" (`remove_ads`) — jednorazowy zakup, sekcja Premium w Ustawieniach, możliwość przywrócenia zakupów
- [x] ~~TODO przed publikacją: prawdziwe ID AdMob~~ — nieaktualne, reklamy usunięte w feature/030
- [x] ~~TODO przed publikacją: produkt `remove_ads` w Play Console~~ — nieaktualne, płatności usunięte w feature/030

## Zrobione (feature/008-logo)
- [x] Logo aplikacji — ikony launchera we wszystkich rozdzielczościach Android (mdpi/hdpi/xhdpi/xxhdpi/xI fouatnik+płomień)

## Zrobione (feature/009-app-name)
- [x] Zmiana nazwy wyświetlanej aplikacji z `osp_app` na **„Wyjazdy OSP"** (`android:label` w AndroidManifest.xml)

## Zrobione (feature/010-deduplikacja)
- [x] Pull raportów z Drive przed otwarciem kreatora nowego wyjazdu — numer `max+1` oparty na aktualnych danych z Drive
- [x] Wykrywanie duplikatów numerów wyjazdów po każdym sync — pomarańczowy SnackBar z listą kolizji
- [x] Brak auto-renumeracji — użytkownik decyduje co zrobić z duplikatem

## Zrobione (feature/011-printing)
- [x] Generowanie PDF A5 (148×210 mm) z polskimi znakami (OpenSans via PdfGoogleFonts)
- [x] Layout zgodny z formularzem KP PSP „Potwierdzenie udziału sił i środków podmiotu ratowniczego w działaniu ratowniczym"
  - Nagłówek: nazwa jednostki + pole `nr ewidencyjny zdarzenia` w ramce
  - Wiersz daty z podkreślonymi polami + godziny od/do
  - Wiersz adresu z pełną podkreśloną linią + zagrożenie/podkategoria
  - Tabela 5 kolumn: Lp. / Podmiot / Osoby / Czas udziału / Uwagi
  - Liczba pojazdów i strażaków w ramkach, podpis, przypisy `*` i `**`
  - Dwa egzemplarze (2 strony A5) w jednym dokumencie
- [x] Drukowanie przez Android PrintManager (Mopria/WiFi) + udostępnianie/wysyłanie PDF
- [x] Zmiana kolejności pól w kreatorze raportu: Zagrożenie → Rodzaj zagrożenia → Opis miejsca zdarzenia

## Zrobione (feature/012-statystyki-wyjazdow)
- [x] Osobny kafelek „Statystyki" na ekranie głównym (fioletowy, `/statistics`)
- [x] Filtr roku (domyślnie bieżący rok), dropdown z dostępnymi latami
- [x] Statystyki strażaków: lista posortowana malejąco wg liczby wyjazdów, strażacy z 0 ukryci, medale dla Top 3
- [x] Statystyki kategorii zagrożeń: Pożar / Miejscowe zagrożenie / Fałszywy alarm + łącznie
- [x] Łączny czas działań ratowniczych (suma returnTime − departureTime)
- [x] Ostrzeżenie o raportach bez uzupełnionego czasu zakończenia (czas = 0, lista numerów)
- [x] Drukowanie i udostępnianie PDF statystyk A4 — spójne przyciski z ekranem szczegółów raportu
- [x] Refaktor `PdfService`: wydzielono `_layoutPdf` / `_sharePdf` — zero duplikacji logiki druku
- [x] 9 nowych testów jednostkowych `computeYearStats` (łącznie 44 testy, wszystkie zielone)

## Zrobione (feature/013-druk-a4-podwojny)
- [x] **Druk 2× A5 na jednej kartce A4 (poziomo)** — dwa egzemplarze formularza KP PSP obok siebie + przerywana linia cięcia pośrodku; kartkę przecina się po wydruku
- [x] Refaktor `_buildPdf`: wydzielony `buildCopy()`, jedna strona A4 landscape zamiast dwóch stron A5
- [x] Usunięto `assets/references/` z pubspec — skan wzoru formularza nie był używany w runtime, niepotrzebnie powiększał APK
- [x] Usunięto martwy kod: nieużywana funkcja `buildDb` w `test/deduplication_test.dart`
- **Decyzja sprzętowa**: zamiast drukarki termicznej (Xprinter XP-P442B, ESC/POS) — zwykła drukarka atramentowa z Wi-Fi Direct/Mopria (np. Canon PIXMA TS3550i, ~300 zł). Zero zmian w flow druku (Mopria), zwykły papier, wydruk nie blaknie (dokumentacja archiwalna). Plan integracji ESC/POS porzucony.

## Zrobione (feature/014-kategorie-i-layout)
- [x] **Zamknięta lista kategorii zagrożeń** w stałej kolejności: Miejscowe Zagrożenie → Pożar → Fałszywy Alarm; usunięto możliwość dodawania własnych kategorii
- [x] **Nowe podkategorie**: MZ — Kolizja, Wypadek, Plama ropopochodna, Powalone drzewo, Zalana posesja; Pożar — Pożar budynku, Pożar samochodu, Pożar sadzy w kominie, Pożar lasu; obie listy z opcją „Inne — dodaj własne"
- [x] **Migracja słownika** (`ensureDefaultThreats`): przy starcie aplikacji i po sync pull — nowe listy domyślne, podtypy własne użytkownika zachowane, wycofane domyślne i kategorie spoza trójki usuwane
- [x] **Layout PDF wg szkicu** (`assets/references/potwierdzenie_udzial_w_dzialaniu.png`): kratki na znaki numeru ewidencyjnego, kropkowane linie pól, tytuł „udziału w działaniu ratowniczym w dniu…", tabela dopełniana pustymi wierszami (min 10), wysunięte przypisy `*`/`**`
- [x] **Zmiana nazwy aplikacji na „Raporty OSP"** (AndroidManifest, MaterialApp, ekran „O aplikacji", pubspec, web)
- [x] Ekran „O aplikacji": dodano sekcję „Statystyki" w instrukcji, tematy maili kontaktowych zmienione na „Raporty OSP — …"

## Zrobione (fix/029-poprawki-ewidencji)
Druga tura poprawek po testach Wojtka — tym razem na wersji 1.1.0, więc były to realne błędy, a nie brak aktualizacji.
- [x] **Miejscowość w stopce przekazania nie nadążała za źródłem adresu** — moje własne zabezpieczenie z fix/027 („aktualizuj tylko gdy pole puste") chroniło ręczny wpis, ale przy okazji blokowało każdą kolejną aktualizację: po pobraniu adresu z GPS albo po zmianie powiązanego wyjazdu w stopce zostawała **poprzednia** miejscowość. Rozwiązane rozróżnieniem, czy wartość wpisał człowiek, czy podstawiła ją aplikacja — ręczny wpis jest chroniony, automatyczny idzie za zmianą źródła. Świadome kliknięcie „Wstaw adres z GPS" nadpisuje nawet wpis ręczny, bo to wyraźna prośba o adres stąd
- [x] **Godzina powrotu dopisana w starszej wersji nigdy nie trafiała do ewidencji** — synchronizacja raport → przejazd z fix/027 działa wyłącznie w momencie **zapisania raportu**, więc dane rozjechane wcześniej zostawały rozjechane na zawsze; sama aktualizacja aplikacji niczego nie leczyła. Dodane uzgadnianie przy starcie aplikacji i po każdym pobraniu z Dysku (`reconcileTripsWithReports`), zmieniające wyłącznie kolumny pochodzące z raportu
- [x] **„Skąd" zostawało puste w przejazdach sprzed wpisania adresu jednostki** — adres remizy jest przepisywany do przejazdu przy jego tworzeniu, więc uzupełnienie go w ustawieniach nie naprawiało wstecz istniejących wpisów. Dodane `fillMissingRouteFrom`, wywoływane przy starcie, po synchronizacji i zaraz po zapisaniu adresu w ustawieniach. Rusza **wyłącznie puste** pola — trasa wpisana ręcznie zostaje
- [x] **Trasa pionowo zamiast poziomo** — „Kielno, Oliwska 12" nie mieści się w połowie szerokości telefonu, oba pola urywały tekst. Teraz jedno pod drugim, na pełną szerokość, ze strzałką w dół między nimi
- [x] **Dysponent wybierany z załogi zastępu** — lista rozwijana z osób z powiązanego wyjazdu alarmowego, **dowódca pierwszy i podpowiadany domyślnie**, bo to on w praktyce dysponuje pojazdem. Pozycja „Inna osoba…" odsłania zwykłe pole, bo dysponować może ktoś spoza zastępu (dyżurny, naczelnik). Przy przejazdach gospodarczych, gdzie nie ma z czego wybierać, pole zostaje zwykłym wpisem

## Zrobione (fix/027-poprawki-po-testach)
Poprawki po testach Wojtka na telefonie.
- [x] **Kierowca i dowódca kopiowali się do drugiego pojazdu** — najgroźniejszy z listy. Dane były poprawne, ale pole pokazywało tekst z poprzedniego zastępu: przełączenie pojazdu nie zmienia struktury drzewa widgetów, więc Flutter zachowywał stan pola razem z wpisanym nazwiskiem. Gorzej, niż zgłoszono: po utracie fokusu `_tryAutoResolve` dopasowywał ten tekst po nazwisku i **realnie przypisywał osobę do drugiego pojazdu** — kto nie skasował pola ręcznie, mógł mieć kogoś w dwóch zastępach. Naprawione kluczami `ValueKey` z identyfikatorem pojazdu i miejsca
- [x] **Adres jednostki** (`locality` + `unitStreet`) — pomysł użytkownika, lepszy niż planowane pole „remiza": to prawdziwa dana, przydatna w kilku miejscach, a nie doklejka pod jedną funkcję. Pytany przy zakładaniu jednostki, edytowalny w ustawieniach (tylko administrator), wysyłany na Dysk, żeby kolega dołączający kodem dostał podpowiedź bez wpisywania jej u siebie. Podpowiadany jako „Skąd" w ewidencji, edytowalny w każdym przejeździe. Pusty adres nie podpowiada nic, zamiast zmyślać
- [x] **Miejscowość w stopce przekazania mienia** wypełniała się przy pobraniu adresu z GPS, ale nie przy powiązaniu z wyjazdem — ten sam druk, dwie ścieżki, dwa różne wyniki. Nie nadpisuje tego, co ktoś już wpisał. Domyślnej miejscowości jednostki świadomie **nie** dodano: druk wypełnia się na miejscu zdarzenia, więc adres remizy bywałby po prostu nieprawdziwy (decyzja z feature/015 zostaje w mocy)
- [x] **Godzina powrotu dopisana w wyjeździe nie trafiała do ewidencji** — przejazd powstawał raz i nigdy się nie aktualizował. Teraz zapis raportu odświeża kolumny, których źródłem jest raport (data, godziny, cel, kierowca). Licznik, dysponent, minuty urządzeń, uwagi i „skąd" zostają nietknięte — to dane wpisywane w ewidencji, o których raport nic nie wie i których nadpisanie kasowałoby pracę kierowcy
- [x] **Ewidencja nie obejmowała wyjazdów sprzed jej wprowadzenia** — przejazd powstaje przy zapisie raportu, więc starsze wyjazdy nie miały swojego wiersza. Jednorazowe uzupełnienie przy starcie aplikacji i po każdym pobraniu danych z Dysku. Zamiast pojedynczej flagi „zrobione" trzymana jest lista przerobionych raportów: flaga nie objęłaby raportów ściągniętych później z Dysku, a przechodzenie po wszystkich przy każdym starcie wskrzeszałoby przejazdy skasowane ręcznie
- [x] Wpisy historyczne dostają znacznik czasu **z raportu, nie z chwili uzupełnienia** — inaczej każde urządzenie wygenerowałoby rekordy o identycznej treści, ale różnych znacznikach, i przy każdej synchronizacji jedno nadpisywałoby wpis drugiego jako „nowszy"
- [x] **„Otwórz" w powiadomieniu o dopisaniu do ewidencji nie działało** — pasek przeżywa nawigację, ale jego przycisk trzymał się `context` zniszczonego już kreatora. Router pobierany teraz przed opuszczeniem ekranu
- [x] **Opis licznika przy pierwszym przejeździe** — „Wpisany ręcznie" brzmiało jak zapowiedź, że tak już będzie zawsze, i wywołało dokładnie takie pytanie. Teraz mówi wprost, że przy kolejnych przejazdach stan podstawi się sam
- [x] Wersja podbita na `1.1.0+2` — `versionCode` stał na 1 od początku, więc nie dało się odróżnić wydań ani zablokować przypadkowego cofnięcia
- [x] 8 nowych testów (łącznie 112): aktualizacja przejazdu z raportu, nienaruszalność danych z ewidencji, deterministyczne znaczniki przy uzupełnianiu historii, składanie adresu jednostki
- [x] Przejechane na emulatorze w wersji release: aktualizacja przez `adb install -r` zachowuje dane (jednostka, pojazdy, przejazdy, łańcuch licznika); adres jednostki podpowiada się jako „Skąd" i jako miejscowość w nowym wyjeździe; **drugi pojazd ma puste pola kierowcy i dowódcy**; „Otwórz" w powiadomieniu przenosi do ewidencji; wyjazd alarmowy dopisuje się z trasą „Kielno, Oliwska 12 – Kielno"; nowe komunikaty rozróżniają „Brak godziny przyjazdu" od „Brak godziny przyjazdu i licznika"

## Zbadane — „memory error" (feature/032)
Pod jedną nazwą kryły się **dwa niezależne zjawiska**. Zmierzone, nie zgadnięte.

**1. `OutOfMemoryError` w aplikacji — dotyczył wersji z reklamami.**
Sterta Javy procesu wyczerpała limit 192 MB (`growth limit 201326592`).
Ślad stosu wskazywał wątek `com.google.android.gms.internal.ads`, przez co
obwiniłem AdMob — **i to był błąd w rozumowaniu**: ślad OOM pokazuje tego, kto
poprosił o ostatni bajt, a nie tego, kto zajął pamięć. Baner był renderowany
w WebView na siedmiu ekranach, więc jako konsument jest wiarygodny, ale sam
ślad tego nie dowodził.

Pomiar aplikacji **po usunięciu reklam** (12 cykli nawigacji + wymuszony trim):
- sterta Javy: 1,3 MB → 4,4 MB → 4,0 MB po odśmiecaniu (limit 192 MB),
- `Views: 8 → 8`, `Activities: 1 → 1`, `AppContexts: 6 → 6` — **płasko**,
- `WebViews: 0` (z reklamami był jeden na ekran).

Niezmienne liczniki widoków i aktywności to sygnatura braku wycieku.
**Aplikacja nie przecieka.**

**2. Znikanie emulatora — to nie była awaria aplikacji ani emulatora.**
- baza crashpad (`%TEMP%\AndroidEmulator\emu-crash-*.db\reports`) **pusta** —
  gdyby emulator się wywalał, byłyby zrzuty,
- host miał 16,6 GB wolnej pamięci z 32 GB — nie było ciśnienia na RAM,
- `emulator.exe` okazał się procesem **osieroconym**: jego rodzic (powłoka,
  w której go uruchamiałem w tle) już nie istniał.

Czyli emulator był **kończony razem z powłoką**, z której go startowałem —
czasem przeżywał jako sierota, czasem szedł z nią na dno. Stąd wrażenie
losowych awarii i brak jakichkolwiek logów.

**Wniosek praktyczny:** emulator trzeba uruchamiać odczepiony od procesu
narzędzia, a nie jako zadanie w tle. Do odczytu ekranów i tak lepszy jest
`uiautomator dump` (tekst) niż zrzuty — szybszy, tańszy i przeżywa restart.

## Zrobione (feature/026-ewidencja-przejazdow)
- [x] **Ewidencja przejazdów pojazdu** — odpowiednik miesięcznej karty drogowej. Karta nie jest osobnym bytem do zakładania, tylko widokiem: para *pojazd + miesiąc* nad zbiorem przejazdów. Nie trzeba niczego otwierać na początku miesiąca ani zamykać na końcu
- [x] Model `VehicleTrip` (Hive `typeId: 7`) pokrywający wszystkie 11 kolumn druku plus to, czego druk nie ma: powiązanie z raportem, autor wpisu, status synchronizacji
- [x] **Łańcuch licznika** — aplikacja pyta o **jedną liczbę na przejazd**: stan po powrocie. Stan przed wyjazdem podstawia ze stanu po poprzednim przejeździe tego pojazdu. Wynika z uwagi użytkownika: kartę oddaje się często w środku akcji, więc licznik notuje się dopiero po powrocie do jednostki, i ten stan staje się stanem przed następnym wyjazdem
- [x] Łańcuch liczony **po godzinie odjazdu, nie po kolejności wpisywania** — ktoś uzupełniający zaległości wpisze wczorajszy przejazd po dzisiejszym, a licznik i tak rósł chronologicznie. Wpis dodany wstecz przelicza stany wszystkich późniejszych
- [x] **Kłódka przy stanie początkowym** — pominięty przejazd rozjeżdżałby licznik do końca miesiąca bez możliwości korekty. Ręcznie wpisana wartość nie jest nadpisywana i staje się punktem odniesienia dla dalszej części łańcucha
- [x] Ostrzeżenie, gdy stan po powrocie jest mniejszy niż przed wyjazdem — **bez blokady**, bo papierowa karta jest dokumentem źródłowym i czasem trzeba odwzorować to, co ktoś już wpisał długopisem
- [x] **Wyjazd alarmowy dopisuje się sam** po zapisaniu raportu — 7 z 11 kolumn wypełnionych z raportu (data, trasa, cel, kierowca, godziny odjazdu i przyjazdu). Jeden raport z dwoma zastępami daje dwa wpisy, bo każdy pojazd ma własną kartę. Identyfikator wyprowadzony z raportu i pojazdu, więc ponowny zapis raportu nie dubluje wiersza
- [x] Ekran listy z wyborem pojazdu i miesiąca, podsumowaniem (liczba przejazdów, suma km, ile bez zapisanego powrotu) i oznaczeniem wpisów niedokończonych
- [x] Uprawnienia wg zasady z feature/022: dodawać może każdy, edytować cudze — autor lub administrator. Użyta istniejąca `canEditDocument`, bez drugiej równoległej reguły
- [x] Synchronizacja przez Dysk w podfolderze `trips/`, nazwy plików z datą i pojazdem, rozstrzyganie „nowszy wygrywa" jak przy raportach
- [x] **22 nowe testy jednostkowe** łańcucha licznika i generowania przejazdów z raportu (łącznie 104). Jeden z nich złapał realny błąd: `rechain` kasował ręcznie wpisany stan początkowy pierwszego przejazdu pojazdu, bo nie miał poprzednika — czyli ginęła jedyna liczba, od której zaczyna się cały łańcuch
- [x] **Dwa błędy znalezione dopiero na emulatorze**, nie do złapania testami jednostkowymi: (1) przy pierwszym przejeździe pojazdu podgląd „Przejechano X km" i ostrzeżenie o sprzecznym liczniku nie działały, bo liczyły stan początkowy z łańcucha (`null`) zamiast z liczby wpisanej ręcznie — flaga „ręcznie" jest wtedy jeszcze `false`; naprawione jednym wspólnym źródłem prawdy dla podglądu i zapisu, (2) wpis z wpisanym licznikiem, ale bez godziny przyjazdu, był opisany „Brak stanu licznika po powrocie" — czyli wysyłał szukać liczby, która już tam była; komunikat nazywa teraz dokładnie to, czego brakuje
- [x] Przepływ przejechany na emulatorze w wersji release: utworzenie jednostki → pojazd → pierwszy przejazd (pyta o obie liczby) → drugi przejazd (podstawia 1042 z poprzedniego, zablokowane kłódką, pyta tylko o stan po powrocie)
- [x] **Wydruk karty drogowej** — świadomie poza zakresem tej gałęzi. Dane zbierają się od teraz, wydruk powstanie na realnych wpisach. Wymaga norm i linii rozliczeniowych **per pojazd**, bo druk jest załącznikiem do zarządzenia wójta i różni się między gminami (porównane Kielno, Osielsko, Świętajno). **Zrobione w feature/032**, przebudowane na pełny druk Kielna w feature/033 — checkbox został niezaznaczony przez przeoczenie i przez trzy gałęzie wyglądał na otwarte zadanie

## Zrobione (fix/025-crash-release-r8)
- [x] **Aplikacja w wersji release zawieszała się na ekranie startowym** — dotyczyło każdego builda release, czyli także APK do rozdania; w debug wszystko działało, więc problem był niewidoczny przy codziennym testowaniu
- [x] Przyczyna ustalona ze śladu stosu z urządzenia, nie z domysłu: `ClassNotFoundException: io/flutter/util/PathUtils` → `path_provider_android` → `Hive.initFlutter()` → `DatabaseService.initialize()` → pierwsza linijka `main()`. Wyjątek leciał przed `runApp()`, dlatego Flutter nigdy nie rysował pierwszej klatki i zostawał systemowy splash Androida z ikoną
- [x] `path_provider_android` sięga po `io.flutter.util.PathUtils` przez JNI, czyli **po nazwie klasy**. R8 takiego odwołania nie widzi, uznaje klasę za nieużywaną, wkleja jej metody w miejsca wywołań i usuwa samą klasę. Potwierdzone w raporcie R8 `build/app/outputs/mapping/release/usage.txt`
- [x] Naprawa: `android/app/proguard-rules.pro` z regułami `-keep` dla `io.flutter.**` i pakietu `jni`, podpięty przez `proguardFiles` w bloku `release`. Reguła obejmuje cały `io.flutter.**`, a nie samą `PathUtils`, żeby ten sam problem nie wrócił przy kolejnej wtyczce sięgającej refleksyjnie
- [x] Zweryfikowane: `PathUtils` zniknęła z `usage.txt` (usunięte) i pojawiła się w `seeds.txt` (zachowane jawnie); build release uruchomiony na emulatorze wstaje do ekranu powitalnego, logcat bez błędów

## Zrobione (feature/024-ratownik-i-podpowiedzi)
- [x] **„Ratownik" w formularzu ratownika** — pozycja zaznaczona na stałe i nieaktywna, na górze listy funkcji. Zgłoszenie Wojtka („nie ma opcji, jak wpisać zwykłego ratownika") zweryfikowane w kodzie: taką osobę **dało się** zapisać (funkcje były opcjonalne) i na liście widniała już jako „Ratownik", ale formularz z trzema pustymi kwadracikami wyglądał na niedokończony. Świadomie **nie** dodano zwykłego, odznaczalnego pola — byłby to czwarty niezależny przełącznik, możliwy do ustawienia sprzecznie i wymagający migracji istniejących wpisów
- [x] Nagłówek sekcji „Funkcje (opcjonalne)" → „Funkcje"
- [x] **Podpowiedzi w zastępach zależne od miejsca** — pod nazwiskiem wyłącznie to, co dotyczy wybieranego miejsca (kierowca / dowódca / KPP) i wyłącznie u osób, które to mają, plus „✓ Badania". Nazwisko wytłuszczone. Znikły „✗ brak uprawnień" przy każdym nazwisku, które zajmowały miejsce i zlewały się z nazwiskiem — dzięki temu na liście mieści się prawie dwa razy więcej osób
- [x] **Ostrzeżenie po wyborze osoby bez wymaganego uprawnienia** — bez blokowania wyboru (ktoś mógł zrobić kurs, którego nie ma jeszcze w aplikacji, a w akcji nie ma czasu na kartoteki). Działa zarówno przy wyborze z listy, jak i przy wpisaniu nazwiska z ręki

## Zrobione (fix/023-adres-z-gps)
- [x] **Naprawiono: podwojony numer domu przy adresie z GPS** („Józefa Sikorskiego 12 12"). Przyczyna potwierdzona w źródłach biblioteki `geocoding`: pole `street` to **gotowa linia adresu, już zawierająca numer** (na Androidzie fragment sformatowanego adresu do pierwszego przecinka), a nie sama nazwa ulicy. Doklejanie do niej `subThoroughfare` dublowało numer. Teraz numer dokładamy wyłącznie do nazwy ulicy (`thoroughfare`), a gotową linię bierzemy bez zmian
- [x] **Adresy wiejskie**: gdy geokoder podaje miejscowość jako ulicę („Kielno 85"), w polu ulicy zostaje sam numer — adres brzmi „Kielno, 85" zamiast „Kielno, Kielno 85"
- [x] 8 testów jednostkowych `buildStreet`, w tym dokładny przypadek ze zgłoszenia i zabezpieczenie, by numer „12" nie był uznany za obecny w „112"

## Zrobione (feature/022-role-administratora)

### Naprawa dołączania do jednostki (fundament)
- [x] **Dołączenie z innego konta Google w ogóle nie działało** — `shareFolderWithUser` istniało, ale nie było nigdzie wywoływane, a `findUnitByInviteCode` przeszukuje wyłącznie pliki widoczne dla konta. Kolega z prawidłowym kodem dostawał „nie znaleziono jednostki". Nie było tego widać w testach, bo drugi telefon logował się tym samym kontem
- [x] Administrator zaprasza podając adres Gmail → aplikacja udostępnia folder → kolega dołącza kodem
- [x] Lista osób z dostępem (z Dysku) + odbieranie dostępu
- [x] **Naprawiono: nazwa jednostki była przy synchronizacji rozbijana po spacjach** („ostatni wyraz to miejscowość") — po zmianie na pełną nazwę dawało to bezsens u każdego, kto dołączy. Teraz nazwa idzie w całości

### Role
- [x] Administratorzy w `config/admins.json` na Dysku jednostki; **założyciel** (`createdBy`) jest stałym administratorem i nie da się mu odebrać uprawnień — inaczej jednostka mogłaby zostać bez nikogo do zarządzania
- [x] Kopia listy administratorów lokalnie (`settingsBox`) — bez niej po restarcie aplikacji lub bez zasięgu nikt nie byłby administratorem
- [x] `isAdminProvider`; praca bez jednostki (offline) = własne dane, więc pełne uprawnienia
- [x] Nadawanie i odbieranie uprawnień administratora w Ustawieniach
- [x] **Zablokowane dla zwykłego użytkownika:** dodawanie/edycja/usuwanie pojazdów i ratowników, zmiana nazwy jednostki, zakładanie ratownika w kreatorze zastępów (pełna spójność — w razie potrzeby raport drukuje się i dopisuje odręcznie)
- [x] **Raporty i przekazania:** każdy edytuje i usuwa własne (`createdBy`), administrator wszystkie. Dokumenty bez autora (starsze/offline) zostają edytowalne
- [x] Zamiast ukrywania — wyjaśnienie „może zmieniać tylko administrator" z adresem administratora

### Zgłaszanie poprawek
- [x] Zwykły użytkownik ma przy każdym ratowniku przycisk „Zgłoś poprawkę" — wybiera powód (błąd w nazwisku, nieaktualne badania, błędne uprawnienia, nie należy do jednostki, inne), dopisuje komentarz i wysyła gotową wiadomość do administratora

### Uwagi
- Model uprawnień jest **miękki**: każdy członek ma prawo zapisu do folderu na Dysku (musi wysyłać raporty), więc technicznie mógłby podmienić `admins.json`. To zabezpieczenie przed pomyłką, nie przed złośliwością — realną granicą jest to, kogo w ogóle wpuszczamy do jednostki
- Kod zaproszenia: 6 znaków z alfabetu 32-znakowego = **32⁶ ≈ 1,07 mld** kombinacji, losowane generatorem kryptograficznym. Sam kod i tak nie wystarcza — potrzebny jest dostęp do folderu na Dysku

### Do rozważenia
- Zgłoszenia poprawek jako obieg w aplikacji (lista u administratora, zatwierdzanie, historia) zamiast wiadomości — jeśli po testach okaże się, że zgłoszenia giną
- ~~Powiadomienie kolegi po zaproszeniu (obecnie trzeba mu przekazać kod osobno)~~ — **zrobione w fix/046**: zaproszenie wysyła e-mail od Google z kodem i instrukcją

## Zrobione (feature/021-wybor-ratownika)
- [x] **Naprawiono: lista podpowiedzi w kreatorze zastępów pokazywała „Imię Nazwisko"** — przeoczenie z feature/020: zmieniona była kolejność w polu tekstowym i po wyborze, ale nie w samej liście
- [x] **Lista podpowiedzi bez uprawnień i badań** (wariant C) — wcześniej były drobnym, szarym drukiem pod nazwiskiem i zlewały się z nim. Odznaki uprawnień/badań pokazują się nadal, ale dopiero **po** wybraniu osoby
- [x] **Wyszukiwanie ratowników wyciągnięte do `FirefighterSearch`** — wspólne dla kreatora zastępów i formularza przekazania. Ranking trzypoziomowy: początek nazwiska → początek imienia → dopasowanie w środku. Szuka po obu członach, wyświetla zawsze „Nazwisko Imię"
- [x] **Wybór przekazującego z wyszukiwarką** (`showFirefighterPicker`) zamiast listy rozwijanej — przy kilkudziesięciu osobach przewijanie było uciążliwe
- [x] W oknie „Dodaj ratownika" nazwisko przed imieniem, spójnie z resztą aplikacji
- [x] **Wielkie litery w polach tekstowych** — 8 miejsc: przekazanie mienia (miejsce zdarzenia, rodzaj podmiotu, adres, opis, uwagi), nazwa jednostki w Ustawieniach i onboardingu, pole wyszukiwania/tworzenia ratownika w zastępach. Celowo pominięte: wyszukiwarki, numer ewidencyjny i numer telefonu

### Do przetestowania z użytkownikami
- [x] ~~Czy na liście podpowiedzi w zastępach brakuje informacji o uprawnieniach i badaniach?~~ — **rozstrzygnięte w feature/024**. Okazało się, że brakuje: wybrano wariant zbliżony do (A), czyli nazwisko pogrubione + wyłącznie to uprawnienie, które dotyczy wybieranego miejsca (kierowca / dowódca / KPP) i wyłącznie u osób, które je mają. Bez „✗ brak uprawnień" przy każdym nazwisku — dzięki temu na liście mieści się prawie dwa razy więcej osób

## Zrobione (feature/020-poprawki-raportu)

### Błędy
- [x] **Uwagi wpisywały się od tyłu i nie dało się kasować znaków** — `StepSummary` tworzył `TextEditingController` wewnątrz `build()`, więc każde naciśnięcie klawisza budowało nowy kontroler z kursorem na pozycji 0. Stąd odwrócona kolejność liter i backspace „działający raz". Pole uwag przeniesione do kroku 1, gdzie kontroler żyje w `initState()` (jedyne takie miejsce w aplikacji)
- [x] **Wyszukiwanie ratownika łapało też imię** — wpisanie „Wi" zwracało zarówno Wiktorię, jak i osoby o nazwisku na „Wi". Teraz dopasowanie priorytetowo po początku nazwiska, reszta dopasowań niżej

### Zmiany w kreatorze wyjazdu
- [x] **Uwagi przeniesione do kroku 1** — ostatni krok jest wyłącznie podsumowaniem, bez edycji: albo powrót do edycji, albo zapis
- [x] **Pole KDR usunięte z kreatora** — linia podpisu na wydruku zostaje, ale **zawsze pusta**, do wpisania odręcznie. PSP i tak wpisuje kierującego po swojemu, a przy raporcie na własny użytek pole nie jest potrzebne
- [x] **Godzina powrotu startuje pusta** (wcześniej podstawiała bieżącą godzinę) — przy tworzeniu raportu zwykle jeszcze jej nie znamy
- [x] Wielkie litery: ulica (`words`), opis miejsca zdarzenia i uwagi (`sentences`)

### Ratownicy
- [x] **„Nazwisko Imię"** — nowy getter `lastNameFirst`, użyty w wyszukiwarce zastępu, na liście ratowników i przy sortowaniu (tak zgłaszamy skład telefonicznie do PSP). Automatyczne tworzenie ratownika z wpisanego tekstu też rozbija nazwę w tej kolejności, ale rozpoznaje nadal obie
- [x] **„Ratownik" jako funkcja** — wyliczana, gdy nie ma kierowcy/dowódcy/KPP (`functionLabels`), bez zmian w danych i bez migracji: każdy strażak jest ratownikiem, a pozostałe to dodatkowe uprawnienia. Osoba bez uprawnień nie jest już pokazywana bez żadnej funkcji

### Nazewnictwo
- [x] Ujednolicone na **„pojazd"** (było raz „wóz", raz „pojazd") — ekran główny, lista pojazdów, kreator zastępów, „O aplikacji"

## Zrobione (feature/019-info-i-poprawki-ux)

### Poprawki zgłoszone po testach
- [x] **Pasek nawigacji zasłaniał przycisk w kreatorze „Dodaj wyjazd"** — kreator ma trzy własne, osobno przewijane kroki (`step_basic_info`, `step_crew`, `step_summary`), których wcześniejsza poprawka nie objęła
- [x] **Lista drukarek Bluetooth: czarno-żółty pasek przepełnienia** zasłaniał ostatnie urządzenie — okno ma teraz `isScrollControlled` + przewijaną listę
- [x] **Miejscowość jednostki usunięta z Ustawień** — do stopki „Miejscowość ... dnia ..." trafia bieżąca lokalizacja (przycisk GPS) albo wpis ręczny, bo dokument wypełnia się na miejscu zdarzenia, gdzie miejscowość jednostki bywa nieprawdziwa
- [x] **Onboarding ujednolicony z Ustawieniami** — było wciąż osobne „Nazwa jednostki" + „Miejscowość", czyli nowy użytkownik dostawał dokładnie tę gramatycznie błędną sklejkę, którą naprawialiśmy w feature/016. Teraz jedno puste pole z podpowiedzią „np. Ochotnicza Straż Pożarna w Kielnie"
- [x] Pasek tytułu skraca nazwę: „Ochotnicza Straż Pożarna w Kielnie" → „OSP w Kielnie" (nierozpoznany format zostaje w całości)
- [x] Naprawiono: dołączanie do jednostki nadpisywało `UnitConfig` nowym obiektem, gubiąc pełną nazwę pobraną z Dysku (ta sama klasa błędu, co wcześniej w Ustawieniach)

### Informacje o aplikacji
- [x] **Przepisany ekran „O aplikacji"** — wprost nazwane oba dokumenty (z podstawą prawną przy przekazaniu mienia), wyjaśniony układ 2 × A5 na kartce A4 do rozcięcia, instrukcja rozszerzona o przekazania mienia, adres z GPS, badania lekarskie i trzy sposoby wydania dokumentu
- [x] **Wprowadzenie przy pierwszym uruchomieniu** — świadomie bez blokującego samouczka:
  - ramka na ekranie powitalnym wyjaśniająca, czym aplikacja jest, zanim użytkownik wybierze „Utwórz jednostkę" / „Dołącz"
  - karta „Pierwsze kroki" na ekranie głównym: lista kontrolna (wozy → ratownicy) z odhaczaniem, skrótami do właściwych ekranów i linkiem do opisu aplikacji
- [x] Kartę można zamknąć („×" lub „Nie pokazuj ponownie"); flaga trzymana **lokalnie** w `settingsBox`, nie w synchronizowanym `UnitConfig` — inaczej zamknięcie u jednej osoby ukryłoby podpowiedź kolegom, którzy dopiero instalują aplikację

## Zrobione (feature/017-druk-bt-ux)
- [x] **Drobny druk podstawy prawnej powiększony** z 6 do 7 pkt (`_handoverLegalFontSize`) — tyle, co reszta treści formularza; przy 203 DPI drukarki termicznej 6 pkt było na granicy czytelności
- [x] **Wybór drukarki Bluetooth wprost z ekranu drukowania** — przycisk „Drukuj na drukarce Bluetooth..." jest widoczny zawsze; gdy drukarka nie jest jeszcze wybrana, kliknięcie od razu otwiera listę sparowanych urządzeń, bez odsyłania do Ustawień
- [x] Wspólny `pickBluetoothPrinter()` (`lib/widgets/bluetooth_printer_picker.dart`) — jedno źródło logiki dla Ustawień i obu ekranów druku
- [x] **Druk przez Bluetooth również dla raportu wyjazdu** (wcześniej tylko przekazanie mienia) — ten sam format A4 poziomo z 2 egzemplarzami A5, więc bez zmian w protokole
- [x] **Ostrzeżenie o zgodności drukarek** w „O aplikacji" — druk BT przetestowany wyłącznie z NETUM XL-P801, inne modele najpewniej nie zadziałają (protokół odtworzony wstecznie dla jednego modelu); zaznaczono, że zwykły „Drukuj" i „Udostępnij" działają zawsze

## Zrobione (feature/016-poprawki-przekazania-mienia)

### Druk na przenośnej drukarce termicznej Bluetooth (NETUM XL-P801)
- [x] **Druk bezpośrednio z aplikacji na drukarkę Bluetooth** — z pominięciem systemowego okna druku Androida, którego takie drukarki nie obsługują (brak usługi druku)
- [x] **Protokół drukarki odtworzony metodą inżynierii wstecznej** — mimo deklaracji sprzedawcy drukarka NIE obsługuje ESC/POS (0 komend ESC/POS w przechwyconej transmisji z aplikacji producenta). Log HCI Bluetooth → parser strumienia RFCOMM → analiza. Format: 26-bajtowy nagłówek (bajt 19 = bajtów/wiersz, bajty 20–21 = liczba wierszy BE, bajty 24–25 = długość bloku), dalej bitmapa 1-bit spakowana **raw deflate**, na końcu `ESC J 100` + `10 FF FE 45`. Potwierdzenie: 208 × 2354 = 489 632 B = dokładny rozmiar rozpakowanej bitmapy
- [x] Wybór i zapamiętanie sparowanej drukarki w Ustawieniach (`UnitConfig.btPrinterMac/btPrinterName`) — wybiera się raz
- [x] Wydruk testowy (ramka + ukośne pasy) do weryfikacji szerokości i geometrii
- [x] Przycisk „Drukuj na <drukarce>" na ekranie szczegółów przekazania mienia
- [x] Jakość druku: renderowanie w 2× rozdzielczości + uśrednianie do punktów drukarki, próg przesunięty w stronę czerni (176) — cienkie kreski i drobny tekst nie zanikają
- [x] Naprawiono (obejścia błędów pakietu `print_bluetooth_thermal`): brak żądania uprawnienia BLUETOOTH_CONNECT na Androidzie 12+ → wywołania wisiały w nieskończoność; `outputStream == null` zamiast `=` → ponowne łączenie zawsze zwracało false; `writeBytes` wymaga `List<int>`, nie `Uint8List`

### Poprawki zgłoszone po testach
- [x] **Nazwa jednostki jako jedno pole** — `UnitConfig.unitFullName`, np. „Ochotnicza Straż Pożarna w Kielnie" zamiast gramatycznie błędnej sklejki „... Kielno" (polskiej odmiany miejscowości nie da się sensownie zautomatyzować). Miejscowość została osobno — do stopki „Miejscowość ... dnia ...". Stare konfiguracje działają dalej (fallback na prefiks + miejscowość)
- [x] **Adres z GPS** (`LocationService`) — przycisk podpowiadający miejscowość i ulicę w kreatorze wyjazdu i w formularzu przekazania; pola pozostają w pełni edytowalne, czytelne komunikaty przy braku zasięgu/zgody/GPS
- [x] **Przyciski chowające się za systemowym paskiem nawigacji** — dolny odstęp `MediaQuery.viewPaddingOf(context).bottom` na wszystkich przewijanych ekranach (m.in. „Wróć do menu głównego" było całkowicie niedostępne)
- [x] Stopka „Aplikację stworzył Dawid Mionskowski" na ekranie głównym
- [x] Przekazujący strażak — opcja „Nie wybrano" z ostrzeżeniem (osobny komunikat, gdy nie ma jeszcze żadnych ratowników) zamiast twardej blokady zapisu
- [x] Formularz przekazania: A4 poziomo z 2 egzemplarzami A5 obok siebie (zamiast 2 osobnych stron A4), stopka bezpośrednio pod podpisami
- [x] Naprawiono: `Firefighter.fullNameWithRank` dawał „Jan Kowalski," gdy stopień był pusty
- [x] Naprawiono: zapis Ustawień tworzył nową konfigurację od zera, kasując konto właściciela i zapamiętaną drukarkę

### Do rozważenia w kolejnym branchu
- Podgląd wydruku przed wysłaniem na drukarkę Bluetooth (obecnie druk startuje od razu) — **nadal otwarte**, powtórzone niżej w „Kolejne branche"
- [x] ~~Powiększyć drobny tekst podstawy prawnej~~ — **zrobione w feature/017**: 6 → 7 pkt, tyle co reszta treści formularza

## Zrobione (feature/015-przekazanie-mienia)
- [x] **Nowa funkcja „Przekazanie mienia"**: osobny dokument od wyjazdu — „Potwierdzenie przekazania terenu, obiektu lub mienia objętego działaniem ratowniczym" (§ 21 ust. 2 pkt 2 rozp. MSWiA z 17.09.2021 r.)
- [x] Model `PropertyHandover` (Hive) + box `property_handovers`, CRUD w `DatabaseService`, provider `handoversProvider`
- [x] Ekran formularza: opcjonalne powiązanie z istniejącym wyjazdem (auto-uzupełnia miejsce/datę/godzinę zdarzenia), zamknięta lista rodzaju podmiotu przejmującego (`HandoverRecipientTypes`, z opcją „Inne" + pole opisowe), dropdown „Przekazujący" z listy ratowników, pola przejmującego (imię i nazwisko, adres, telefon), opis mienia i uwagi
- [x] **Miejscowość i data w stopce wypełniane automatycznie** — miejscowość z `UnitConfig.locality`, data z bieżącej daty urządzenia (obie edytowalne)
- [x] Ekran listy (`/handovers`) i szczegółów (`/handovers/view/:id`) z drukiem/udostępnianiem, kafelek „Przekazania mienia (n)" na ekranie głównym
- [x] **Druk PDF A4 w 2 egzemplarzach** (osobne strony, nie A5 jak wyjazd) — layout wzorowany na dostarczonym wzorze PDF, w tym „niepotrzebne skreślić": niewybrane rodzaje podmiotu przekreślone, wybrany pogrubiony/podkreślony
- [x] Synchronizacja z Google Drive: folder `handovers/` w jednostce, push/pull analogiczne do raportów (merge po `updatedAt`)
- [x] 4 nowe testy jednostkowe modelu i stałej listy rodzajów podmiotu
- [x] Zweryfikowane end-to-end na emulatorze OSP_Test: dodanie ratownika, utworzenie przekazania (w tym wybór „Inne" z dodatkowym polem), zapis, podgląd szczegółów, podgląd wydruku (potwierdzone: ISO A4, 2 strony, poprawny layout)

### Analiza (bez zmian kodu) — tworzenie/dołączanie do jednostki
- **Brak zabezpieczenia przed utworzeniem drugiej jednostki na koncie, które już ma jednostkę**: `SyncService.createUnit()` zawsze tworzy nowy folder Drive niezależnie od tego, czy zalogowane konto już jest właścicielem/uczestnikiem innej jednostki — do rozważenia w przyszłości (np. sprawdzenie istniejącego `unit_config.json`/`driveSync` przed „Utwórz jednostkę" i zaproponowanie dołączenia/przełączenia zamiast cichego utworzenia drugiej, rozłącznej jednostki) — **zrobione w fix/047** dla jednostek założonych na tym samym koncie (na Dysku ospkielno@gmail.com zebrały się do tego czasu cztery identyczne foldery)

## Do zrobienia — Kolejne branche

### Wydruki, karty i dane pojazdów oraz sprzętu (Dawid, notatki 21.12.2026, decyzje 22.12.2026)
Notatki po publikacji 1.10, porównane 22.12.2026 ze zdjęciami papierowych kart
z Kielna (3 wozy, 3 urządzenia) i z wydrukami z aplikacji. Układ, kolumny
i kolejność kart się zgadzają. Zrobione w feature/113, wydruki sprawdzone przez
Dawida („Druk wygląda dobrze… reszta druków wygląda super”), w `master`
i w wydaniu 1.10.2 (22.12.2026).

#### Zrobione (feature/113)
- [x] **Błąd: przy dużej obsadzie z potwierdzenia znikała tabela** (jest też w 1.10.1 w Sklepie). Pakiet `pdf` opuszcza bez ostrzeżenia to, co nie mieści się na stronie: z nazwą pojazdu w jednej linii brakowało dołu strony od 19 osób, a całej tabeli od 22, z nazwą w dwóch liniach — od 13 i 15. Teraz przy większej obsadzie wiersze są niższe, dalsze wozy idą na kolejną kartę, a formularz, który i tak się nie mieści, jest pomniejszany do strony (`A5Forms`). Dotyczy też przekazania mienia. Sprawdzone testem dla 1–40 osób i długich opisów
- [x] **Wyjazd kilkoma wozami: jedna wspólna karta albo osobna na wóz** — wybór w Ustawieniach → „Drukowanie", domyślnie jedna karta (Dawid 22.12.2026, po rozmowie z kolegą). Dotyczy druku, e-maila i „Wyślij"; ustawienie telefonu, nie idzie na serwer. W aplikacji, statystykach i na serwerze dalej jeden wyjazd
  - wspólna karta: „Podmiot" scalony osobno dla każdego wozu, „Lp." ciągłe, liczby pojazdów i ratowników z całej karty; w „Czasie udziału" przy każdej osobie godziny jej wozu, w nagłówku od pierwszego wyjazdu do ostatniego powrotu;
  - litery zawsze tej samej wielkości: przy większej obsadzie wiersze są niższe, tylko tyle, ile trzeba. Na karcie mieści się 30 osób, czyli 5 pełnych wozów (29 przy długim adresie). Dalsze wozy idą na „kartę 2 z 2", zawsze całym zastępem;
  - osobne karty: na każdej godziny i obsada jednego wozu, „Lp." od 1, liczba pojazdów 1, „karta 1 z 2" pod numerem zdarzenia
- [x] **Kolejność osób w zastępie na karcie**: dowódca, kierowca, potem ratownicy (Dawid 22.12.2026). Tylko wydruk, układ miejsc w kreatorze bez zmian
- [x] **Kolejność wozów na karcie: od najwcześniejszego wyjazdu** (Dawid 22.12.2026), dosłane później niżej, także po północy; przy osobnych kartach tak samo numerowane są karty. Ta sama godzina — kolejność zaznaczania wozów. Tylko karta (`CrewTimes.byDeparture`); na ekranie wyjazdu i w treści e-maila dalej kolejność zaznaczania
- [x] **Kryptonim na potwierdzeniu** — numer operacyjny pojazdu w drugiej linii pod nazwą, z listy pojazdów przy druku; bez numeru jedna linia
- [x] **Liczba egzemplarzy**: e-mail i „Wyślij" zawsze jeden, strony A5 (także przekazanie mienia); druk 1 / 2 w Ustawieniach → „Drukowanie" (dawniej „Drukarka Bluetooth"), osobno wyjazd (domyślnie 1) i przekazanie mienia (domyślnie 2). Ustawienie telefonu, nie idzie na serwer
  - druk systemowy: po dwie karty na A4 poziomo, ostatnia bez pary na lewej połowie; Bluetooth: tak samo, a ostatnia bez pary na stronie A5
- [x] **Norma autopompy w litrach na minutę** w formularzu pojazdu; w bazie dalej na godzinę, przeliczana tylko po zmianie pola. Na karcie zawsze dwa miejsca po przecinku („0,30L/MIN")
- [x] **Sprzęt: osobne pole „Rodzaj"** na kartę pracy, nazwa zostaje do rozróżniania w aplikacji; puste — karta wpisuje nazwę jak dotąd. Telefon, który pobrał sprzęt starszą wersją, po aktualizacji pobiera listę sprzętu jeszcze raz, żeby pole do niego dotarło
- [x] **Te same napisy w formularzach co na kartach** — „Marka", „Typ / model", „Rodzaj" przy pojeździe i sprzęcie (odwraca nazwy pól pojazdu z feature/053). Skrócone napisy, które na telefonie były ucięte: „Nr operacyjny", „Norma na godzinę pracy (litry)"
- [x] **Drobiazgi na kartach** — karta drogowa: „Przepracowano godz.", „l/m - c", „Ogółem", „razem" i „Zużyto paliwa" bez zbędnych kratek; karta sprzętu: czas „1:30", linia cięcia między kartami, „Jednostka" zwykłą czcionką. PDF i Excel obejrzane
- [x] **Stan licznika na karcie wozu bez przejazdów** — z ostatniego wcześniejszego przejazdu, w pierwszym wierszu pod „Odjazdy"; bez licznika po powrocie rubryka zostaje pusta. Przy wyborze miesiąca zawsze jest też poprzedni, bo kartę drukuje się po jego zakończeniu
- [x] **Przyciski „Drukuj Wi-Fi" i „Drukuj Bluetooth"** (Dawid 22.12.2026, wariant A z makiety) — kolega, widząc aplikację pierwszy raz, nie wiedział, że sam „Bluetooth" to też drukowanie. Oba mają ikonę drukarki ze znaczkiem i podpis w dwóch liniach, na wszystkich ekranach z drukiem; pasek z nimi wyższy (58 → 72). Przy powiększonej czcionce telefonu podpis się zmniejsza, zamiast ucinać. „Drukuj Wi-Fi" to nadal okno druku Androida, więc pokaże też np. drukarkę na kablu. Opisy w „O aplikacji" i Ustawieniach poprawione
- [x] Przy okazji: ponowna konfiguracja jednostki nie gubi już wybranej drukarki
- [x] Testy: 732 (w tym nowe do każdego punktu i zapisy z 1.10.1 otwarte nową wersją). Emulator: aktualizacja z 1.10.1 z danymi, formularze pojazdu i sprzętu, wyjazd dwoma wozami o różnych godzinach na jednej karcie i na osobnych, podgląd wydruku 1 i 2 egzemplarzy, przekazanie mienia, wszystkie karty za miesiąc bez przejazdów

#### Po wydaniu
- [x] Próby na drukarce — Dawid, 22.12.2026
- [ ] Po wydaniu: wszyscy w jednostce powinni zaktualizować aplikację. Wersja 1.10.1 i starsze przy edycji urządzenia zgubią jego „Rodzaj", bo zapisują cały rekord

#### Zostawione na później
- [ ] **Przerwa między egzemplarzami przy druku dwóch przez Bluetooth** (pomysł Dawida) — 1–2 s po pierwszym, żeby zdążyć urwać kartkę. Do zrobienia: dwa egzemplarze to dziś jedna strona i jedno zadanie druku, trzeba by je wysłać jako dwie strony; przerwa między stronami już istnieje (`_pauseBetweenPages`, 0,8 s), wystarczy ją wydłużyć. Uwaga: dwa oddzielne egzemplarze nie mają już wspólnej kartki do rozcięcia
- [ ] **Jedno miejsce dla gospodarza** — wszystkie karty za miesiąc da się już wydrukować (Ewidencja przejazdów → Drukuj → „Wszystkie karty — miesiąc", Dawid sprawdził 22.12.2026), tylko trudno to znaleźć. Pomysły:
  - mały krok: „Drukuj karty za miesiąc" na liście sprzętu (`equipmentCards` przyjmuje już listę urządzeń);
  - ekran „Karty miesięczne": wybór miesiąca, lista wozów i urządzeń z liczbą wpisów i ostrzeżeniami (brak normy, licznik), druk i wysyłka jednej albo wszystkich, „Dodaj przejazd" i „Dodaj pracę sprzętu";
  - grupy na ekranie głównym (Akcje / Gospodarz / Jednostka), bo „Wyjazdy" łatwo pomylić z „Ewidencją przejazdów";
  - najpierw makieta ekranów do akceptacji, potem kod
- [ ] **Stan paliwa i licznik autopompy z poprzedniego miesiąca** — na papierze wpisane ręcznie na początku miesiąca (np. paliwo 200 l, licznik autopompy 217,51), aplikacja zostawia te rubryki puste. Najpierw zapytać gospodarza, skąd bierze te liczby
- [ ] **Zapytać KP PSP**, co chcą widzieć w kolumnie „Podmiot" — nazwę, typ czy kryptonim. Dziś: nazwa pojazdu i pod nią numer operacyjny
- [ ] **Zauważone przy feature/113, nieruszone**
  - kreator wyjazdu: gdy nazwisko wpisze się ręcznie, bez wyboru z podpowiedzi, po oknie „Kontynuuj mimo to" klawiatura zostaje na podsumowaniu i zasłania „Zapisz raport";
  - kreator wyjazdu, osobne godziny wozu: napisy „Wyjazd pojazdu" i „Powrót pojazdu" są ucięte;
  - karta drogowa: na papierze w rozliczeniu paliwa jest pionowa linia między numerem pozycji a jej nazwą, w aplikacji jej nie ma

#### Bez zmian
- **Ręczne układanie wozów na karcie** — bez „Przenieś na górę" i bez numerów przy zaznaczonych wozach (Dawid po rozmowie z kolegami, 22.12.2026); kolejność ustala godzina wyjazdu
- **Nr fabryczny / inwentarzowy** — zostaje w formularzu sprzętu (Dawid 22.12.2026: może się przydać). Papierowa karta nie ma tej rubryki, więc się nie drukuje
- [x] **Rozruch kontrolny — po co?** (pytanie Dawida, wyjaśnione 21.12.2026, bez zmian). Z rozmowy z Deringiem (feature/052): urządzenie z własnym silnikiem uruchamia się okresowo na ok. 15 min, żeby sprawdzić, czy działa, i wpisuje to na karcie pracy jak pracę przy akcji. Przycisk „Rozruch kontrolny" na liście sprzętu dodaje jeden wpis od razu dla zaznaczonych urządzeń (domyślnie całego sprzętu z własnym silnikiem). Na karcie: wiersz „Rozruch kontrolny" w tabeli pracy, a paliwo z rozruchów idzie do pozycji 6 rozliczenia („zużyto na rozruchy i kontrole"), osobno od pracy przy akcjach (pozycja 5). Jednostka, która nie robi rozruchów, po prostu ich nie wpisuje

### Ochrona danych i dysk współdzielony
Analiza z 26.10.2026 (gałąź `claude/raporty-osp-analysis-1wbpj3`, na wersji
1.7.1), poprawiona 27.10.2026 po fix/046 i fix/047. Model z Dyskiem zostaje.
- [x] **Ochrona danych na telefonie** — [PLAN_OCHRONA_DANYCH.md](PLAN_OCHRONA_DANYCH.md): kopia zapasowa Androida wyłączona i „Wyloguj i usuń dane" — zrobione w fix/047. Blokada dalszego udostępniania folderu odrzucona (gryzie się z przejściem na własne konto), szyfrowanie bazy odłożone
- [x] **Wykrywanie odebranego dostępu** — odróżnianie „brak dostępu" (403/404) od „brak sieci", komunikat i propozycja usunięcia danych z telefonu. Czeka na test na dwóch telefonach: trzeba zobaczyć, co Dysk faktycznie odpowiada po odebraniu dostępu. Dziś zmiana konta przy chwilowym braku sieci mówi „to konto nie ma dostępu" — **zrobione w 2.0**: serwer mówi wprost „nie ma już dostępu do jednostki” (`UnitAccessRevokedException`), dane zostają na telefonie
- [x] **Znacznik usunięcia bez danych osobowych** — **zrobione w fix/062**. Znalezione przy pisaniu polityki prywatności (docs/061): usunięty wyjazd, przekazanie, przejazd czy ratownik zostaje na Dysku jako plik z **pełną treścią** i polem `deleted` (`SyncJson.tombstone` kopiuje cały ostatni zapis). Znika ze wszystkich telefonów, ale nazwiska, adresy i telefony zostają w folderze jednostki — kłopot przy żądaniu usunięcia danych (RODO). Do zrobienia: znacznik z samym id, datami i polami potrzebnymi do scalania (sprawdzić, które — np. numer wyjazdu przy numeracji), stare pliki przepisane przy najbliższej synchronizacji. Polityka prywatności opisuje dziś stan faktyczny (plik zostaje, można go usunąć na Dysku) — po poprawce zaktualizować
- [x] **Uprawnienia pilnowane przez Dysk** — dziś każdy członek ma prawo edycji całego folderu, łącznie z `config/` (listy, `admins.json`), a blokada administratora działa tylko w aplikacji. Do rozważenia: członkowie z edycją tylko `reports/`, `handovers/`, `trips/`, a `config/` do odczytu. Większa zmiana: inne udostępnianie i przestawienie obecnych członków — **zrobione w 2.0**: uprawnienia pilnuje serwer (`firebase/firestore.rules`, testy każdej roli)
- [x] **Przejście z Dysku Google na własną bazę danych** (Dawid, 27.11.2026) — [PLAN_BAZA_DANYCH.md](PLAN_BAZA_DANYCH.md): limit 100 kont i ekran zgody „pełny dostęp do Dysku” odstraszają (testerzy pytali). Rekomendacja: Firebase (Firestore + Auth, region Warszawa) — logowanie tylko e-mailem i imieniem, uprawnienia pilnowane przez serwer, migracja przyciskiem administratora (`migrated.json` w folderze, członkowie dołączają automatycznie). Cena: autor staje się podmiotem przetwarzającym (umowa powierzenia, nowa polityka). **Decyzje podjęte 27.11.2026 — w toku w feature/081** (sekcja niżej); feature/048 poniżej traci sens — **zrobione**: feature/081 + chore/082, w `master` od 29.11.2026 (wersja 2.0)
- [x] **feature/048-dysk-wspoldzielony** — [PLAN_DYSK_WSPOLDZIELONY.md](PLAN_DYSK_WSPOLDZIELONY.md): folder jednostki na dysku współdzielonym Google Workspace. Jedyny argument, którego nie załatwi kod, to umowa powierzenia danych (RODO). Zaczyna się od decyzji zarządu (konto Workspace, domena) — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)

### Zaproszenie i widoczność jednostki
Zgłoszone po teście na dwóch telefonach 27.10.2026 (wersja 1.7.4).
- [x] **Kto naprawdę dołączył do jednostki** (Dawid, 25.11.2026) — **zrobione w feature/080**, opis niżej — „Pokaż, kto ma dostęp" pokazuje uprawnienia do folderu na Dysku, czyli **kogo zaproszono**, a nie kto zainstalował aplikację i dołączył kodem (bez serwera nikt tego nie zapisuje). Pomysł:
  - każdy telefon przy dołączeniu i synchronizacji zapisuje w folderze jednostki małą notatkę (np. `members/<konto>.json`): adres e-mail konta, data dołączenia, ostatnia synchronizacja, wersja aplikacji — **nic więcej** (bez modelu telefonu, lokalizacji itp.)
  - lista członków: „dołączył 25.11, ostatnio 2 godz. temu, wersja 1.9.19" albo „zaproszony, jeszcze nie dołączył"; przy okazji widać, kto ma starą wersję
  - notatka znika przy „Odbierz dostęp" i „Wyloguj i usuń dane"; zmienić ją może tylko jej właściciel (sprawdzanie autora zmian z fix/067)
  - **RODO i polityka prywatności — do zrobienia razem z kodem:** to pierwsze dane zapisywane **automatycznie**, a nie wpisane przez użytkownika, więc: (1) w polityce prywatności (pkt 2) dopisać „Członkowie jednostki — adres e-mail, data dołączenia, ostatnia synchronizacja i wersja aplikacji; widoczne dla członków jednostki w jej folderze, służą do zarządzania dostępem" i poprawić zdanie „przechowuje wyłącznie to, co wpisze użytkownik"; (2) w Play „Bezpieczeństwo danych" dodać typ „Aktywność w aplikacji → Interakcje z aplikacją" (ostatnia synchronizacja) i „Informacje o aplikacjach i działaniu → Inne dane o działaniu aplikacji" (wersja) — zbierane, nieudostępniane, opcjonalne, cel Funkcje aplikacji i Zarządzanie kontem. Administratorem danych zostaje jednostka, autor dalej nic nie dostaje; „brak statystyk użycia" w polityce dalej prawdziwe (nic nie trafia do autora)
- [ ] **Zaproszenie do jednostki i do instalacji aplikacji** — **częściowo zrobione w feature/068** („Udostępnij kod": treść zaproszenia SMS-em lub komunikatorem). Zostaje link do Sklepu Play w treści po publikacji i link, który otwiera aplikację z wpisanym kodem. Pierwotny opis: dziś kolega dostaje standardowy e-mail Google „… udostępnił Ci folder" z doklejonym naszym tekstem (kod, instrukcja). Układu tego maila nie da się zmienić, to szablon Google, a w nim główny przycisk otwiera folder na Dysku, nie aplikację. Oczekiwanie: zaproszenie, które prowadzi do instalacji aplikacji i dołączenia, najlepiej z linkiem do Sklepu Play. Do rozważenia: przycisk „Wyślij zaproszenie" otwierający udostępnianie Androida (e-mail, SMS, Messenger, WhatsApp) z gotową wiadomością — nazwa jednostki, kod, link do instalacji — a folder udostępniany jak dziś. Link do Play po publikacji, do tego czasu link do APK. Później: link, który otwiera aplikację z wpisanym kodem
- [x] **Na ekranie głównym: kto jest zalogowany i do jakiej jednostki** — zrobione w feature/051

### Sprzęt i karty pracy urządzeń
Ustalenia Dawida po rozmowie z Deringiem (listopad 2026): **każde urządzenie
z własnym silnikiem ma w gminie osobną kartę pracy**. Lista sprzętu, wybór
w przejeździe i poprawka karty drogowej — feature/051. Wzór karty
(„Miesięczna karta pracy sprzętu silnikowego", zdjęcia motopompy pływającej
Niagara z 5.11.2026) i odpowiedzi Deringa — wydruk karty, rozruchy i osoba
obsługująca w feature/052.

Rozstrzygnięte przez Dawida 5.11.2026 — **bez zmian w aplikacji**:
- paliwo z kanistrów aplikacji nie dotyczy — tabela „Pobrano w litrach" i pozycje 1–3 i 8 rozliczenia karty urządzenia zostają do wypełnienia długopisem (rozpisuje się je „pewnie według norm", poza aplikacją);
- licznik motogodzin ma tylko jedno urządzenie — rubryki licznika zostają puste i uzupełnia je jednostka; normy urządzeń (od Deringa) wpisuje administrator na liście sprzętu;
- na karcie wozu są wszystkie przejazdy (akcje, tankowanie, ćwiczenia), bez pilarek i agregatów — tak, jak liczy aplikacja.

### Funkcje ratownika — możliwe rozszerzenia
Obecnie „Ratownik" jest **wyliczany**: brak kierowcy/dowódcy/KPP = ratownik.
W feature/024 doszła stała, zaznaczona i nieaktywna pozycja „Ratownik" na górze
listy funkcji — formularz nie wygląda już na niedokończony, ale mechanizm
pod spodem został wyliczany.

Rozważane alternatywy, gdyby to przestało wystarczać:
- jawny, odznaczalny checkbox „Ratownik" — **świadomie odrzucony w feature/024**:
  byłby czwartym niezależnym przełącznikiem, możliwym do ustawienia sprzecznie
  z pozostałymi i wymagającym migracji istniejących wpisów,
- pełny słownik funkcji zamiast trzech flag (np. mechanik, operator sprzętu,
  ratownik wodny) — pozwoliłby też odróżnić uprawnienia od funkcji na wyjeździe.

### Godziny dla PSP vs OSP
PSP nie potrzebuje godzin, OSP tak. Na razie rozwiązane tak, że godzina powrotu
startuje pusta i wpisuje się ją samodzielnie. Gdyby okazało się to niewygodne,
do rozważenia osobne pola „czas dla PSP" i „czas wewnętrzny OSP".

### Podgląd wydruku przed drukiem Bluetooth
Obecnie druk startuje od razu po kliknięciu.


### Przed publikacją w Play Store
- [x] **Własny klucz podpisu** — dziś APK jest podpisany kluczem debug. Po zmianie klucza Android potraktuje aplikację jako inną i **każdy będzie musiał odinstalować przed aktualizacją, tracąc dane lokalne**. Im więcej osób dostanie wersję na kluczu debug, tym boleśniejsze. Wymaga dopisania nowego odcisku SHA-1 do klienta OAuth w Google Cloud, inaczej przestanie działać logowanie Google (błąd 10). **Zrobione w chore/039** — patrz sekcja niżej
- [x] **Dopisać SHA-1 klucza wydań do Google Cloud** — **podmienione 15.10.2026** (patrz chore/045 niżej) — klient OAuth typu Android „Raporty OSP – wydania" już istnieje (od 30.09.2026), trzeba w nim **podmienić odcisk**. Pakiet `pl.osp.osp_app`, SHA-1 `AC:02:42:F2:89:F3:E9:75:E1:04:9E:54:0F:4A:35:F0:40:36:35:BB` (klucz z chore/045; `59:9C:…` z chore/043 przepadł z poprzednim komputerem, a wcześniejszy `B4:8D:…` przepadł razem z laptopem Lenovo). **Do czasu dopisania logowanie Google zwraca błąd 10** i działa tylko tryb offline
- [x] (opcjonalnie) Ikona monochromatyczna `<monochrome>` w adaptive icon — motywy Android 13+ — **zrobione w feature/055** razem z logo A
- [x] Wymagania techniczne Play spełnione: `targetSdk` 36 (domyślny we Flutterze 3.47), paczka AAB ok. 12 MB do pobrania, własny klucz wydań

**Plan z 11.11.2026, w tej kolejności.** Punkty 4 i 5 trwają najdłużej
(14 dni i raczej tygodnie) — idą równolegle, więc najpierw strona i konto.

1. [x] **Strona główna i polityka prywatności pod jednym adresem** — **działa od 18.11.2026** pod `https://mionsek.github.io/osp-app/` (docs/061, kontakt `raporty.osp@gmail.com` — chore/063) — wymagają ich i Play, i weryfikacja Google (polityka musi leżeć w tej samej domenie co strona główna, a domena musi być zweryfikowana w Google Search Console; link do sklepu Play nie liczy się jako strona główna). Np. darmowa strona na GitHubie albo własna domena. Treść polityki: aplikacja nie ma serwera, reklam ani statystyk; dane leżą w telefonie i w folderze jednostki na Dysku Google; wyłączona kopia zapasowa Androida i „Wyloguj i usuń dane" (fix/047); dane ratowników (nazwiska, telefony, daty badań) przetwarza jednostka. **W toku (docs/061, 16.11.2026):** decyzja Dawida — na start darmowe GitHub Pages z folderu `docs/` (`https://mionsek.github.io/osp-app/`), domena później, przed weryfikacją Google. Strona i polityka (PL + EN) gotowe, link w „O aplikacji"; zostaje: zatwierdzenie treści przez Dawida, scalenie i włączenie Pages w ustawieniach repozytorium
2. [x] **Konto w Play Console** — **założone i zweryfikowane 18.11.2026** (chore/064) — osobiste: 25 USD jednorazowo i weryfikacja tożsamości. Konto jednostki jako organizacji zwalnia z testu zamkniętego (pkt 4), ale wymaga numeru D-U-N-S (do ok. 30 dni)
3. [x] **Podpisywanie w Play: wgrać własny klucz, nie generować nowego** — **zrobione 20.11.2026**: Play Console sam przypisał nowej aplikacji klucz Google (SHA-1 `AD:89:…:5E:D7`), zanim wgrano jakąkolwiek wersję; zamieniony przez „Zmień klucz” → „Eksportuj i prześlij klucz z magazynu kluczy Java” (PEPK, `--rsa-aes-encryption --include-cert`, hasła z `key.properties` bez wypisywania). Klucz w użyciu: `AC:02:…:35:BB`, ten sam co w APK i kliencie OAuth. — przy zakładaniu aplikacji wybrać eksport klucza z naszego keystore'a (narzędzie PEPK z Play Console). Wtedy koledzy z APK zaktualizują się ze sklepu bez odinstalowania, odcisk SHA-1 w kliencie OAuth zostaje ten sam (bez błędu 10), a Google trzyma kopię klucza podpisu — klucz przepadł już dwa razy. Przy kluczu wygenerowanym przez Google: jednorazowe odinstalowanie u wszystkich i dopisanie nowego SHA-1 w Google Cloud. **Decyzji nie da się cofnąć**
4. [ ] **Test zamknięty: co najmniej 12 testerów przez 14 dni z rzędu** — warunek dostępu do produkcji dla nowych kont osobistych. Testerami mogą być koledzy z jednostki: konto Google, zgoda z linku do testu, instalacja ze sklepu. Liczy się tylko test zamknięty (nie wewnętrzny); wstrzymanie ścieżki testu liczy dni od nowa, nowa wersja w trakcie testu — nie
5. [ ] **Weryfikacja uprawnienia `drive` przez Google** — od fix/046 aplikacja prosi o pełny dostęp do Dysku, a to uprawnienie z grupy zastrzeżonych. Węższe `drive.file` odpada — przy nim koledzy nie widzą nawzajem swoich plików (opis w fix/046). Do zgłoszenia: strona i polityka z pkt 1, niepubliczny film na YouTube z logowaniem i pracą na Dysku, uzasadnienie, czemu węższe uprawnienie nie wystarcza
   - Płatna ocena bezpieczeństwa (CASA, co 12 miesięcy) według dokumentacji Google dotyczy aplikacji, które trzymają lub przesyłają dane przez serwer. My serwera nie mamy, ale Google nie pisze wprost, że to zwalnia — potwierdzić przy zgłoszeniu
   - **Wariant pośredni**: ekran zgody „W produkcji" bez weryfikacji — zostaje ostrzeżenie o niezweryfikowanej aplikacji i limit 100 kont, ale znika wygasanie zgody co 7 dni (dziś „Testowanie": loguje się tylko lista testerów — patrz „Tryb ekranu zgody OAuth" niżej). Na kilka jednostek wystarczy
6. [x] **Grafiki do sklepu** — **gotowe w chore/064** (`store/grafiki/`, `store/zrzuty/`): ikona 512×512 (z logo A, feature/055), grafika 1024×500, min. 2 zrzuty ekranu (z emulatora)
7. [ ] **Formularze w Play Console** — **odpowiedzi gotowe w `store/sklep-play.md`** (chore/064), do wpisania: opis krótki (do 80 znaków) i pełny, kategoria, ankieta klasyfikacji treści, grupa docelowa (dorośli), „Bezpieczeństwo danych", reklamy: brak, dostęp dla recenzenta (aplikacja działa bez logowania w trybie offline; logowanie opisać). **„Postaw mi kawę" zostaje także w wersji ze sklepu** — decyzja Dawida z 16.11.2026. Zasady płatności Play zabraniają kierowania z aplikacji do płatności poza Google, a o napiwkach dla twórcy nie mówią nic (wprost wyłączone są tylko datki na organizacje zwolnione z podatku). Jeśli recenzja odrzuci aplikację z powodu płatności — usunąć przycisk z aplikacji (zostawić na stronie internetowej) i wysłać ponownie
8. [ ] Produkcja — po 14 dniach testu i (albo) wariancie pośrednim z pkt 5

**Publikacja w Play daje też odpowiedź na pytanie o statystyki**: konsola pokazuje
liczbę instalacji, odinstalowań, kraje i wersje Androida — bez dokładania
czegokolwiek do aplikacji. Rozdawanie APK z Dysku nie daje żadnych liczb.
Czego Play **nie** poda: nazw jednostek — te leżą na Dyskach użytkowników,
a zbieranie ich wymagałoby zgód i polityki przetwarzania.

**Rozdawanie APK poza sklepem będzie trudniejsze**: Google wprowadza obowiązkową
weryfikację twórców także dla aplikacji instalowanych z pliku — od września
2026 w czterech krajach (Brazylia, Indonezja, Singapur, Tajlandia), globalnie
od 2027, bez dat dla Polski. Konto w Play i tak będzie potrzebne.

### Wersja na iOS (MacBook Dawida)
Projekt nie ma jeszcze katalogu `ios/` — to osobna praca, nie tylko testy.
Plan z 11.11.2026.

**Narzędzia na Macu**, w kolejności instalacji:
- [ ] **macOS Sequoia 15.6 lub nowszy** — starszy nie uruchomi Xcode 26, a Apple przyjmuje do App Store tylko wersje zbudowane na Xcode 26+ (od 28.04.2026). Sprawdzić: menu Apple → Ten Mac. Sequoia nie wejdzie na MacBooki Pro sprzed 2018 i MacBooki Air sprzed 2020
- [ ] **Xcode** z App Store (z symulatorem iOS ok. 20 GB), potem w Terminalu: `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`, `sudo xcodebuild -runFirstLaunch`, `sudo xcodebuild -license accept`. Symulator iOS: Xcode → Settings → Components
- [ ] **Flutter 3.47.7** — ta sama wersja co na Windows (git przychodzi z narzędziami Xcode)
- [ ] **CocoaPods** — tylko jeśli `flutter doctor` o nie poprosi; Flutter 3.44+ używa Swift Package Managera, a `print_bluetooth_thermal` od 1.2.2 obsługuje już tylko SPM
- [ ] **VS Code** z rozszerzeniami Flutter i Claude Code; repozytorium `git clone` z GitHuba (konto mionsek)
- [ ] **iPhone z kablem** i włączonym trybem dewelopera (Ustawienia → Prywatność i ochrona → Tryb dewelopera, pojawia się po podłączeniu do Xcode) — Bluetooth nie działa w symulatorze
- [ ] **Apple ID** — darmowe wystarczy do instalacji na własnym iPhonie (aplikacja wygasa po 7 dniach); **Apple Developer Program 99 USD rocznie** — TestFlight dla kolegów i App Store. Podpisywanie Xcode robi sam (Signing & Capabilities → Automatically manage signing)
- [ ] Na koniec `flutter doctor` — sekcja Xcode ma być zielona

**Do przerobienia w aplikacji**:
- [ ] `flutter create --platforms ios .` — dokłada `ios/` bez ruszania reszty
- [ ] **Logowanie Google**: klient OAuth typu iOS w Google Cloud (identyfikator pakietu jak w Xcode), w `ios/Runner/Info.plist` `GIDClientID` i odwrócony identyfikator klienta jako schemat URL
- [ ] Opisy uprawnień w `Info.plist`: Bluetooth (`NSBluetoothAlwaysUsageDescription`), lokalizacja (adres z GPS, `NSLocationWhenInUseUsageDescription`)
- [ ] **Druk Bluetooth — największa niewiadoma, sprawdzić najpierw**: NETUM XL-P801 drukujemy przez klasyczny Bluetooth (RFCOMM), a iPhone nie wpuszcza do niego aplikacji bez certyfikatu MFi. `print_bluetooth_thermal` na iOS łączy się tylko przez Bluetooth Low Energy — zadziała, jeśli drukarka ma też BLE. Parowanie z aplikacji (`bluetooth_pairing_service.dart`, kod natywny Androida) na iOS ukryć
- [ ] Zwykły „Drukuj" (pakiet `printing`) idzie na iOS przez AirPrint — powinien działać bez zmian; „Wyślij" (PDF) też
- [ ] Ikona: `flutter_launcher_icons` z `ios: true` i `remove_alpha_ios: true` (App Store odrzuca ikony z przezroczystością)
- [ ] App Store Connect: polityka prywatności (ta sama strona co dla Play), etykieta prywatności, zrzuty z iPhone'a. Logowanie przez Apple niewymagane — Google służy tu tylko do dostępu do własnego Dysku (wyjątek w zasadzie 4.8 Apple)

### Adresy e-mail jednostek PSP — wysyłka raportu
Raport da się dziś wysłać („Udostępnij / Wyślij"), ale adresata trzeba za każdym
razem wpisać z ręki. Propozycja: **lista adresów do wyboru** przy wysyłce, plus
możliwość wpisania własnego.

Do przemyślenia przed implementacją:
- gdzie trzymać adres domyślny — przy jednostce (jedna komenda powiatowa dla całej
  OSP) czy jako lista wielu odbiorców (KP PSP, gmina, zarząd gminny),
- czy lista ma być wspólna dla jednostki (synchronizowana przez Dysk, edytowalna
  przez administratora), czy lokalna na telefonie,
- czy podpowiadać ostatnio użyty adres — przy jednym stałym odbiorcy to wystarczy
  zamiast całej listy,
- czy dołączać PDF automatycznie, czy zostawić obecny mechanizm udostępniania.

Najprostszy wariant, który pewnie załatwia 90% potrzeby: **jedno pole „domyślny
adres e-mail" w danych jednostki**, podstawiane jako adresat, edytowalne przy
każdej wysyłce. Rozbudowa do listy dopiero, gdy okaże się potrzebna.

### Pomysły do rozważenia
- [ ] **e-Remiza integration**: Ręczne wpisywanie z przyciskami kopiowania do schowka. Na razie nierealne — do rozważenia w przyszłości.

## Zrobione (feature/031-backlog-kawa-psp)
- [x] **Przegląd i uporządkowanie backlogu** — sekcje „do zrobienia", które zostały już zrealizowane, przestały być listą zadań, a stały się mylącym śladem. Usunięte lub oznaczone jako nieaktualne:
  - „Wyjazdy gospodarcze / tankowanie" (zgłoszenie Sebastiana) — zrealizowane w feature/026 jako ewidencja przejazdów; pytania do Deringa o zestaw pól rozstrzygnięte w rozmowie
  - „Usunięcie reklam + postaw mi kawę" — zrealizowane w feature/030
  - dwa `TODO przed publikacją` z feature/007 (prawdziwe ID AdMob, produkt `remove_ads`) — bezprzedmiotowe po usunięciu reklam i płatności
  - „Podbić wersję (obecnie 1.0.0+1)" — wersja idzie już własnym torem, dziś 1.2.0+4
  - „Powiększyć drobny tekst podstawy prawnej" — zrobione w feature/017 (6 → 7 pkt)
  - „Czy na liście podpowiedzi brakuje uprawnień?" — rozstrzygnięte w feature/024 na korzyść wariantu (A)
- [x] **Sprostowana obserwacja o `OutOfMemoryError`** — obwiniałem AdMob, bo awaria wystąpiła w jego wątku. Po usunięciu reklam emulator pada dalej, więc przyczyna jest po stronie maszyny, nie aplikacji. Zapisane wprost, żeby nikt nie szukał drugi raz w złym miejscu
- [x] **Przycisk „Postaw mi kawę"** w „O aplikacji" — widoczny od razu, ale bez odnośnika. Do czasu ustawienia adresu kliknięcie mówi wprost, że zbiórki jeszcze nie ma, zamiast prowadzić donikąd. Uruchomienie sprowadza się do wpisania linku w `_coffeeUrl` w [info_screen.dart](lib/screens/info/info_screen.dart)
- [x] **Nowy punkt w backlogu: adresy e-mail jednostek PSP** przy wysyłce raportu — lista do wyboru plus możliwość wpisania własnego adresu, z rozpisanymi pytaniami do rozstrzygnięcia i propozycją najprostszego wariantu na start
- [x] Do „Przed publikacją w Play Store" dopisany **własny klucz podpisu** (dziś APK idzie na kluczu debug) i polityka prywatności, wraz z notatką, że publikacja w Play jest jedyną czystą drogą do statystyk pobrań

## Zrobione (feature/032-kawa-druk-ewidencji)
- [x] **Odnośnik do zbiórki „na kawę"** — `https://buycoffee.to/mionsek`, wyciągnięty do wspólnej stałej `kCoffeeUrl`, żeby nie żył w dwóch miejscach. Widżety HTML z buycoffee są do stron WWW — w aplikacji otwieramy sam adres w przeglądarce
- [x] **Kawa w stopce ekranu głównego** — dyskretny odnośnik tekstowy pod linijką o autorze, a nie kafelek w menu. Kafelki to czynności (dodaj wyjazd, ewidencja, ustawienia); prośba o wsparcie nie należy do tej samej kategorii i nie powinna stać w jednym rzędzie z „Dodaj wyjazd". Stopka „o autorze" to naturalne miejsce na „możesz mu podziękować"
- [x] **Wydruk miesięcznej karty drogowej** ([trip_card_pdf.dart](lib/services/trip_card_pdf.dart)) — A4 poziomo, 12 kolumn odtworzonych z druku gminnego: Lp., data, dysponent, trasa, cel, kierowca, odjazd (godzina i licznik), przyjazd (godzina i licznik), minuty pracy urządzeń specjalnych, podpis. Przyciski „Drukuj" i „Udostępnij" na ekranie ewidencji — drukują to, co widać, czyli wybraną parę pojazd + miesiąc, bez osobnego okna wyboru zakresu
- [x] Tabela dopełniana do 16 wierszy — karta z trzema przejazdami ma wyglądać jak formularz, a nie jak urwana kartka; reszta zostaje do dopisania długopisem, jak w papierowym druku
- [x] **Rozliczenie zużycia paliwa zostaje puste** — normy i liczba linii różnią się między gminami (porównane Kielno, Osielsko, Świętajno), a aplikacja ich nie zna. Wydrukowanie zmyślonych wartości byłoby gorsze niż zostawienie miejsca na długopis. Ta sama zasada, co przy przekazaniu mienia
- [x] Osobny plik zamiast kolejnych 250 linii w `PdfService` (już 1177 linii) — karta drogowa nie dzieli z formularzami KP PSP niczego poza biblioteką `pdf`
- [x] **„O aplikacji" zaktualizowane** — dopisana karta drogowa jako trzeci dokument, krok „Ewidencja przejazdów" w instrukcji (z wyjaśnieniem łańcucha licznika i automatycznego dopisywania wyjazdów alarmowych) oraz zdanie, że aplikacja jest darmowa, bez reklam i nie zbiera danych
- [x] Zweryfikowane na emulatorze: okno druku otwiera się bez błędów, karta renderuje się w całości, a łańcuch licznika widać na wydruku (przejazd 1 kończy na 1042, przejazd 2 od 1042 startuje)

- [x] **Naprawiona orientacja wszystkich wydruków poziomych** — `Printing.layoutPdf` ma parametr `format`, którego **nigdy nie podawaliśmy**. Domyślny `PdfPageFormat.standard` to US Letter **pionowo**, więc okno druku startowało w pionie i wciskało poziomą stronę na pionową kartkę: wydruk wychodził zmniejszony i nieczytelny zamiast wypełnić arkusz. Dotyczyło to nie tylko nowej karty drogowej, ale **także raportu wyjazdu i przekazania mienia** — obu dokumentów w układzie 2× A5 na A4 poziomo, używanych od feature/013. `_layoutPdf` wymaga teraz formatu jako parametru obowiązkowego, żeby nie dało się tego znów pominąć
- [x] Pierwotnie opisałem to jako „okno druku domyślnie proponuje pion, trzeba przestawić" i zostawiłem jako rzecz do sprawdzenia. To było zrzucanie własnego błędu na użytkownika — zgłoszenie od Dawida („musi być poziomo, bo inaczej jest nieczytelne") słusznie to zakwestionowało
- [x] **Karta „postaw mi kawę" zamiast samego odnośnika** — w stopce ekranu głównego, pod przyciskiem wyjścia: ikona kawy, tekst „Aplikacja jest w pełni darmowa i bez reklam. Podoba Ci się? Postaw mi kawę!" i znak otwarcia w przeglądarce. Klikalna jest cała karta, nie osobny przycisk w środku — większy cel i mniej elementów. Brąz wzięty z istniejącej palety (przekazania mienia), żeby nie wprowadzać nowego koloru dla jednej karty. Tło odróżnia ją od kafelków menu, więc nie czyta się jako kolejna pozycja do kliknięcia. Podpis autora zostaje ostatni, pod kartą

## Zrobione (feature/033-pelna-karta-drogowa)
Wydruk karty z feature/032 odtwarzał tylko środkową część druku. Dawid zapytał, czy nie przysłał więcej zdjęć — przysłał, a ja ich nie otworzyłem.

- [x] **Odczytany druk obowiązujący w OSP Kielno** ze zdjęć (`rozliczenie-materialow-pednych-osp-kielno.jpeg`, `wyjazdy-tabela-osp-kielno.jpeg`). Wcześniej odkodowałem PDF `miesieczna-karta-drogowa.pdf`, ale to załącznik gminy **Osielsko** — inny druk, inna gmina. Struktura obu zapisana w `scratchpad/druk-kielno.txt` i `druk-osielsko.txt`
- [x] **Tabela przejazdów ma 13 kolumn, nie 11** — brakowało „Dodatki*" i „Praca silnika na postoju min.". Obie mają odpowiedniki w rozliczeniu (poz. 6 i 7), więc bez nich rozliczenia nie da się wypełnić. Dodane jako pola `VehicleTrip.extras` i `idleMinutes`
- [x] **Dane pojazdu do nagłówka karty** — `Vehicle` dostał marka, typ, rodzaj, nr rej., numer operacyjny, rodzaj paliwa oraz cztery normy zużycia: na 100 km, autopompy na godzinę, pracy na postoju na minutę i rozruchu na miesiąc. Wszystkie opcjonalne, wszystkie synchronizowane przez Dysk. W formularzu pojazdu zwijana sekcja „Dane do karty drogowej" — domyślnie zamknięta, bo przy zwykłym dodawaniu pojazdu nikt jej nie potrzebuje
- [x] **Wydruk przebudowany na pełny druk Kielna**: nagłówek z danymi pojazdu i normami, ramka „Zapisy dotyczące obsług technicznych", tabela przejazdów, a na drugiej stronie „Pobrano (w litrach)" i 12-pozycyjne rozliczenie materiałów pędnych ze stopką Obliczył/Sprawdził
- [x] **Rozliczenie liczone z norm pojazdu**: przebyte kilometry × norma na 100 km, godziny pracy urządzeń × norma autopompy, minuty postoju × norma na minutę, rozruch raz na miesiąc, plus suma. Zweryfikowane na emulatorze: 42 km × 9,5/100 = 3,99 l, + 1 l rozruchu = 4,99 l razem
- [x] **Pozycje, których aplikacja nie zna, zostają puste** — ilości pobranego paliwa (z kwitów) i dodatek zimowy. Nie znam reguły naliczania dodatku i **nie zgadywałem jej**; puste pole jest uczciwsze niż zmyślona liczba w dokumencie idącym do gminy
- [x] Rozliczenie zawsze od nowej strony — na papierowym druku jest po drugiej stronie kartki, a wcześniej sam nagłówek zostawał na dole poprzedniej

### Poprzednia wersja wydruku — co było źle
- [x] ~~Tabela „Rozliczenie zużycia paliwa" (Wyszczególnienie / Norma / Ilość / Zużycie)~~ — **wymyślona przeze mnie**, nie odpowiadała niczemu w druku. Napisałem wtedy, że „zostawiam miejsce na długopis, bo nie znam norm", ale w praktyce wydrukowałem zmyśloną tabelę wyglądającą na urzędową — gorzej, niż gdybym nie drukował nic
- [x] ~~Podpisy „Sporządził / Sprawdził / Zatwierdził"~~ — w druku są dwa: „Obliczył" i „Sprawdził"

## Zrobione (refactor/034-przeglad-kodu)
Przegląd kodu na prośbę Dawida: wydajność, jakość, magic numbers, komentarze, testy.

### Naprawione błędy
- [x] **Wyciek nasłuchów w polu kierowcy** ([trip_form_screen.dart](lib/screens/trips/trip_form_screen.dart)) — `fieldViewBuilder` w `Autocomplete` uruchamia się przy **każdym** przebudowaniu formularza, a ja dodawałem tam `controller.addListener` bez usuwania poprzedniego. Po kilkunastu `setState` (a formularz przebudowuje się przy każdej zmianie licznika i dysponenta) jedno naciśnięcie klawisza odpalało kilkanaście reakcji, każda z zapisem do kontrolera. Zamienione na `onChanged`, które działa raz na zmianę niezależnie od liczby przebudowań
- [x] **Niezwalniane kontrolery okna „Dodaj ratownika"** ([step_crew.dart](lib/screens/reports/steps/step_crew.dart)) — dwa `TextEditingController` tworzone przy każdym otwarciu okna i nigdy nie zwalniane, bo `showDialog` nie ma własnego `dispose`. Dodane `whenComplete`
- [x] **Trzy różne reguły sanityzacji nazw plików** w czterech miejscach: jedna usuwała tylko znaki zabronione w Windows (zostawiając spacje i polskie znaki), druga wszystko poza znakami słowa, trzecia jeszcze inaczej. Ta sama miejscowość dawała **różne nazwy plików** w PDF-ie i na Dysku. Ujednolicone w `FileNames.sanitize`
- [x] Usunięta pozostałość debugowa `debugPrint('SettingsScreen.build() called')` — logowała przy każdym przebudowaniu ekranu

### Wydajność
- [x] **Trzy migracje danych blokowały pierwszą klatkę** — `backfillTripsFromReports`, `reconcileTripsWithReports` i `fillMissingRouteFrom` szły w `main()` **przed** `runApp`, przy każdym uruchomieniu. To pełne przebiegi po raportach i przejazdach z zapisem do Hive; opóźnienie rosło wraz z ilością danych, czyli najmocniej dotykało tych, którzy używają aplikacji najdłużej. Przeniesione do `addPostFrameCallback` — ekran główny rysuje się od razu, a providery odświeżają się, gdy migracja coś zmieni
- [x] Zmierzone po zmianach: sterta Javy 1,3 MB, `Views: 8`, `Activities: 1`, `AppContexts: 6` — płasko, bez wycieków

### Jakość i duplikaty
- [x] **`PolishText`** ([polish_text.dart](lib/core/utils/polish_text.dart)) — odmiana liczebników i nazwy miesięcy. Odmiana była powielona w trzech ekranach, nazwy miesięcy w dwóch miejscach. Przy okazji obie kopie odmiany „miejsc" używały uproszczonej reguły `2–4`, **błędnej dla 12–14** — nieszkodliwej tylko dlatego, że pojazd ma maksymalnie 6 miejsc. Wspólna wersja obsługuje nastki poprawnie
- [x] **`FileNames`** ([file_names.dart](lib/core/utils/file_names.dart)) — sanityzacja, data i para rok-miesiąc do nazw plików

### Testy — największa luka
Było 104 testy, wszystkie **czysto jednostkowe na modelach i logice bez wejścia-wyjścia**. Warstwa bazy i synchronizacji nie miała ani jednego.
- [x] **`database_service_test.dart`** (14 testów) — Hive na katalogu tymczasowym. Sprawdza to, co dotąd weryfikowałem wyłącznie ręcznie na emulatorze: czy `addTrip` faktycznie przelicza łańcuch licznika, czy wpis dodany wstecz przesuwa późniejsze, czy usunięcie środkowego przejazdu przelicza resztę, czy uzupełnianie historii nie dubluje i **nie wskrzesza przejazdu skasowanego ręcznie**, czy uzgadnianie z raportem nie nadpisuje licznika wpisanego w ewidencji
- [x] **`sync_json_test.dart`** (6 testów) — serializacja na Dysk, przez prawdziwy `jsonEncode`/`jsonDecode`. To najbardziej krucha część synchronizacji: przy każdym dodaniu pola do modelu trzeba pamiętać o dopisaniu go **i** do zapisu, **i** do odczytu, a nic tego nie wymusza. Pominięcie objawia się dopiero u kolegi, któremu dane wrócą niekompletne. Testy obejmują też odczyt plików zapisanych przez **starsze wersje** aplikacji (bez nowych pól) i strażnika listy kluczy JSON
- [x] Mapowania `vehicleToJson` / `tripToJson` i odwrotne zrobione statycznymi i publicznymi (`@visibleForTesting`), żeby dało się je testować bez budowania całego `SyncService`
- [x] Łącznie **124 testy**

### Znalezione, świadomie odłożone
Wszystkie cztery **zrobione w refactor/036** — opis niżej.
- [x] **Paleta kolorów istnieje, ale jest omijana** — `OspTheme.primaryRed` jest zdefiniowany, a kod używa surowego `0xFFB71C1C` **31 razy**; podobnie zieleń (20×), pomarańcz (9×), błękit (7×), brąz (4×). Zmiana mechaniczna, ale dotyka ~20 plików — osobna gałąź, żeby nie mieszać z naprawami
- [x] **Brak testów widoków i integracyjnych** — zero `testWidgets`, brak katalogu `integration_test`. Najbardziej przydałyby się dla kreatora wyjazdu (trzy kroki, walidacje, ostrzeżenia) i formularza przejazdu (łańcuch licznika w interfejsie)
- [x] **`pdf_service.dart` ma 1192 linie** — trzy niezależne dokumenty w jednym pliku. Karta drogowa dostała już własny plik; raport, statystyki i przekazanie mienia mogłyby pójść tą samą drogą
- [x] **Mapowania JSON raportu i przekazania mienia** zostały prywatne i nietestowane — ta sama krucha konstrukcja co przy pojeździe i przejeździe

### Rozstrzygnięte — nie do zrobienia
Nie są to zadania, tylko decyzje. Trzymane osobno, bo jako pozycje `- [ ]` na
liście otwartych wyglądały na zaległość i przy każdym przeglądzie ktoś proponował
je „dokończyć".
- **Stałe układu wydruków** (rozmiary czcionek, szerokości kolumn) **zostają przy swoich wydrukach** — to parametry layoutu, nie konfiguracja aplikacji, i wyniesienie ich do wspólnego pliku pogorszyłoby czytelność: liczba przestałaby sąsiadować z tabelą, na którą wpływa. Potwierdzone ponownie przy refactor/036

## Zrobione (fix/035-nazwiska-urzadzenia-paski)
Trzy zgłoszenia: dwa od Wojtka, jedno od Dawida.

- [x] **Kolejność „Nazwisko Imię" nie obowiązywała na wydrukach i w podglądach** — wybór ratownika działał po nazwisku, ale `Firefighter.fullName` zwraca „Imię Nazwisko" i to jego używały: tabela uczestników w PDF raportu, statystyki, szczegóły wyjazdu, podsumowanie kreatora, kierowca i dysponent w ewidencji. Ujednolicone: `lastNameFirst` to **jedyna** kolejność do pokazania i wydruku, `fullNameWithRank` też z niej korzysta, a `fullName` zostaje wyłącznie do dopasowywania wpisanego tekstu (bo ktoś może wpisać w tej kolejności). Wyszukiwanie akceptuje obie
- [x] **Praca urządzeń specjalnych bez wyboru urządzenia** — było jedno pole na minuty, bez wskazania **czego** dotyczą. Zgłoszenie: „nie ma możliwości wyboru urządzenia, co powoduje że to trzeba pominąć i najlepiej wpisać w komentarzu np. autopompa 2h, agregat 1h". Rubryka była więc w praktyce nie do użycia. Nowy model `TripEquipmentUse` (Hive typeId 8) i lista „urządzenie + minuty" w formularzu, ze stałą listą (autopompa, agregat, piła, wyciągarka, wentylator, inne) i sumą na bieżąco. Na wydruk (kolumna 10) idzie suma, bo druk ma tam jedną liczbę
- [x] Przejazdy zapisane przed tą zmianą mają tylko liczbę minut — pokazują się jako jedna pozycja bez nazwy, do uzupełnienia, zamiast zniknąć. Suma zapisuje się **także** do starego pola, żeby kolega na starszej wersji aplikacji nadal widział poprawną liczbę
- [x] **Przycisk zasłonięty przez pasek nawigacji telefonu** — formularz przejazdu używał `viewInsetsOf` (klawiatura), ale nie `viewPaddingOf` (pasek). Przy schowanej klawiaturze zapas wynosił zero i „Zapisz zmiany" chowało się za przyciskami telefonu. Naprawione **jednolicie**: wspólne `context.bottomInset()` / `context.scrollPadding()` ([bottom_inset.dart](lib/core/utils/bottom_inset.dart)) bierze większą z dwóch wartości i zastąpiło wszystkie 15 miejsc liczących to na własną rękę
- [x] Zweryfikowane na emulatorze: dysponent „Nowak Adam (dowódca)", lista urządzeń z sumą, przycisk zapisu w całości widoczny

### Uwaga do zgłoszenia o dysponencie
Wojtek pytał, czy dysponent nie mógłby zaciągać się z powiązanego wyjazdu tak jak kierowca. **To już działa** od fix/029 — lista rozwijana bierze załogę tego zastępu, a dowódca jest podpowiadany domyślnie. Na zrzucie widać wypełnione oba pola. Prawdopodobnie testował wersję sprzed tej zmiany.

### Nadal otwarte
- [x] **Lista urządzeń per pojazd** — dziś jest wspólna dla wszystkich, więc przy GLM pokazuje autopompę, której ten wóz nie ma. **Zrobione w feature/051** (lista sprzętu jednostki z przypisaniem do wozu)
- [ ] Rozliczenie paliwa liczy wszystkie urządzenia jedną normą autopompy — przy realnym rozbiciu na autopompę i agregat trzeba by norm per urządzenie

## Zrobione (refactor/036-paleta-testy-pdf-wersje)
Cztery pozycje z „Znalezione, świadomie odłożone" (refactor/034) plus podbicie
wersji Androida, które wyszło dopiero przy stawianiu środowiska od zera.

### Wersje Androida — pilniejsze, niż wyglądało
- [x] **Projekt stał dokładnie na progu błędu Fluttera** — narzędzia trzymają dla AGP, Kotlina i Gradle dwa progi, `warn` i `error`. Wszystkie trzy nasze wersje były **równe wartościom `error`**: AGP `8.11.1`, KGP `2.2.20`, Gradle `8.14`. To nie było ostrzeżenie na przyszłość — najbliższe wydanie Fluttera podnoszące progi **wywaliłoby build twardo**, a nie wypisało uwagę. Przechodziło o zero
- [x] Podbite do progów `warn`: **AGP 9.0.1, Kotlin 2.3.20, Gradle 9.1.0**. Wariant minimalny, nie równanie do szablonu Fluttera (9.1 / 2.4 / 9.3.1) — dwie wtyczki z pub.dev (`package_info_plus`, `print_bluetooth_thermal`) używają wycofywanego `kotlinOptions`, a nad ich kodem nie mamy kontroli
- [x] **`kotlinOptions` zastąpione blokiem `kotlin { compilerOptions }`** ([android/app/build.gradle.kts](android/app/build.gradle.kts)) — wycofane w Kotlinie 2.3, zgodnie z aktualnym szablonem Fluttera
- [x] `android.newDsl=false` i `android.builtInKotlin=false` **zostają** — trzymają stare DSL i wyłączają z równania największą zmianę AGP 9. Nowe DSL to osobna gałąź
- [x] Uwaga na przyszłość: dystrybucje Gradle 9 mają **trzyczłonowe** numery. `gradle-9.1-all.zip` nie istnieje (wersja nazywa się `9.1.0`), a wrapper zgłasza to jako „błąd pobierania artefaktów", nie jako złą nazwę pliku

### Paleta kolorów — jedno źródło prawdy
- [x] **`OspTheme` rozszerzony o pełną paletę** ([osp_theme.dart](lib/core/theme/osp_theme.dart)), a wszystkie **86 surowych literałów** `0xFF……` z 21 plików zastąpione nazwami. Sama czerwień wiodąca była wpisana z ręki 31 razy
- [x] Nazwy **od znaczenia, nie od barwy**: `sectionVehicles`, a nie `orange`. Kolory mają w tej aplikacji role — każda sekcja ma swoją, osobno od `danger` / `success` / `info` / `warning` / `neutral` / `attention`
- [x] Cztery pary nazw dzielą wartość (`danger` = `primaryRed`, `success` = `sectionFirefighters`, `info` = `sectionReportsList`, `attention` = `sectionVehicles`) — **celowo**. Czerwień wyjazdu jest od początku czerwienią błędu; osobne nazwy pozwalają je kiedyś rozdzielić przez zmianę jednej linijki zamiast przeglądania całego kodu
- [x] **Strażnik w teście** ([theme_palette_test.dart](test/theme_palette_test.dart)) — przechodzi po plikach w `lib/` i przewraca się na surowym kolorze poza `osp_theme.dart`. Bez tego następna gałąź dopisałaby kolejny literał dokładnie tak, jak dopisały poprzednie: paleta istniała od pierwszej gałęzi i to jej nie powstrzymało
- [x] Zero zmian wizualnych — podmiana wartości na nazwę, piksel w piksel

### Podział pdf_service.dart (1197 linii)
- [x] **Cztery pliki zamiast jednego**: [pdf_output.dart](lib/services/pdf_output.dart) (wspólny druk, udostępnianie i zawijanie tekstu), [report_pdf.dart](lib/services/report_pdf.dart), [stats_pdf.dart](lib/services/stats_pdf.dart), [handover_pdf.dart](lib/services/handover_pdf.dart). Każdy dokument wołany jest przez **inny ekran** i żaden ekran nie sięga po dwa naraz, więc fasada nie miałaby czego skrywać — `PdfService` zniknął
- [x] **Karta drogowa podpięta pod wspólne wyjście** — miała własną kopię obsługi druku razem z powielonym ostrzeżeniem w komentarzu. Dokładnie ta duplikacja, przed którą ma chronić wydzielenie
- [x] Ostrzeżenie o obowiązkowym `format` (feature/032: brak parametru wysyłał **wszystkie trzy** poziome wydruki na pionową kartkę) przeniesione do `pdf_output.dart` i nadal wymuszone sygnaturą
- [x] Usunięty alias `_sanitizeFilename`, którego własny komentarz tłumaczył się z istnienia — wywołania idą wprost do `FileNames.sanitize`
- [x] Publiczne nazwy bez zbędnych sufiksów: `StatsPdf.generateAndPrint` zamiast `PdfService.generateAndPrintStats` — klasa niesie już typ dokumentu

### Mapowania JSON raportu i przekazania mienia
- [x] **`reportToJson`/`reportFromJson`, `handoverToJson`/`handoverFromJson`, `crewToJson`/`crewFromJson`** zrobione statycznymi i `@visibleForTesting`, jak wcześniej pojazd i przejazd. Wszystkie są czystymi funkcjami, więc zmiana nie ruszyła zachowania
- [x] **13 nowych testów serializacji**: komplet danych przez prawdziwy `jsonEncode`/`jsonDecode`, puste pola opcjonalne, **pliki zapisane starszą wersją aplikacji** (realny przypadek — na Dysku jednostki leżą pliki sprzed każdej zmiany modelu) i strażnicy list kluczy
- [x] Osobny test na to, że zapis na Dysk oznacza raport jako `synced` niezależnie od stanu lokalnego — dotąd nieopisane założenie
- [ ] **Mapowania ratownika i słownika zagrożeń** (`_firefighterToJson`, `_threatToJson`) zostają prywatne i nietestowane — poza zakresem tej pozycji, ta sama krucha konstrukcja

### Testy widoków i integracyjne — największa luka zamknięta
Było **124 testy, wszystkie bez dotykania interfejsu**. Jest **158** plus test integracyjny.
- [x] **Wspólny fundament** ([test/helpers/test_app.dart](test/helpers/test_app.dart)) — Hive na katalogu tymczasowym i `ProviderScope` z podmienionym `SyncService`. Ekrany pracują na **prawdziwym** `DatabaseService`, więc testujemy to, co pojedzie na telefon; podmieniona jest tylko synchronizacja, bo kreator pobiera raporty z Dysku przy starcie
- [x] **Kreator wyjazdu, 8 testów** ([report_wizard_test.dart](test/widgets/report_wizard_test.dart)) — blokada „Dalej" przy braku pojazdu i zagrożenia, oba ostrzeżenia o niepełnym składzie (to z kroku zastępów i to z kreatora), „Popraw" zatrzymujące w miejscu, podpowiedź miejscowości z danych jednostki i kolejność „Nazwisko Imię" w podsumowaniu (regresja z fix/035)
- [x] **Formularz przejazdu, 11 testów** ([trip_form_test.dart](test/widgets/trip_form_test.dart)) — łańcuch licznika w interfejsie: podstawienie z poprzedniego przejazdu, kłódka, powrót do wartości z łańcucha, podgląd kilometrów (także przy pierwszym przejeździe pojazdu — to był realny błąd z feature/026), ostrzeżenie o cofniętym liczniku, lista urządzeń z sumą minut
- [x] **Test integracyjny** ([integration_test/app_test.dart](integration_test/app_test.dart)) — pełne przejście na urządzeniu: onboarding offline → jednostka → pojazd → trzej ratownicy → wyjazd → sprawdzenie, że przejazd **dopisał się sam** do ewidencji. Ta ścieżka była dotąd przechodzona ręcznie po każdej zmianie. Wymaga czystych danych (`adb shell pm clear pl.osp.osp_app`) i mówi to wprost, zamiast wywalić się później na „nie znaleziono przycisku"

### Dwie pułapki testów widoków, warte zapamiętania
- [x] **Zapis do Hive w ciele `testWidgets` zawiesza test na głucho** — ciało biegnie w sztucznej pętli zdarzeń, a zapis kolejkuje tam timery, których `pumpAndSettle` nigdy nie wyczerpie. Bez komunikatu, bez stosu: test po prostu wisi do timeoutu. Dane przygotowujemy **wyłącznie w `setUp`**
- [x] **Domyślne okno testowe to 800×600** — dla formularza przejazdu za mało: `ensureVisible` przewijało cel pod pasek tytułu i kliknięcia trafiały w `AppBar`. Testy ustawiają wymiary telefonu (1080×2400), na którym aplikacja realnie chodzi

### Nowe ostrzeżenie, które ujawnił dopiero AGP 9 — Built-in Kotlin
Po podbiciu wersji zniknęły ostrzeżenia o AGP i Kotlinie, ale wyszło następne
w kolejce. Flutter przechodzi na **Built-in Kotlin**: wtyczka Kotlina ma być
stosowana przez AGP, a nie przez projekt. Nas dotyczy podwójnie.
- [x] **Aplikacja sama stosuje KGP** (`id("kotlin-android")` w [android/app/build.gradle.kts](android/app/build.gradle.kts)) — do zdjęcia razem z `android.builtInKotlin=true`
- [x] **Dwie wtyczki z pub.dev stosują KGP u siebie**: `package_info_plus` i `print_bluetooth_thermal`. **To one blokują migrację** — nad ich kodem nie mamy kontroli, a Flutter zapowiada, że przyszłe wersje odmówią budowania. Do sprawdzenia w ich changelogach, zanim zacznie boleć; `print_bluetooth_thermal` jest najmniej aktywnie rozwijaną zależnością w projekcie i to najbardziej prawdopodobny kandydat do wymiany
- ~~Póki co trzyma nas `android.builtInKotlin=false` — flaga, nie rozwiązanie~~

**Zrobione w chore/037.** Obie wtyczki wydały wersje bez własnego KGP, więc blokada
zniknęła sama — patrz sekcja niżej.

## Zrobione (chore/037-built-in-kotlin)
Domknięcie ostrzeżenia, które ujawniło się dopiero po podbiciu AGP w refactor/036.
Okazało się dużo prostsze, niż wyglądało: blokada rozeszła się sama, bo obie
wtyczki wydały w międzyczasie wersje przygotowane na Built-in Kotlin.

- [x] **`package_info_plus` 8.3.1 → 10.2.1** — wydanie 10.2.0 wprost dodało *„Add support of built-in Kotlin"*. Wtyczka stosuje teraz KGP **tylko przy AGP starszym niż 9** (`if (agpMajor < 9)`), więc u nas nie stosuje go wcale. Dwa numery główne w przód, ale zmiany w 9.0.0 i 10.0.0 dotyczyły wyłącznie minimalnych wersji Fluttera, Darta i `win32` — API `PackageInfo.fromPlatform()` bez zmian, kod aplikacji nietknięty
- [x] **`print_bluetooth_thermal` 1.2.1 → 1.2.4** — nie stosuje już `kotlin-android`, została sama `com.android.library`. Wydane 1 września 2026, czyli dwa dni przed tą gałęzią; obawa z refactor/036, że to najsłabiej utrzymywana zależność i kandydat do wymiany, okazała się nieuzasadniona
- [x] **`android.builtInKotlin=true`** ([android/gradle.properties](android/gradle.properties)) — od AGP 9 to i tak wartość domyślna, ale migrator Fluttera wstawił jawne `false`. Ustawione wprost razem z wyjaśnieniem, żeby nie wyglądało na przeoczenie
- [x] **`id("kotlin-android")` zdjęte z modułu aplikacji** ([android/app/build.gradle.kts](android/app/build.gradle.kts)) — to jego obecność wywoływała ostrzeżenie „applies the Kotlin Gradle Plugin, which will cause build failures in future versions of Flutter". Blok `kotlin { compilerOptions { jvmTarget } }` **zostaje** i działa, bo rozszerzenie Kotlina dostarcza teraz AGP
- [x] **`org.jetbrains.kotlin.android` zostaje zadeklarowane w [settings.gradle.kts](android/settings.gradle.kts) z `apply false`** — świadomie. Ostrzeżenie sprawdza pliki modułów, nie deklarację wersji, a zdjęcie jej wysypałoby każdą wtyczkę, która nadal woła KGP po swojemu. Kosztuje nic i zostawia furtkę
- [x] Sprawdzone, że **żadna z pozostałych ośmiu wtyczek Androida** (connectivity_plus, geocoding, geolocator, google_sign_in, path_provider, permission_handler, printing, url_launcher, jni) nie stosuje KGP
- [x] **Log budowania jest teraz całkowicie czysty** — po refactor/036 zostały dwa ostrzeżenia o KGP, teraz nie ma żadnego. Cała treść logu to jedna linijka: „Built app-debug.apk"
- [x] Zweryfikowane: 158 testów jednostkowych i widoków zielonych, test integracyjny przechodzi na emulatorze, wersja aplikacji z `package_info_plus` wyświetla się poprawnie po skoku o dwa numery główne

## Zrobione (fix/038-ewidencja-poprawki)
Przegląd sekcji „Ewidencja przejazdów" na prośbę Dawida: czego brakuje i czy
da się tę ewidencję wydrukować. Drukowanie było — od feature/032, dwie ikony
w pasku ekranu. Wyszły natomiast cztery braki, których backlog nie znał.

### Ostrzeżenie o brakujących normach pojazdu
- [x] **Bez norm rozliczenie na karcie drukowało się puste, a nic o tym nie mówiło.** Sekcja „Dane do karty drogowej" w formularzu pojazdu jest zwijana i **domyślnie zamknięta**, więc przy zwykłym dodawaniu wozu łatwo ją pominąć. Skutek — puste pozycje 4, 5, 7, 8 i 9 rozliczenia — widać było dopiero na kartce wydrukowanej dla gminy
- [x] Ekran ewidencji pokazuje teraz klikalne ostrzeżenie prowadzące wprost do formularza pojazdu. **Wymienia z nazwy, których norm brakuje** („na 100 km", „autopompy", „pracy na postoju", „rozruchu"), bo samo „uzupełnij normy" kazałoby szukać po omacku wśród czterech pól
- [x] Samo drukowanie **nie jest blokowane** — puste pole zamiast zmyślonej liczby to decyzja z feature/033 i zostaje w mocy. Zmienia się tylko to, że użytkownik wie o tym **przed** wydrukiem, a nie po

### Podsumowanie pokazuje to, co wchodzi do rozliczenia
- [x] **Dopisane minuty pracy urządzeń i minuty postoju** — to one trafiają do pozycji 5 i 7 rozliczenia materiałów pędnych, a podsumowanie podawało dotąd tylko liczbę przejazdów, sumę kilometrów i wpisy bez powrotu. Nie dało się sprawdzić na ekranie, czy karta wyjdzie kompletna
- [x] Znaczniki pokazują się **tylko gdy są niezerowe** — „0 min" przy każdym miesiącu byłoby szumem, a nie informacją
- [x] Rząd znaczników zamieniony z `Row` na `Wrap` — pięć pozycji nie mieści się w jednej linii na węższym telefonie i przy poprzednim układzie groziło przepełnieniem

### Druk karty na drukarce Bluetooth
- [x] **Karta dołącza do raportu i przekazania mienia** — dotąd druk termiczny miały tylko te dwa dokumenty. Trzecia ikona w pasku, ten sam przepływ: wybór drukarki, uprawnienie, połączenie, wysyłka
- [x] Geometria się zgadza i nie wymagała niczego nowego: drukarka ma 208 bajtów na wiersz, czyli **1664 punkty przy 201 DPI ≈ 210 mm**, dokładnie szerokość A4. Karta w A4 poziomo po obrocie o 90° układa się wzdłuż taśmy tak samo jak raport
- [x] `TripCardPdf.bytes` dopisane obok `generateAndPrint` i `generateAndShare` — jak `ReportPdf.bytes` i `HandoverPdf.bytes`
- [x] Trzy drogi wyjścia opisane typem `_CardOutput` zamiast flagi `bool share` — przy trzech wariantach flaga przestała cokolwiek tłumaczyć

### Druk pustej karty
- [x] **Miesiąc bez przejazdów nie blokuje już druku.** Wcześniej komunikat „nie ma czego drukować" zamykał sprawę — a papierową kartę zakłada się **na początku miesiąca** i wypełnia długopisem w trakcie, więc czysty formularz z nagłówkiem pojazdu i pustymi wierszami jest osobną, sensowną potrzebą
- [x] Komunikat pytania podaje miesiąc **w nawiasie**, nie po przyimku — `PolishText.monthLabel` zwraca mianownik, więc pierwsza wersja brzmiała „W wrzesień 2026". Wyszło dopiero na emulatorze; test pilnuje, żeby nie wróciło
- [x] Zamiast blokady jest pytanie („Karta wyjdzie z nagłówkiem pojazdu i pustymi wierszami"), żeby nikt nie oddał gminie pustej kartki przez pomyłkę

### Testy
- [x] **8 nowych testów widoku ewidencji** ([trips_list_test.dart](test/widgets/trips_list_test.dart)) — ostrzeżenie przy braku wszystkich norm i przy braku jednej, brak ostrzeżenia przy komplecie, minuty w podsumowaniu, brak zer, trzy drogi druku, pytanie o pustą kartę wraz z działającym „Anuluj". Łącznie **166 testów**
- [x] Cztery pojazdy przygotowane w `setUp`, a testy różnią się wyborem z listy — druga po trip_form okazja, w której zapis do Hive w ciele `testWidgets` zawiesiłby test na głucho

### Świadomie nie zrobione
- **Ewidencja nadal nie ma widoku rocznego ani zbiorczego dla wszystkich pojazdów.** Wynika to wprost z zasady „karta = pojazd + miesiąc" (feature/026) i przy rozliczeniu rocznym oznacza wydrukowanie dwunastu kart osobno. Do zmiany dopiero, gdyby ktoś to zgłosił jako realną uciążliwość — na razie to domysł, a nie potrzeba

## Zrobione (chore/039-klucz-podpisu)
Wydania idą wreszcie na **własnym kluczu**, a nie na debugowym. Sprawa wyszła
przy przygotowywaniu APK do rozdania kolegom.

### Dlaczego akurat teraz
- [x] **Klucz debug na tym komputerze jest nowy** — powstał przy stawianiu Android SDK (ważny od 2 września 2026). APK zbudowany tutaj i tak **nie był zgodny** z wcześniejszymi: aktualizacja odmawiałaby instalacji, a logowanie Google zwracałoby błąd 10, bo Google Cloud zna odcisk starego keystore'a
- [x] Czyli koszt „odinstaluj i strać dane lokalne" **został już poniesiony** przez zmianę komputera — niezależnie od tego, co zrobimy. To czyni ten moment najtańszym możliwym na przejście na własny klucz: ból raz, przy najmniejszej liczbie użytkowników, zamiast drugi raz przed publikacją w Play Store
- [x] Backlog trzymał to jako blokera nr 1 przed publikacją od feature/031

### Co zostało zrobione
- [x] **Keystore `osp-app-upload.jks`** — RSA 4096, ważny do stycznia 2054, alias `upload`. Leży **poza repozytorium**, w `C:/Users/Lenovo/.keys/`, żeby nie dało się go wciągnąć do archiwum projektu ani przypadkiem zacommitować
- [x] **`android/key.properties`** z hasłami i ścieżką — plik jest w `android/.gitignore` (od `chore: zabezpieczenie .gitignore przed commitem sekretów`), sprawdzone przez `git check-ignore`
- [x] **`signingConfigs` w [build.gradle.kts](android/app/build.gradle.kts)** czyta te dane, a `buildTypes.release` z nich korzysta. Zniknął TODO „Add your own signing config", który wisiał od pierwszej gałęzi
- [x] **Zapasowe zachowanie, gdy `key.properties` nie ma** — na świeżym klonie, u innej osoby albo w CI build release nadal działa, tylko na kluczu debug. Inaczej `git clone` + `flutter build apk --release` przestałby przechodzić u kogokolwiek poza jednym komputerem
- [x] Podpis zweryfikowany na gotowym pliku: `apksigner verify --print-certs` pokazuje `CN=Dawid Mionskowski, O=Raporty OSP` i odcisk `b48dc9c8…`, zgodny z keystore'em
- [x] Wersja release **uruchomiona na emulatorze** — fix/025 dotyczył zawieszania się właśnie release'u na ekranie startowym, więc sam fakt zbudowania nie wystarcza za sprawdzenie

### Czego pilnować
- **Utrata keystore'a oznacza koniec aktualizacji.** Po publikacji w Play Store aplikacji podpisanej innym kluczem nie da się zaktualizować — trzeba by wydać ją pod nowym identyfikatorem i stracić wszystkich użytkowników. Plik i hasło muszą mieć kopię poza tym komputerem
- **SHA-1 do dopisania w Google Cloud** przed testami z logowaniem — bez tego działa wyłącznie tryb offline. Odcisk jest w sekcji „Przed publikacją" wyżej

## Zrobione (fix/040-przeglad-kodu)
Przegląd na prośbę Dawida: jakość, komentarze i logi, testy, magic numbers,
duplikaty, kod do wydzielenia, pamięć, idempotencja. Naprawione wyłącznie to,
co dało się potwierdzić — reszta opisana niżej jako znaleziska bez zmian w kodzie.

### Naprawione duplikaty
- [x] **Reguła badań lekarskich żyła w trzech miejscach** — próg „30 dni do końca ważności" był wpisany z ręki w modelu, w ostrzeżeniu formularza ratownika i w podpowiedzi daty w tym samym formularzu. Formularz **odtwarzał całą kaskadę warunków** zamiast użyć gotowych getterów modelu, więc zmiana progu w modelu dałaby aplikację, która na liście ostrzega, a w formularzu jeszcze nie. Wprowadzone `Firefighter.medicalExamWarningWindow` i `MedicalExamStatus` (cztery stany zamiast kaskady `if`), formularz liczy stan przez `MedicalExamStatusX.of`
- [x] **Format godziny `HH:mm` powielony siedem razy** — dwa razy jako lokalna funkcja `formatTime`, cztery razy wklejony w środek widżetu, raz jako `DateFormat('HH:mm')` w karcie drogowej. Format daty `dd.MM.yyyy` — **piętnaście** razy, w tym na wydrukach
- [x] **Nowy [time_format.dart](lib/core/utils/time_format.dart)** w `core/utils`, obok istniejących `PolishText` i `FileNames`. Formaty są konwencją całej aplikacji, a nie parametrem układu strony — w odróżnieniu od rozmiarów czcionek i szerokości kolumn, które świadomie zostają przy swoich wydrukach
- [x] **`dynamic ff` w dwóch sygnaturach** ([firefighters_screen.dart](lib/screens/firefighters/firefighters_screen.dart)) zamienione na `Firefighter`. `dynamic` wyłączał sprawdzanie typów przy każdym `ff.isMedicalExamExpired` — literówka w nazwie gettera przeszłaby kompilację i wywaliła się dopiero na telefonie

### Naprawiona nadmiarowa praca przy starcie
- [x] **`ensureDefaultThreats` przepisywał trzy rekordy przy każdym uruchomieniu** aplikacji i po **każdym** pobraniu z Dysku, mimo że wynik był identyczny. Teraz zapisuje tylko wtedy, gdy lista podtypów faktycznie się zmienia. Wynik bez zmian — pilnują tego dwa testy: jeden po tożsamości obiektów w pudełku, drugi porównuje stan po jednym i po trzech przebiegach

### Testy — trzy funkcje bez ani jednego testu
Wszystkie czyste i deterministyczne, a **dwie z nich powstały właśnie dlatego, że ich powielone wersje się rozjechały**. Wydzielenie naprawiło objaw, ale nic nie pilnowało wyniku.
- [x] **`PolishText`** — 23 przypadki, w tym nastki 12–14, które w kopiach sprzed refactor/034 były **realnym błędem** („12 miejsca" zamiast „12 miejsc"), nieszkodliwym tylko dlatego, że pojazd ma najwyżej 6 miejsc. Przejazdów w miesiącu bywa kilkanaście
- [x] **`FileNames`** — sanityzacja, sortowalność dat, powtarzalność wyniku dla tej samej nazwy. To ostatnie jest sednem wydzielenia: wcześniej ta sama miejscowość dawała różne nazwy pliku w PDF-ie i na Dysku
- [x] **`PdfOutput.wrapText`** — dopełnianie pustymi liniami, dzielenie po słowach, dokładanie nadmiaru do ostatniej linii zamiast obcinania
- [x] **`Firefighter.medicalExamStatus`** — cztery stany plus test, że formularz i model liczą to samo
- [x] Łącznie **198 testów** (było 158)

### Sprawdzone i czyste — bez zmian w kodzie
Zapisane, żeby następny przegląd nie zaczynał od zera.
- **Zwalnianie zasobów**: każde pole typu `TextEditingController`, `FocusNode`, `PageController` i `ScrollController` sprawdzone z osobna — wszystkie mają `dispose`. Timer auto-synchronizacji i subskrypcja połączenia są anulowane
- **Nasłuch fokusu w wyborze ratownika** ([step_crew.dart](lib/screens/reports/steps/step_crew.dart)) — jedyne `addListener` w projekcie. Przypina się tylko przy zmianie `FocusNode`, odpina poprzedni i sprząta w `dispose`. Lekcja z refactor/034 została tu zastosowana poprawnie
- **Idempotencja migracji startowych**: `backfillTripsFromReports` trzyma listę przerobionych raportów, `fillMissingRouteFrom` rusza wyłącznie puste pola, `rechain` zwraca tylko faktycznie zmienione przejazdy. Powtórny przebieg każdej z nich nie zapisuje niczego
- **`rechain` nie podbija `updatedAt`** — i tak ma być. Stan licznika przed wyjazdem jest **wyliczany** z przejazdów pojazdu, a `addTrip` przelicza łańcuch po każdym pobraniu z Dysku, więc każde urządzenie dochodzi do tej samej wartości samo. Podbijanie znacznika robiłoby ruch w synchronizacji bez powodu
- **Obsługa błędów**: 27 bloków `catch`, wszystkie pokazują błąd użytkownikowi albo przez stan ekranu, albo przez pasek. Jedyny „cichy" to `isFolderAccessible` w usłudze Dysku, gdzie zwrócenie `false` **jest** wynikiem sondy

### Znalezione, świadomie niezmienione
- [x] **`FileNames.sanitize` kaleczy polskie znaki** — `\w` w Darcie to tylko ASCII, więc „Żukowo" dawało `ukowo`, a „Łódź" samo `d`. **Naprawione w tej samej gałęzi po decyzji Dawida** — opis niżej
- **Druk Bluetooth alokuje jednorazowo ~62 MB** — `Printing.raster` renderuje stronę w podwójnej gęstości (`201,3 × 2 ≈ 402 DPI`), co dla A4 daje ok. 3325 × 4700 px, czyli 15,6 mln pikseli RGBA. Sterta procesu w pomiarach z feature/032 miała limit 192 MB. To rachunek, nie zaobserwowana awaria. **Zostaje bez zmian — decyzja Dawida: jakość wydruku jest potwierdzona i ma taka pozostać.** Zmniejszenie nadpróbkowania obniżyłoby zużycie czterokrotnie kosztem czytelności druku, więc nie jest to kompromis do przyjęcia. **Zmienione w fix/054**, bo ta pamięć wyłączała aplikację (`OutOfMemoryError`): strona od razu w rozdzielczości drukarki. Pomiar 11.11.2026 na raporcie, przekazaniu i obu stronach karty drogowej (pdfium jak w Androidzie, próg 176): czerni tyle samo (0 do +6 %), ok. 15 % punktów na krawędziach przesuniętych o jeden, w powiększeniu najdrobniejszego tekstu bez widocznej różnicy — renderer sam wygładza krawędzie, jak dawne uśrednianie. Do potwierdzenia wydrukiem na NETUM. **Wydruk nie potwierdził** (Dawid, 15.11.2026: „zdecydowanie za słaby") — **nadpróbkowanie wróciło w fix/059**, renderowane w pasach, bez obrazu całej strony w pamięci

### Polskie znaki w nazwach plików — naprawione
Sanityzacja dotyczy **wyłącznie nazw plików**. Nazwiska na wydrukach i ekranach
idą surowe, czcionką z pełnym polskim zestawem — sprawdzone przy okazji, bo
pytanie brzmiało wprost, czy ucierpią (nie ucierpiały).

- [x] **Transliteracja zamiast kasowania** — ą→a, ć→c, ę→e, ł→l, ń→n, ó→o, ś→s, ź/ż→z, w obu wielkościach. „Żukowo" daje `Zukowo`, „Łódź" — `Lodz`, „Miejscowe Zagrożenie" — `Miejscowe_Zagrozenie`. Musi iść **przed** czyszczeniem, bo `\w` w Darcie jest tylko ASCII
- [x] **Czyste ASCII, a nie zachowane polskie znaki** — nazwy trafiają mailem do gminy i KP PSP, a starsze klienty poczty potrafią poprzestawiać znaki w nazwie załącznika. Transliteracja jest odporna i nadal czytelna
- [x] **Migracja bez duplikatów na Dysku** — `writeJsonFile` przyjmuje teraz `legacyFileName`. Gdy pliku nie ma pod nową nazwą, szuka go pod starą i **aktualizuje razem ze zmianą nazwy**, bo `files.update` przyjmuje nazwę w tym samym wywołaniu. Bez tego pierwsza synchronizacja po aktualizacji zostawiłaby stary plik i utworzyła obok drugi z tą samą treścią — jednostka zobaczyłaby każdy raport podwójnie
- [x] **`FileNames.sanitizeLegacy`** trzyma starą regułę wyłącznie na potrzeby tego wyszukiwania. Do niczego nowego nie jest używana
- [x] Pobieranie z Dysku jest niezależne od nazw — czyta zawartość wszystkich plików JSON w folderze — więc tam nie było czego zmieniać
- [x] Testy: komplet polskich liter w obu wielkościach, kontrola że wynik jest zawsze czystym ASCII, oraz strażnik starej reguły. Łącznie **202 testy**

## Zrobione (chore/041-wersja-1.6.0)
- [x] **Wersja podbita z `1.5.0+10` na `1.6.0+11`** — numer stał niezmieniony od **przed** refactor/036, czyli przez sześć gałęzi. Efekt był taki, że paczka leżąca na Dysku i paczka zbudowana dzisiaj miały w środku **ten sam numer**, mimo innego klucza podpisu, poprawek ewidencji, transliteracji nazw plików i całej reszty. Obie pokazywały „Wersja 1.5.0 (10)" w „O aplikacji" i nie dało się ich odróżnić inaczej niż po dacie pliku
- [x] `versionName` **1.6.0** — widoczny dla ludzi, w „O aplikacji" i docelowo w Play Store. Podniesiony numer pomocniczy, a nie poprawkowy, bo zakres zmian to uzasadnia
- [x] `versionCode` **11** — ten, którego faktycznie używa Android: blokuje cofnięcie wersji i po nim Play ustawia kolejność wydań
- Przy **tej** wymianie podbicie nie pomaga w aktualizacji — koledzy i tak muszą odinstalować starą wersję z powodu zmiany klucza podpisu (chore/039). Wartość jest inna: od teraz wiadomo, kto co ma, a kolejne wydania będą się aktualizować normalnie
- **Do rozdania idzie `app-release.apk`** (wariant uniwersalny, wszystkie architektury w jednym pliku). Warianty per architektura mają `versionCode` podbity o tysiące (2011, 3011, 4011), więc mieszanie ich z uniwersalnym blokuje instalację jako cofnięcie wersji — rozdajemy konsekwentnie jeden wariant

## Zrobione (fix/042-godziny-przejazd-raport)
Zgłoszenie Wojtka: „w ewidencji wyjazdów uzupełniłem godzinę, a w liście
wyjazdów ta godzina się nie zaktualizowała". Diagnoza pokazała błąd poważniejszy
niż zgłoszony, a przegląd tej samej klasy błędów — kilka kolejnych przypadków
cichej utraty danych.

### Godziny z ewidencji do raportu — i nic nie ginie po restarcie
- [x] **Synchronizacja szła tylko w jedną stronę** (raport → przejazd). Godzina wpisana w ewidencji nie trafiała do raportu, a co gorsza **uzgadnianie przy każdym starcie i po każdym pobraniu z Dysku cofało ją po cichu** do wartości z raportu. To samo z kierowcą i „dokąd" poprawionymi w ewidencji
- [x] **Godziny zmienione w przejeździe wracają do raportu**: odjazd pierwszego i powrót ostatniego zastępu. Przy jednym wozie to po prostu te same godziny. Tylko dla pól faktycznie zmienionych, tylko gdy przejazd jest z dnia raportu i gdy użytkownik może edytować raport. Godzina w raporcie **nigdy** nie zmienia się na pustą
- [x] **Ochrona ręcznych poprawek** — nowe pole `VehicleTrip.overriddenFields` (Hive 24, synchronizowane). Pole zmienione w formularzu przejazdu, a nadal różne od raportu, nie jest nadpisywane przez uzgadnianie. Zmiana tego samego pola **w raporcie** wygrywa (ostatnia edycja) i zdejmuje ochronę
- [x] **Zmiana godzin jednego wozu nigdy nie zmienia przejazdu drugiego** — przy dwóch zastępach powrót GBA wpisywał się dotąd jako zmyślony powrót GLM, który mógł być jeszcze na akcji. Drugi przejazd dostaje zamrożenie swoich godzin
- [x] Formularz porównuje z **migawką z chwili otwarcia**, nie z obiektem Hive — ten zmienia się w miejscu przy uzgadnianiu w tle i zmiana kolegi brała się za zmianę wpisaną tutaj
- [x] **Uzgadnianie w tle stempluje przejazd stemplem raportu, nie „teraz"** — automatyczna zmiana z jednego telefonu przebijała prawdziwą edycję z innego
- [x] Plik przejazdu ze **starszej wersji aplikacji** (bez ochrony) nie cofa poprawek — poprawione pola bierzemy z telefonu
- [x] W formularzu przejazdu: notka „Powiązany z wyjazdem nr … — zmienione godziny trafią też do raportu" (albo informacja, że raport może zmienić tylko autor/admin), **komunikat po zapisie**, przycisk **wyczyszczenia godziny przyjazdu** (dotąd raz wpisanej nie dało się cofnąć do „jeszcze nie wrócił")
- [x] **Pojazd w przejeździe z raportu jest zablokowany** — po zmianie wozu kolejny zapis raportu tworzył „brakujący" przejazd pod tym samym identyfikatorem i kasował licznik, minuty i uwagi. Kreator dodatkowo nie nadpisuje już istniejącego przejazdu
- [x] Zweryfikowane na emulatorze: przyjazd zmieniony w ewidencji → raport pokazuje nową godzinę → po restarcie aplikacji przejazd ją zachowuje

### Kreator wyjazdu
- [x] **Autor raportu nie był zapisywany** (`createdBy` zawsze puste), więc reguła „edytuje autor albo administrator" dla raportów w praktyce nie działała — każdy mógł zmienić każdy raport. Przy edycji autor zostaje ten sam. Stare raporty zostają edytowalne dla wszystkich, bo autora nie da się odtworzyć
- [x] Edycja raportu kasowała też `operationCommanderId`
- [x] **Powrót po północy** — kreator składał godzinę powrotu z datą wyjazdu: akcja 23:10–1:30 trwała minus 21 godzin (statystyki), a ta godzina szła do ewidencji. Jedna reguła `OvernightReturn` dla kreatora, formularza przejazdu i migracji: przesunięcie o dobę tylko, gdy akcja trwałaby do 12 h. **Literówka** (14:50 → 14:05) zostaje, żeby statystyki dalej pokazywały raport do poprawki, zamiast doliczać mu dobę. Migracja istniejących raportów przy starcie, bez stempla (każdy telefon liczy to samo)
- [x] Data raportu bez godziny (porównania „ten sam dzień" wychodziły fałszywie); tuż po północy podpowiedź wyjazdu 0:00 zamiast 23:xx **tego samego** dnia
- [x] Raporty z jednego dnia układają się na liście po godzinie wyjazdu, a nie losowo

### Synchronizacja — utrata danych, potwierdzona na kodzie
- [x] **Daty badań lekarskich kasowały się przy każdej synchronizacji** — mapowanie ratownika na Dysk w ogóle ich nie zawierało. W jednostce z synchronizacją funkcja z feature/006 nie działała. Teraz są, a plik zapisany starszą wersją (bez klucza) nie kasuje daty lokalnej. Mapowanie upublicznione i objęte strażnikiem listy kluczy
- [x] **Dokumenty: najpierw pobieramy, potem wysyłamy.** Dotąd każdy telefon przy każdej synchronizacji najpierw nadpisywał Dysk swoją — często starą — kopią wszystkich raportów i przejazdów, więc poprawki istniejących dokumentów praktycznie nie docierały do kolegów. Listy (ratownicy, pojazdy) zostają po staremu — patrz „Do zrobienia"
- [x] **Pobieranie widziało najwyżej 100 plików na folder** (brak stronicowania). Folder przejazdów przekracza to w kilka miesięcy — reszta po cichu nie docierała na inne telefony ani na nowy telefon
- [x] **Dwa przejazdy wozu z jednego dnia nadpisywały jeden plik na Dysku** — nazwa brała 8 pierwszych znaków id, a ręczne przejazdy mają `trip_<milisekundy>`, więc prefiks „trip_179" był wspólny dla miesięcy wpisów. Teraz stały skrót całego id (`FileNames.shortHash`, FNV-1a). Migracja nazw obejmuje obie starsze reguły i przejmuje stary plik **tylko wtedy, gdy leży w nim ten sam dokument**
- [x] **Usunięcie ratownika z kartoteki kasowało jego nazwisko** we wszystkich dawnych przejazdach alarmowych (karty drukowały się bez kierowcy)
- [x] **Listy nie odświeżały się po synchronizacji** — raport kolegi pojawiał się dopiero po restarcie aplikacji. Teraz wszystkie listy i dane jednostki odświeżają się po każdym pobraniu, także po częściowo udanym
- [x] **Wylogowanie kasowało pełną nazwę jednostki, ulicę remizy i sparowaną drukarkę**, a zostawiało zapisane połączenie — po restarcie aplikacja sama łączyła się z powrotem ze starą jednostką, także na innym koncie
- [x] Szybkie pobranie raportów przed kreatorem od razu uzgadnia ewidencję (nie w trakcie pełnej synchronizacji)

### Środowisko
- [x] **Generator adapterów Hive nie działał od fix/038** — `?normsNotice` (nowa składnia Darta) wywracał analizator w `hive_generator`, więc `build_runner` nie generował niczego dla całego projektu. Nikt tego nie zauważył, bo od tamtej pory nie zmieniano modeli. Zamienione na `if (x != null) x` z komentarzem
- [x] **Wymagany Flutter ≥ 3.44** zapisany jawnie w `pubspec.yaml` — chore/037 podniósł go po cichu (`print_bluetooth_thermal` 1.2.4), więc na komputerze z 3.41 nie działało nawet `pub get`. Ten komputer podniesiony do 3.47.5
- [x] Testy: **237** (było 202) — scenariusz zgłoszenia, dwa wozy i „ping-pong", brak uprawnień, nocna akcja vs literówka, raport chwilowo nieobecny, stempel zamrożenia, plik ze starej wersji, data badań, skrót nazwy pliku z wartościami wzorcowymi

### Do zrobienia — znalezione przy przeglądzie, poza zakresem tej gałęzi
Kolejność według wagi.

**Przed rozdaniem kolejnej wersji**
- [x] ~~Klucz wydań jest tylko na drugim komputerze~~ — laptopa już nie ma, klucz przepadł; zastąpiony nowym w chore/043 niżej. Pierwotny opis: (`C:/Users/Lenovo/.keys/`). APK zbudowany na tym komputerze podpisuje się kluczem debug **bez ostrzeżenia** — nie zaktualizuje 1.6.0 u kolegów. Wydania budować tam albo przenieść keystore i `key.properties` (bezpiecznie, nie przez repo). Rozważyć, żeby build release bez `key.properties` kończył się błędem zamiast cicho spadać na klucz debug. I potwierdzić, że keystore ma kopię poza komputerem
- [x] **SHA-1 klucza wydań w Google Cloud** — odcisk klucza z chore/045 (patrz „Przed publikacją"). Bez tego wersja wydania zwraca przy logowaniu błąd 10 — **podmienione 15.10.2026**
- [x] **Tryb ekranu zgody OAuth** — w „Testing" zalogują się tylko konta dopisane jako testerzy, a zgoda wygasa po 7 dniach. Do sprawdzenia razem z SHA-1 — **zrobione 19.11.2026**: „W wersji produkcyjnej” (store/sklep-play.md); w 2.0 tylko e-mail i profil
- [x] **Wszyscy w jednostce na tej samej wersji** (fix/044: `syncFormat` w `unit_config.json`) — stare wersje nie znają ochrony poprawek ani daty badań. Rozważyć minimalną wersję w `unit_config.json` z komunikatem „zaktualizuj"

**Synchronizacja** — zrobione w fix/044, szczegóły niżej
- [x] **Usuwanie nie działa w jednostce** — usunięty raport, przejazd czy przekazanie wraca z Dysku przy najbliższej synchronizacji (plik zostaje, pobieranie dodaje go z powrotem). Nie da się też usunąć danych osoby (RODO). Potrzebne znaczniki usunięcia respektowane przy pobieraniu
- [x] **Listy ratowników i pojazdów bez stempli per wpis** — wygrywa telefon, który wysłał ostatni; edycja administratora może zostać losowo cofnięta. Potrzebne `updatedAt` per wpis i scalanie po id
- [x] **Token Google nie jest odświeżany** — `GoogleAuthService` pobiera nagłówki raz (przy logowaniu/starcie), a `GoogleDriveService` trzyma klienta z nimi na stałe. Token żyje ok. godzinę, więc aplikacja trzymana dłużej w tle dostaje 401 przy każdej automatycznej synchronizacji, aż do restartu. Potwierdzone w kodzie; poprawka (świeże `authHeaders` przed synchronizacją) wymaga testu z prawdziwym logowaniem
- [x] Wysyłka wszystkich dokumentów co 5 minut (ok. 3 wywołania API na rekord) — wysyłać tylko zmienione
- [x] Jeden uszkodzony plik na Dysku przerywa całą synchronizację — parsować każdy plik osobno
- [x] Duplikaty plików po zmianie reguł nazw, gdy telefony są na różnych wersjach — docelowo dopasowanie po id rekordu (`appProperties`), nie po nazwie
- [x] Test na **dwóch telefonach z różnymi kontami Google** — wykonany przy 1.7.1 i **nie przeszedł** (dołączenie kodem z innego konta niemożliwe); przyczyna i naprawa w fix/046 — **zaliczony 11.11.2026**: wyjazd 0017/2026 dodany przez kolegę z jego konta Google widać na telefonie Dawida, „Zapisano na Dysku jednostki"

**Druk** — zrobione w fix/044, szczegóły niżej
- [x] **Druk BT karty drogowej drukuje tylko pierwszą stronę** — `BluetoothPrintService` rasteryzuje `.first`, a karta ma dwie strony, więc **rozliczenie paliwa nigdy nie wychodzi** na drukarce BT (komunikat mimo to mówi „Wysłano")
- [x] Układ rozliczenia na karcie drogowej łamie asercję biblioteki `pdf` (`childSize <= maxChildExtent`) — w trybie debug wydruk karty się wywala, w release może przycinać pole. Brak testu generowania karty

**Drobne**
- [x] „Skąd" celowo wyczyszczone wraca przy starcie (nie da się odróżnić „puste, bo stare" od „puste celowo") — **naprawione w fix/087**: uzupełnianie pustego „Skąd” adresem remizy już tylko przy zapisie **zmienionego** adresu w Ustawieniach; przy starcie, po synchronizacji i przy zapisie innych ustawień — nie
- [x] Przekazanie mienia: zmiana powiązanego wyjazdu nadpisuje ręcznie wpisane miejsce, datę i **godzinę** (bierze godzinę wyjazdu, nie przekazania) — **naprawione w fix/087**: wybór wyjazdu zmienia miejsce i datę tylko, gdy nie poprawiono ich ręcznie (także przy edycji zapisanego przekazania), a godziny nie rusza wcale — na druku to „W dniu … o godzinie … przekazuję”, chwila przekazania, a nie wyjazdu z remizy
- [x] Nocna akcja z drugim wozem wyjeżdżającym po północy — jego przejazd ma datę D+1 i nie liczy się do godzin raportu — **mała poprawka w fix/088** (Dawid 30.11.2026: „zrób małą nocną poprawkę"): poprawka godzin drugiego wozu w ewidencji przechodzi do raportu. (1) Godzin raportu liczonych z przejazdów nie liczy się już tylko z dnia raportu — także z następnego dnia, gdy wóz wyjechał najpóźniej 12 godzin po pierwszym zastępie (`TripFromReport.tripsOfAction`, ta sama granica co powrót po północy). (2) Odjazd wpisany w przejeździe z raportu, np. 0:30 przy akcji od 23:00, sam przenosi datę przejazdu na następny dzień, z komunikatem — wcześniej przejazd zostawał w dniu raportu, a raport **cofał godzinę wyjazdu na 0:30 tego samego dnia** (gorszy wariant, znaleziony przy tej poprawce)
- [x] **Godziny osobno dla każdego zastępu już w kreatorze** (duża wersja powyższego) — **zrobione w feature/090** (Dawid 30.11.2026: „raport, który dajemy do PSP, musi być poprawny — jeden wóz o 13, drugi o 16, nie możemy dać obydwu tej samej godziny"). Na potwierdzeniu udziału każda osoba ma kolumnę „Czas udziału w działaniach ratowniczych", z której liczy się ekwiwalent — wcześniej wszyscy dostawali godziny całej akcji. Szczegóły niżej, przy feature/090
- [x] Brak dziennika błędów do diagnozy zgłoszeń (błędy idą tylko do `debugPrint`) — **naprawione w fix/087**: ostatnie 30 błędów (ekran, aplikacja, synchronizacja) w pamięci telefonu; „Zgłoś problem” dokłada do treści e-maila wersję aplikacji i 10 ostatnich — widać je przed wysłaniem. Czyszczone z danymi jednostki. Przy okazji: temat e-maila bez „+” zamiast spacji
- [x] ~~`allowBackup` domyślnie włączony — kopia Androida wysyła bazę (nazwiska, telefony, daty badań) na prywatne konto Google członka. Decyzja do podjęcia i opisania w polityce prywatności~~ — **zrobione w fix/047**: kopia wyłączona; do opisania w polityce prywatności (sekcja „Przed publikacją")

### Czego brakuje funkcjonalnie — z perspektywy prezesa, naczelnika i gminy
Nie ma tego w backlogu, uporządkowane od największej wartości:
- [ ] **Zestawienie godzin do ekwiwalentu** (art. 15 ustawy o OSP) — per strażak, per miesiąc/kwartał, zaokrąglenie w górę do pełnej godziny, stawka z uchwały gminy, PDF/CSV. Dane już są w raportach. Warunek: poprawne godziny powrotu (ta gałąź)
- [ ] **Ewidencja szkoleń, ćwiczeń i zbiórek z listą obecności** — ekwiwalent należy się też za nie, a dziś jedynym śladem jest cel przejazdu „Ćwiczenia"
- [ ] **Kwalifikacje z datami ważności** (szkolenie podstawowe, KPP ważne 3 lata, RT, kierowca-konserwator) — dziś KPP to sam przełącznik bez daty
- [ ] **Terminy pojazdów** (badanie techniczne, OC, przeglądy urządzeń) — wypełniłyby też pustą ramkę „Zapisy dotyczące obsług technicznych" na karcie
- [ ] **Panel „Terminy" na ekranie głównym** — badania, kwalifikacje, pojazdy wygasające w 30 dni
- [ ] **Wykaz ratowników** (PDF/CSV) do gminy i KP PSP — dane są, brak wydruku
- [ ] **Historia udziału strażaka w działaniach** za wiele lat — do świadczenia ratowniczego
- [ ] **Eksport i kopia zapasowa** (plik + import, CSV) — dziś w trybie offline dane są tylko w telefonie
- [ ] **RODO**: ~~„Usuń dane z tego telefonu" po odejściu z jednostki~~ (**zrobione w fix/047** — „Wyloguj i usuń dane"), okres przechowywania danych osób przejmujących mienie, klauzula dla członków
- [ ] ~~**Przeniesienie jednostki na konto OSP** — folder leży na prywatnym Gmailu założyciela~~ — od fix/046 jednostkę zakłada się na koncie jednostki i przechodzi na własne konto; własność plików i umowę powierzenia danych rozwiązuje dopiero dysk współdzielony — [PLAN_DYSK_WSPOLDZIELONY.md](PLAN_DYSK_WSPOLDZIELONY.md)
- [ ] Numer zdarzenia z systemu PSP na potwierdzeniu udziału — do ustalenia z KP PSP
- [ ] Ewidencja sprzętu i jego przeglądów (ODO, butle, pilarki) — duże, na później

## Zrobione (chore/043-nowy-klucz-podpisu)
Laptopa Lenovo już nie ma, a z nim przepadł klucz wydań z chore/039 — nie było
kopii. Wersji 1.6.0 podpisanej tamtym kluczem nie da się już zaktualizować.
Decyzja Dawida: nowy własny klucz (zamiast klucza debug tego komputera, który
pozwoliłby właścicielom 1.5.0 zaktualizować się bez odinstalowania, ale
wymagałby kolejnej zmiany przed Sklepem Play).

- [x] **Keystore `osp-app-upload.jks`** — RSA 4096, alias `upload`, ważny do 15.02.2054, `CN=Dawid Mionskowski, O=Raporty OSP, C=PL`. Leży **poza repozytorium** w `C:/Users/Mio/.keys/`
- [x] Odciski: SHA-1 `59:9C:CA:C1:B1:E1:B1:35:5E:76:11:11:B0:53:B8:51:78:6A:FD:6D`, SHA-256 `6A:A9:06:EE:89:02:C8:D2:46:D1:43:91:34:90:00:48:B4:CC:01:A5:DE:FB:36:1D:AA:15:86:BF:C3:AF:0D:6B`
- [x] `android/key.properties` z losowym hasłem — ignorowany przez git (sprawdzone `git check-ignore`)
- [x] **Build release bez `key.properties` ostrzega głośno** zamiast po cichu podpisywać kluczem debug — dokładnie to groziło przy zmianie komputera
- [x] Podpis sprawdzony na gotowym pliku (`apksigner`), wersja 1.6.1 (12) uruchomiona na czystym emulatorze
- [x] Kopia klucza z hasłem i instrukcją przygotowana w `Pobrane/OSP-klucz-KOPIA`

### Do zrobienia przez Dawida
**Nieaktualne od chore/045** — ten klucz też przepadł razem z komputerem.
Odpowiedniki tych trzech pozycji dla nowego klucza są w sekcji chore/045
na końcu pliku.
- [x] ~~Kopia tamtego klucza~~ — bezprzedmiotowe, klucza już nie ma. Pierwotny opis: **Kopia klucza w dwóch miejscach poza komputerem** (pendrive + prywatny Dysk), hasło w menedżerze haseł, potem usunąć folder z „Pobrane". Utrata klucza drugi raz = znowu wszyscy odinstalowują
- [x] ~~Nowy klient OAuth~~ — klient „Raporty OSP – wydania" powstał 30.09.2026 z odciskiem `59:9C:…`; po chore/045 wymaga podmiany odcisku. Pierwotny opis: **Nowy klient OAuth w Google Cloud** z nowym SHA-1 (patrz „Przed publikacją"). Stary klient z odciskiem `D0:EB:…` zostaje — to klucz debug tego komputera, potrzebny do testów na emulatorze
- [x] ~~Przejście kolegów na 1.6.1~~ — przeniesione do chore/045 (wersja 1.7.0, nowy klucz). Pierwotny opis: **Przejście kolegów na 1.6.1**: najpierw synchronizacja na starej wersji (żeby dane były na Dysku), potem odinstalowanie, instalacja 1.6.1, logowanie Google i dołączenie do jednostki kodem zaproszenia z Ustawień. Kto pracował w trybie offline (bez logowania), straci dane lokalne

### Czego pilnować
- Emulator OSP_Test ma aplikację podpisaną kluczem debug. Wersji release z nowym kluczem nie da się na nim zainstalować przez `adb install -r` bez odinstalowania (i utraty danych testowych) — do sprawdzania wydań służy czysty emulator **OSP_IT**

## Zrobione (fix/044-synchronizacja-druk)
Wszystkie pozycje „Synchronizacja" i „Druk" z przeglądu w fix/042, plus jedna
nowa, poważna, znaleziona przy okazji: **bez internetu nie drukował się żaden
dokument**.

### Druk
- [x] **Czcionki w paczce aplikacji zamiast z internetu** — wszystkie cztery dokumenty pobierały Open Sans z serwerów Google przez `PdfGoogleFonts`, a pakiet `printing` trzyma je tylko w pamięci (`PdfMemoryCache`). Po każdym uruchomieniu aplikacji pierwszy wydruk potrzebował internetu — **bez zasięgu na miejscu zdarzenia nie drukował się ani raport, ani przekazanie mienia**. Teraz te same pliki czcionek (identyczny wygląd wydruków) są w `assets/fonts`, ładowane raz przez `PdfOutput.theme()`. Licencja SIL OFL jedzie w paczce i jest zarejestrowana w `LicenseRegistry` — tego wymaga przy rozpowszechnianiu czcionki
- [x] **Drukarka Bluetooth dostaje każdą stronę**, nie tylko pierwszą — karta drogowa ma co najmniej dwie, więc rozliczenie paliwa nigdy nie wychodziło, choć aplikacja mówiła „Wysłano". Strony renderowane po kolei (jedna strona to kilkadziesiąt MB pamięci), wysyłane jako osobne zadania z krótką przerwą
- [x] **Karta drogowa w trybie debug się nie generowała** — suma szerokości kolumn tabel rozliczenia wychodziła o 5,7·10⁻¹⁴ pt większa niż przydział `Expanded` (błąd zaokrąglenia przy marginesach 18 pt), a biblioteka `pdf` sprawdza to asercją. Niewidoczny zapas 0,05 pt. Na papierze w wersji release różnicy nie było
- [x] **Testy generowania wszystkich czterech dokumentów** — dotąd żaden nie miał testu. Przechodzą bez sieci, więc pilnują też czcionek w paczce; sprawdzają liczbę stron (pusta karta: 2, pełny miesiąc: co najmniej 3)
- [x] Druk przez Bluetooth wielu stron **do sprawdzenia na prawdziwej drukarce** — przerwa 0,8 s między stronami dobrana na wyczucie, protokół drukarki nie opisuje kolejnych zadań — **potwierdzone przez Dawida 10.12.2026**: raporty i karty drukują się na NETUM

### Synchronizacja
- [x] **Usunięcia jeżdżą jako znaczniki** — usunięty raport, przekazanie, przejazd, ratownik czy pojazd zostaje w telefonie jako znacznik (ostatnia treść + `deleted`), który trafia na Dysk w miejsce rekordu. Wygrywa nowsze: usunięcie ze starszą kopią, późniejsza edycja z usunięciem. Znacznik blokuje też odtworzenie przejazdu przez uzupełnianie ewidencji i kreator. Pełna treść w znaczniku, żeby starsza wersja aplikacji nie wywracała się na brakujących polach
- [x] **Stempel `updatedAt` dla ratownika i pojazdu** (Hive 8 i 13) i scalanie list wpis po wpisie — dawniej lista z Dysku zastępowała lokalną w całości i wygrywał telefon, który wysłał ostatni. Dane jednostki (nazwa, adres remizy) też ze stemplem ostatniej zmiany na telefonie. Słownik zagrożeń scalany sumą zbiorów (podtypów nie da się usuwać)
- [x] **Najpierw pobieramy, potem wysyłamy — i tylko to, co się różni.** Pliki dokumentów rozpoznawane po identyfikatorze w treści, a nie po nazwie: to kończy duplikaty po zmianach reguł nazw i szukanie legacy-nazw. Pamięć plików (chwila modyfikacji + skrót treści) sprawia, że plik niezmieniony od poprzedniej synchronizacji nie jest nawet czytany. Synchronizacja bez zmian: **0 zapisów, 4 odczyty** (małe pliki konfiguracji) zamiast odczytu i zapisu wszystkiego co 5 minut
- [x] **Token Google odświeżany przed każdą synchronizacją**, a po odmowie (401) jeszcze jedna próba z tokenem wymuszonym na nowo. Klient Dysku czyta nagłówki przy każdym zapytaniu
- [x] **Uszkodzony plik jest pomijany**, zamiast przerywać synchronizację całej jednostki — liczba pominiętych w Ustawieniach
- [x] **`syncFormat` w `unit_config.json`** — jednostka z nowszym formatem danych blokuje synchronizację starszej wersji z komunikatem „zaktualizuj", zamiast pozwolić jej nadpisać dane, których nie rozumie. Ta wersja zapisuje format 2
- [x] Komunikat o błędzie synchronizacji znika po udanej synchronizacji (`copyWith` nie potrafił wyczyścić pola)
- [x] Zmiana jednostki (założenie, dołączenie, odłączenie) czyści pamięć plików poprzedniej — inaczej zapis mógłby trafić do plików starej jednostki
- [x] **Test „dwa telefony, jeden Dysk"** — atrapa Dysku w pamięci i dwie bazy Hive przełączane w jednym teście. 12 scenariuszy: usunięty raport i ratownik nie wracają, edycja po usunięciu przywraca, starsza kopia nie nadpisuje nowszej, synchronizacja bez zmian niczego nie wysyła, zmiana jednego raportu wysyła jeden plik, uszkodzony plik pominięty, dane jednostki nie nadpisane przed wysłaniem, nowszy format blokuje, usunięty przejazd nie wraca z ewidencji, z dwóch plików tego samego rekordu brany nowszy
- [x] Mapowania JSON przeniesione do `sync_json.dart` — korzysta z nich też baza przy usuwaniu
- [x] Testy: **255** (było 237), w tym pilnujący, że stempel ratownika i pojazdu przetrwa ponowne otwarcie bazy — bez pola w adapterze Hive znikał po restarcie, a w obrębie jednej sesji tego nie widać

### Czego pilnować
- **Stare wersje (≤ 1.6.1) nie znają znaczników usunięcia** — dopóki ktoś ich używa, potrafią odesłać usunięty dokument; nowa wersja nadpisze go z powrotem znacznikiem. Koledzy i tak muszą przeinstalować aplikację (nowy klucz podpisu), więc okres przejściowy powinien być krótki
- Znaczniki usunięcia nie wygasają — to kilka kilobajtów rocznie, a dzięki temu telefon, który był długo offline, nie wskrzesi usuniętych wpisów
- [x] **Test na dwóch prawdziwych telefonach z różnymi kontami Google** — atrapa nie sprawdzi uprawnień Dysku między kontami — **zaliczony 11.11.2026**: wyjazd 0017/2026 dodany przez kolegę z jego konta Google widać na telefonie Dawida, „Zapisano na Dysku jednostki"

## Zrobione (chore/045-klucz-na-nowym-komputerze)
Klucz z chore/043 przepadł razem z poprzednim komputerem i kopii nie ma, choć
jej zrobienie stało w backlogu jako zadanie. To druga utrata klucza. Kto ma
zainstalowaną wersję podpisaną którymkolwiek z poprzednich kluczy, musi ją
odinstalować przed instalacją nowej.

- [x] **Keystore `osp-app-upload.jks`** — RSA 4096, alias `upload`, ważny do 27.02.2054, `CN=Dawid Mionskowski, O=Raporty OSP, C=PL`. Leży **poza repozytorium** w `C:/Users/szymo/.keys/`
- [x] Odciski: SHA-1 `AC:02:42:F2:89:F3:E9:75:E1:04:9E:54:0F:4A:35:F0:40:36:35:BB`, SHA-256 `7A:BD:25:42:E0:69:DA:4E:D5:81:CC:31:8C:31:E3:A7:01:8D:B4:89:E1:F7:F6:50:CD:2A:60:6E:7D:AF:EF:09`
- [x] `android/key.properties` z losowym hasłem — ignorowany przez git (sprawdzone `git check-ignore`). Hasło jest **tylko** w tym pliku
- [x] **Wersja `1.7.1+14`** — numer 1.7.0 (13) powstał w fix/044 na poprzednim komputerze, gdzie wydania podpisywał utracony klucz `59:9C:…`. Gdyby paczka z tamtym kluczem gdzieś krążyła, z tym samym numerem nie dałoby się ich odróżnić w „O aplikacji" inaczej niż po dacie pliku — ta sama sytuacja co w chore/041
- [x] Podpis sprawdzony na gotowym pliku (`apksigner verify --print-certs`): `app-release.apk`, wersje 1.7.0 (13) i 1.7.1 (14), odcisk zgodny z keystore'em
- [x] Stan w Google Cloud na 12.10.2026: klient „Raporty OSP – wydania" (Android, `pl.osp.osp_app`) istnieje od 30.09.2026, jeszcze z odciskiem `59:9C:…`; ekran zgody ma trzech użytkowników testowych
- [x] Paczka uruchomiona na emulatorze OSP_PlayStore (Android 14) — zimny start 3,5 s do ekranu powitalnego, logcat bez błędów aplikacji (fix/025 dotyczył właśnie zawieszania się release'u na ekranie startowym). Wersja 1.7.1 zainstalowana na niej jako aktualizacja (`adb install -r`, bez odinstalowania) i również startuje bez błędów. Logowanie Google jeszcze nie sprawdzone

### Do zrobienia przez Dawida
- [x] **Podmienić SHA-1 w kliencie OAuth** na `AC:02:…:35:BB` — podmienione 15.10.2026; do tego czasu logowanie Google zwracało błąd 10
- [x] **Kopia klucza i `key.properties` w dwóch miejscach poza komputerem** — **zrobione 18.11.2026**: kopie na dysku D: (`D:\Dawid-do-not-delete\.keys`, sprawdzone sumą kontrolną), na pendrivie i hasło w OneDrive; do dorzucenia sam `.jks` w OneDrive (pełna kopia poza domem), kopię z Pobranych można usunąć. (pendrive + prywatny Dysk), hasło w menedżerze haseł. Klucz przepadł już dwa razy, za każdym razem razem z komputerem. **Stan na 13.11.2026:** kopia obu plików w `Downloads\Dawid-files\.keys` (sprawdzona sumą kontrolną), ale na tym samym dysku, więc jeszcze nie chroni. Zostaje: hasło do menedżera haseł (`storePassword` = `keyPassword`, jedno hasło; na passwords.google.com nie było przycisku „Dodaj" — spróbować w Chrome: `chrome://password-manager/passwords`), sam `.jks` na prywatny Dysk, oba pliki na pendrive, potem usunąć kopię z Pobranych
- [x] **Konta kolegów jako użytkownicy testowi** albo publikacja aplikacji na ekranie zgody — w trybie „Testowanie" loguje się tylko lista, a zgoda wygasa po 7 dniach — **zrobione 19.11.2026**: ekran zgody w wersji produkcyjnej
- [x] **Przejście kolegów na 1.7.1**: synchronizacja na starej wersji (żeby dane były na Dysku), odinstalowanie, instalacja, logowanie Google i dołączenie do jednostki kodem zaproszenia. Kto pracował w trybie offline, straci dane lokalne — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)

## Zrobione (fix/046-dolaczanie-konta-drukarka)
Zgłoszenia Dawida po testach 1.7.1 na dwóch telefonach.

### Dołączanie kodem z innego konta — nie mogło działać
- [x] **Przyczyna: uprawnienie `drive.file`.** Aplikacja widziała wyłącznie pliki, które sama utworzyła na danym koncie. Folder jednostki zakłada jedna osoba, raporty dopisują inne — na koncie kolegi aplikacja nie widziała ani folderu, ani `unit_config.json`, nawet po udostępnieniu, więc wyszukiwanie po kodzie zawsze kończyło się „Nie znaleziono jednostki". Atrapa Dysku w testach nie zna kont ani uprawnień, stąd test „dwa telefony, jeden Dysk" tego nie złapał
- [x] Sprawdzona alternatywa „dostęp tylko do wybranych folderów": Google takiego uprawnienia nie ma. Okno wyboru plików przy `drive.file` daje według dostępnych źródeł dostęp do wskazanego folderu, ale nie do plików w środku — a raporty kolegów to nowe pliki tworzone na ich kontach
- [x] **Decyzja Dawida: pełny dostęp do Dysku (`drive`).** Koszt: przy logowaniu Google pokazuje prośbę o dostęp do całego Dysku i ostrzeżenie o niezweryfikowanej aplikacji, a publikacja dla wszystkich wymaga weryfikacji (patrz „Przed publikacją"). Aplikacja pracuje wyłącznie w folderze `OSP_App_…`; „O aplikacji" mówi to wprost, z adresem do cofnięcia dostępu i podpowiedzią osobnego konta Gmail do OSP
- [x] Komunikat przy nieudanym dołączeniu podaje adres zalogowanego konta i mówi, że administrator musi zaprosić właśnie ten adres — najczęstszą przyczyną jest brak zaproszenia, a nie literówka w kodzie
- Telefony z 1.7.1 po aktualizacji poproszą o ponowne zalogowanie — nowe uprawnienie wymaga nowej zgody

### Konto Google w Ustawieniach
- [x] **Po zalogowaniu w Ustawieniach nie było widać konta, wylogowania ani zmiany konta** — ekran znał tylko dwa stany, „w jednostce" i „poza nią", a zalogowany bez jednostki wyglądał jak niezalogowany. Teraz trzy stany, a konto („Zalogowano jako" z adresem i imieniem z Google) jest widoczne zawsze po zalogowaniu
- [x] **„Zmień konto"** — wybór konta Google od nowa. W jednostce zmienia się konto, a jednostka zostaje; gdy nowe konto nie ma dostępu do folderu, ekran mówi, kogo trzeba zaprosić, zamiast ponawiać ten sam błąd co 5 minut
- [x] **Dołączenie kodem i założenie jednostki z Ustawień** — dotąd tylko przy pierwszym uruchomieniu, więc kto wybrał tryb offline, nie miał już jak dołączyć. Okno dołączania uprzedza, że wyjazdy z telefonu trafią do jednostki
- [x] Logowanie z Ustawień przywraca jednostkę zapisaną na telefonie (np. po wygaśnięciu zgody) — wcześniej zmieniał się tylko adres w pamięci
- [x] Wylogowanie przypomina kod potrzebny do powrotu
- [x] Wiersz „Rola" liczony z uprawnień jednostki — dotąd z pola zapisanego przy pierwszym uruchomieniu, więc osoba, której nadano administratora, widziała „Użytkownik"
- [x] Wprowadzenie pokazuje konto przy zakładaniu jednostki („Jednostka powstanie na Dysku konta…") i przy dołączaniu, z przyciskiem zmiany; adres konta jest też w podpowiedzi ikony synchronizacji na ekranie głównym

### Zaproszenie e-mailem
- [x] **„Zaproś strażaka" wysyła e-mail** — Google dołącza do powiadomienia o udostępnieniu folderu treść z nazwą jednostki, kodem i instrukcją („zaloguj się kontem … i wpisz kod"). Wcześniej udostępnienie szło po cichu, a kod trzeba było przekazać osobno

### Wyjazdy jako „ja", a nie jako jednostka
- [x] Po założeniu jednostki okno z kodem proponuje **przejście na własne konto**; ta sama opcja jest w Ustawieniach dla założyciela. Przepływ: adres prywatnego konta → udostępnienie jednostki (bez e-maila) i uprawnienia administratora → wybór konta Google → ta sama jednostka, bez kodu. Udostępnić może tylko konto, które ma dostęp, więc dzieje się to przed zmianą konta. Konto jednostki zostaje założycielem
- [x] Wynik opisany dla każdego przypadku: wybrano inne konto niż podane, zamknięto wybór (aplikacja wylogowana, dostęp już nadany), podano konto, na którym się już jest

### Drukarka Bluetooth
- [x] **Wyszukiwanie i parowanie w aplikacji** — wtyczka do druku widzi tylko urządzenia sparowane w telefonie, więc wyszukiwanie (klasyczny Bluetooth — NETUM nie jest urządzeniem BLE) i prośba o sparowanie są w `MainActivity.kt`. Okno PIN-u pokazuje system, aplikacja podpowiada „0000 albo 1234". Drukarki na górze listy — rozpoznawane po klasie urządzenia i po nazwie, bo tanie drukarki podają się jako „nieznane"
- [x] Bez sparowanych urządzeń „Wybierz drukarkę" od razu wyszukuje, zamiast odsyłać do ustawień telefonu; skrót do ustawień Bluetooth zostaje w oknie
- [x] Do Androida 11 wyszukiwanie wymaga zgody na lokalizację — aplikacja prosi o nią tylko wtedy
- [ ] **Do sprawdzenia na prawdziwej drukarce** — emulator nie ma Bluetooth, więc parowanie jest sprawdzone tylko kompilacją i testami rozpoznawania nazw

### Przekazanie mienia
- [x] **Numer telefonu przejmującego opcjonalny** — „(opcjonalnie)" w etykiecie i podpowiedź, że można go pominąć; jego brak nie trafia już na listę „Niepełne dane" przy zapisie. Wydruk bez numeru był poprawny już wcześniej

### Testy i wersja
- [x] 17 nowych testów: treść zaproszenia i jej wysłanie z kodem jednostki, przejście na własne konto (powodzenie, to samo konto, inne konto, zamknięty wybór i powrót jednostki po zalogowaniu), konto bez dostępu, rozpoznawanie drukarek, trzy stany sekcji konta w Ustawieniach i kod w oknie wylogowania. Z przeglądem bezpieczeństwa niżej łącznie **278**
- [x] Wersja **1.7.2+15**, a po przeglądzie bezpieczeństwa **1.7.3+16** — 1.7.2 powstała przed obroną przed podsuniętym folderem, do testów służy 1.7.3
- [x] Sprawdzone na emulatorze (Android 14): 1.7.2 instaluje się jako aktualizacja 1.7.1 bez odinstalowania; Ustawienia pokazują nową sekcję konta (stan niezalogowany); „Wybierz drukarkę" bez sparowanych urządzeń od razu otwiera wyszukiwanie, które startuje i kończy się na wirtualnym Bluetooth emulatora (bez urządzeń w pobliżu); pole telefonu w przekazaniu ma „(opcjonalnie)". Podpowiedź pod polem urywała się przy liczniku znaków — dostała drugą linię. **Logowania Google nie sprawdzono** — na emulatorze nie ma konta

### Przegląd bezpieczeństwa (na prośbę Dawida)
Pełny dostęp do Dysku oznacza, że token otwiera cały Dysk, a ograniczenie do
folderu `OSP_App_…` istnieje wyłącznie w kodzie. Sprawdzone, czy da się kod do
czegoś innego zmusić albo token wykraść — testami (`test/security_test.dart`)
i na emulatorze.
- [x] **Odczyt danych aplikacji z telefonu** — `run-as` odmawia (paczka bez trybu debugowania), bezpośredni odczyt katalogu: „Permission denied". Sprawdzone z konsoli, która ma więcej uprawnień niż zwykła aplikacja
- [x] **Fałszywa drukarka** — podrobione komunikaty Bluetooth (`ACTION_FOUND`, `BOND_STATE_CHANGED`, `DISCOVERY_FINISHED`) system odrzuca jako chronione, nawet wysłane z konsoli; okno parowania bez zmian
- [x] **Sekrety w paczce** — brak hasła do klucza, plików kluczy, kluczy API Google i `client_secret`
- [x] **Elementy dostępne dla innych aplikacji** — ekran startowy (bez linków zewnętrznych) i dwa elementy bibliotek Google/Androida chronione uprawnieniami systemowymi
- [x] **Sieć** — domyślne ustawienia Androida dla `targetSdk` 36: bez nieszyfrowanych połączeń i bez certyfikatów dodanych przez użytkownika (sama konfiguracja, podsłuchu nie próbowano)
- [x] **Token** tylko w pamięci, nigdzie nie zapisywany; jedyny adres spoza Google w kodzie to zbiórka „na kawę", otwierana w przeglądarce bez tokenu. Aplikacja w ogóle nie usuwa plików z Dysku (usunięcia to znaczniki w plikach)
- [x] **Spreparowane pliki od członka jednostki** (śmieci, złe typy, puste pliki, prywatny plik ofiary z identyfikatorem prawdziwego raportu) — wszystkie zapisy zostają w folderze jednostki, prywatny plik nietknięty, śmieci pominięte
- [x] **Znalezione i naprawione: zepsuta konfiguracja zatrzymywała synchronizację całej jednostki.** Zły typ w `unit_config.json` albo `admins.json` (np. liczba zamiast adresu, napis zamiast listy) wywracał odczyt przy każdej synchronizacji, aż ktoś ręcznie poprawił plik na Dysku. Teraz wartości złego typu traktowane są jak brak, a przy następnej wysyłce plik zapisuje się poprawnie. Zepsute pole założyciela nie kasuje już założyciela na telefonie
- [x] **Znalezione i naprawione: podsunięty folder z tym samym kodem.** Kod krąży po czatach; obcy, który go zna, mógł udostępnić ofierze własny folder z takim samym `unit_config.json`, a Dysk nie gwarantuje kolejności wyników — telefon mógł dołączyć do obcego folderu i wysłać tam nazwiska, daty badań i przekazania mienia. Teraz: kod pasujący do kilku folderów → odmowa z wyjaśnieniem; przed dołączeniem okno z nazwą jednostki i **właścicielem folderu według Dysku** (tego, w odróżnieniu od treści pliku, nie da się podrobić)
- [x] Przy okazji: dla najstarszych jednostek (plik bezpośrednio w folderze jednostki, bez `config/`) wyszukiwanie brało rodzica tego folderu — np. cały „Mój dysk". Teraz folder jednostki ustalany po nazwie `config`
- [x] Testy: 4 scenariusze ataku na atrapie Dysku i 2 testy okna dołączania (odmowa przy kilku dopasowaniach, właściciel widoczny przed dołączeniem, rezygnacja niczego nie zmienia)

**Czego kod nie zabezpieczy** — zapisane, żeby było jasne, gdzie leży ryzyko:
- **Klucz podpisu.** Paczka przepakowana obcym kluczem nie zaloguje się do Google (błąd 10), ale kto ma klucz i hasło, może wydać wersję przejmującą Dysk każdego, kto ją zainstaluje. Przy pełnym dostępie kopia klucza w bezpiecznym miejscu jest ważniejsza niż wcześniej
- **Biblioteki zewnętrzne** działają z tym samym tokenem — wersje przypięte w `pubspec.lock`, podbijać świadomie, nie hurtem
- **Członkowie jednostki** z założenia mogą nadać sobie administratora (`admins.json`) albo usunąć pliki przez Dysk; także ustawić w `unit_config.json` wyższy `syncFormat` i zablokować starsze wersje. Granicą jest to, kogo się zaprasza (feature/022)
- Nie sprawdzone: prawdziwy podsłuch sieci, wyciąganie tokenu z telefonu z rootem, logowanie paczki podpisanej obcym kluczem (wymaga konta Google na emulatorze)

### Do zrobienia przez Dawida
- [x] **Google Cloud → Dostęp do danych:** dopisać zakres `https://www.googleapis.com/auth/drive`. Testerom logowanie zadziała i bez tego, ale ekran zgody pokaże wtedy właściwy opis — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)
- [x] **Test na dwóch telefonach z różnymi kontami** (oba na liście testerów): zaproszenie z Ustawień → e-mail z kodem → dołączenie na drugim telefonie → wyjazd z jednego widoczny na drugim — **zaliczony 11.11.2026**: wyjazd 0017/2026 dodany przez kolegę z jego konta Google widać na telefonie Dawida, „Zapisano na Dysku jednostki"
- [x] Parowanie drukarki NETUM z poziomu aplikacji — zrobione wyżej w tej gałęzi („Wyszukiwanie i parowanie w aplikacji")

## Zrobione (fix/047-synchronizacja-dane-telefonu)
Zgłoszenia Dawida z testów 1.7.3 (27.10.2026) i część planu ochrony danych
z gałęzi `claude/raporty-osp-analysis-1wbpj3`. Format danych na Dysku bez
zmian — 1.7.3 i 1.7.4 synchronizują się ze sobą.

### Synchronizacja
- [x] **Ponawianie przy zerwanym połączeniu** — na ekranie stało „ClientException: Software caused connection abort, uri=https://www.googleapis.com/upload/…" przy dobrym zasięgu, a ręczne ponowienie od razu przechodziło. Każde zapytanie do Dysku przy zerwanym połączeniu, przekroczonym czasie albo chwilowym przeciążeniu Google (429, 5xx, limit zapytań) próbuje łącznie 3 razy, z przerwami 2 i 5 s. Ponawiana jest pojedyncza operacja, nie cała synchronizacja. Odmowa dostępu, brak pliku i odrzucony token nie są ponawiane
- [x] Ponowione zakładanie podfolderu najpierw sprawdza, czy nie powstał przy próbie, której odpowiedź się zgubiła; pliki konfiguracji ponawiane razem z wyszukaniem. Sam folder jednostki nie jest ponawiany (nie da się odróżnić od starszych jednostek o tej samej nazwie). Raport utworzony przy zgubionej odpowiedzi może wyjątkowo mieć na Dysku dwa pliki — synchronizacja to znosi, bierze najnowszy
- [x] Zerwane połączenie przy odczycie pliku nie jest już liczone jako „uszkodzony plik" — synchronizacja zgłasza brak sieci; przy wyszukiwaniu jednostki po kodzie nie kończy się fałszywym „nie znaleziono"
- [x] **Komunikaty** — błąd po polsku zamiast tekstu wyjątku („Połączenie z internetem zostało przerwane. Dane są zapisane na telefonie, synchronizacja ponowi się sama.") i z godziną. Stary błąd wisiał do następnej udanej synchronizacji i wyglądał jak świeży (zrzut z zaproszeniem Wojciecha)
- [x] **Zielone potwierdzenie** po ręcznym „Synchronizuj teraz" (Ustawienia i ikona na ekranie głównym): „Zsynchronizowano: wysłano 2 zmiany, pobrano 1 zmianę." albo „wszystko aktualne". Automatyczna synchronizacja co 5 minut przechodzi po cichu

### Jednostka i listy
- [x] **Ostrzeżenie przed drugą jednostką na tym samym koncie** — na Dysku ospkielno@gmail.com zebrały się cztery identyczne `OSP_App_Ochotnicza Straż Pożar…`. „Utwórz jednostkę" (Ustawienia i wprowadzenie) najpierw pokazuje jednostki tego konta z kodem i datą założenia i proponuje dołączenie; „Utwórz nową" zostaje
- [x] **„Otwórz folder jednostki na Dysku"** w Ustawieniach — żeby nie zgadywać, który folder jest właściwy
- [x] **Listy ratowników i pojazdów prowadzi administrator — także na Dysku.** Telefon bez uprawnień nie mógł ich zmienić z ekranu, ale wysyłał swoją kopię, gdy tylko różniła się od Dysku. Przez to wpisy sprzed dołączenia (np. testowy wóz z trybu offline) dopisywały się do list całej jednostki. Teraz wysyła je tylko administrator
- [x] **Przy dołączaniu obowiązuje lista jednostki** — ratownicy i pojazdy z telefonu, których jednostka nie ma, znikają z niego; okno potwierdzenia wymienia je z nazwy. Wyjazdy, przekazania i przejazdy z telefonu nadal trafiają do jednostki. Lista, której nie udało się przeczytać (brak albo uszkodzenie pliku), niczego nie zastępuje

### Dane na telefonie
- [x] **Kopia zapasowa Androida wyłączona** (`allowBackup="false"`) — baza nie trafia na prywatne konto Google właściciela telefonu ani do kopii przez adb. Przeniesienie na nowy telefon (kablem, Wi-Fi) od Androida 12 działa dalej. Kopii wysłanych wcześniej aktualizacja nie usuwa — każdy może je usunąć w swoim koncie Google
- [x] **„Wyloguj i usuń dane"** — trzecia opcja przy wylogowaniu z jednostki. Najpierw synchronizacja; gdy się nie uda, drugie ostrzeżenie, że niewysłane zmiany przepadną. Usuwa ratowników, pojazdy, wyjazdy, przekazania, przejazdy, słownik i dane jednostki; zostaje sparowana drukarka i zamknięta karta „Pierwsze kroki". Nowy klucz z danymi jednostki zniknie sam — lista kluczy do zachowania, a nie do usunięcia. Dane na Dysku jednostki zostają

### Po teście 1.7.4 na dwóch telefonach — wysyłka i numery wyjazdów
Dawid i Wojciech dodali wyjazd w tych samych minutach. Oba dostały numer
0002/2026, a wyjazd Wojciecha przez kilka minut nie trafiał na Dysk, choć jego
ekran pisał „Zapisano na Google Drive". Na Dysku: fałszywy alarm Dawida od
17:37, wypadek Wojciecha dopiero od 17:41.
- [x] **Wysyłka zaraz po zapisie** — zapis wyjazdu, przekazania, przejazdu, ratownika, pojazdu, słownika i danych jednostki niczego nie wysyłał; komunikat „Synchronizacja z Google Drive w toku…" był nieprawdziwy. Synchronizacja szła co 5 minut, tylko przy aplikacji otwartej na ekranie (Android usypia ją w tle), albo po odzyskaniu sieci. Teraz rusza 2 s po zapisie (kilka zapisów naraz — wyjazd i jego przejazdy — to jeden przebieg); zapis w trakcie synchronizacji wychodzi kolejnym przebiegiem. Bez sieci zmiana czeka jak dotąd
- [x] **Synchronizacja przy uruchomieniu i po powrocie do aplikacji** — dotąd przy starcie zależała od zdarzenia zmiany sieci, a po powrocie z tła czekała do 5 minut
- [x] **Prawdziwy stan wyjazdu** — pasek „Zapisano na Google Drive" pokazywał się po każdej udanej synchronizacji, także przy wyjeździe, który czekał na telefonie. Teraz: „Zapisano na Dysku jednostki" tylko wtedy, gdy na Dysku leży dokładnie ta wersja; inaczej „Czeka na wysłanie" z przyciskiem „Wyślij teraz", a po błędzie — że wyjazd jest tylko na telefonie, z powodem i godziną. Na liście wyjazdów ikona chmurki przy tych, które czekają
- [x] **Numer sprawdzany drugi raz przy zapisie** — numer liczy się z wyjazdów znanych telefonowi w chwili otwarcia kreatora. Przed zapisem nowego wyjazdu kreator pobiera wyjazdy z Dysku jeszcze raz (najdłużej 8 s, bez zasięgu zapisuje od razu). Numer nadany przez aplikację, który okazał się zajęty, przesuwa się na pierwszy wolny z komunikatem; wpisany ręcznie — tylko za zgodą („Numer … jest zajęty"). Pobranie czeka na synchronizację, która akurat trwa — wcześniej wracało od razu i numer liczył się z danych sprzed niej
- [x] Pole numeru w kreatorze pokazywało numer z chwili otwarcia, a wyjazd zapisywał się z numerem policzonym po pobraniu z Dysku; numer wpisany ręcznie w trakcie pobierania był nadpisywany
- [x] **Powtórzony numer na stałe przy wyjeździe** — dotąd tylko 6-sekundowy pasek na ekranie głównym, wracający po każdej synchronizacji i zasłaniający jej wynik (stąd „wyskoczyło tylko info o duplikacie"). Teraz na liście wyjazdów „Ten sam numer ma inny wyjazd", a na ekranie wyjazdu drugi wyjazd (data, miejsce, rodzaj, konto) i przycisk „Nadaj temu wyjazdowi numer …" dla autora i administratora. Pasek na ekranie głównym tylko przy nowym duplikacie, z „Pokaż"
- [x] **Powtórzony numer rozstrzyga się sam (1.7.6)** — zostaje przypadek dwóch zapisów w odstępie kilku sekund albo bez zasięgu na obu telefonach. Zasada Dawida: wcześniejszy wyjazd (godzina wyjazdu, przy równej — chwila zapisu) zatrzymuje numer, późniejszy dostaje pierwszy wolny w swoim roku. Synchronizacja robi to zaraz po pobraniu, a nowy numer wychodzi tym samym przebiegiem. Wyjazdy bez konfliktu zostają nietknięte (np. przy zajętym 0003 późniejszy 0002 dostaje 0004), bo mogły już trafić na wydruk albo do PSP
- [x] Numer zmienia **tylko telefon autora późniejszego wyjazdu** (przy wyjazdach bez autora — administratora). Gdyby poprawiał każdy, dwa telefony mogłyby nadać temu samemu wyjazdowi różne numery. Autor dostaje komunikat na dowolnym ekranie: „Wyjazd z 27.10, 17:10 (Kielno) ma teraz numer 0003/2026 — numer 0002/2026 ma wcześniejszy wyjazd. Jeśli był już wydrukowany, popraw numer na wydruku."
- [x] **Wyjątek: ta sama akcja zapisana dwa razy** (dwóch strażaków z jednego wyjazdu) — wyjazd w odstępie do godziny i ten sam rodzaj zagrożenia albo ta sama miejscowość. Nowy numer dopisałby do ewidencji wyjazd, którego nie było, więc numer zostaje, a ekran wyjazdu pyta „Ten sam wyjazd zapisany dwa razy?" i podpowiada usunięcie jednego. Liczy się odstęp, nie dzień — akcja z 23:50 i 0:05 to wciąż może być ta sama
- [x] Bez żadnej sieci (brak zasięgu, tryb samolotowy) zapis wyjazdu nie czeka na sprawdzenie numeru, a wysyłka po zapisie nie próbuje — bez czerwonego błędu po każdym zapisie w terenie. Wyśle ją powrót zasięgu
- [x] 20 nowych testów: wysyłka po zapisie (także kilka zapisów jednym przebiegiem, zapis w trakcie synchronizacji, brak jednostki), stan wysłania (także po edycji i u kolegi), numer przy dwóch telefonach, pobranie czekające na trwającą synchronizację, nowy numer w roku wyjazdu, a w widokach: pole numeru po pobraniu, numer zajęty w międzyczasie, ręcznie wpisany zajęty numer („Zapisz jako" i „Wróć"), pasek stanu wyjazdu (czeka / na Dysku / błąd / bez jednostki), powtórzony numer u autora i u kolegi, oznaczenia na liście. Łącznie **322**
- [x] 17 testów automatycznego rozstrzygania: zasada „wcześniejszy zatrzymuje" (kolejność na liście bez znaczenia, remis godzin, trzy wyjazdy), „ta sama akcja" (godzina, miejscowość, po północy, puste pola), na dwóch telefonach: test 1.7.4 (alarm 0002, wypadek 0003 na obu), cudzy wyjazd poprawia tylko jego autor, zajęty następny numer, ta sama akcja zostaje, wyjazd bez autora poprawia administrator; ekran wyjazdu dla obu przypadków. Łącznie **339**
- [x] Wersja **1.7.6+19** (1.7.4 jest już na telefonach testowych)

### Porządki przed scaleniem
- [x] Usunięty nieużywany kod (żaden nie pochodził z fix/047): `GoogleDriveService.deleteFile` (aplikacja niczego na Dysku nie usuwa — usunięcie to znacznik — więc to była zbędna furtka), `GoogleAuthService.currentUser`, `DatabaseService.getTripForReport` i `isOnboardingCompleted`, `TripOdometer.resolveStart`, `VehicleTrip.equipmentLabel`, `BluetoothPrintService.isPermissionGranted`, kolory `OspTheme.darkRed` i `lightRed`, cała lista `FirefighterRanks` (formularz ratownika jej nie używa)
- [x] Wydzielone powtórzenia w kodzie: rejestracja adapterów i otwieranie boksów Hive (`DatabaseService.registerAdapters` i `openBoxes`, z których korzysta aplikacja i testy, więc nowy boks nie zostanie w testach pominięty), „pierwszy wolny numer w roku tego numeru" (`nextReportNumberFor`, wcześniej w czterech miejscach), „czy to moje konto" (`SyncState.isAuthor`)
- [x] Testy: rejestracja adapterów skopiowana w 7 plikach i przełączanie „telefonu" w 4 plikach zastąpione wspólnym kodem (`openPhoneDb`), wspólny stan synchronizacji ustalony z góry (`FixedSyncState`) i aplikacja testowa z routerem (`testRouterApp`)
- [x] Zostawione świadomie: `googleapis_auth` w zależnościach (nieużywany wprost, ale i tak potrzebny `googleapis`), `cupertino_icons` (szablon Fluttera, po odchudzeniu czcionki 848 bajtów), podobny kod startowy siedmiu providerów list (przy każdym inne metody — wspólna klasa bazowa dałaby mniej czytelny kod) — **nieaktualne**: `googleapis` i `googleapis_auth` usunięte w chore/082

### Testy i wersja
- [x] 24 nowe testy: ponawianie i rozpoznawanie błędów przejściowych, komunikaty, liczniki zmian, błąd z godziną i jego zniknięcie po udanej synchronizacji, listy przy dołączaniu (także uszkodzona lista), telefon bez uprawnień nie wysyła list, administrator nadany przez założyciela wysyła, jednostki konta, usunięcie danych (także po ponownym otwarciu bazy) i ekrany: zielone potwierdzenie, błąd z godziną, przycisk folderu, wylogowanie z usunięciem przy nieudanej synchronizacji, ostrzeżenie o istniejącej jednostce. Łącznie **302**
- [x] Wersja **1.7.4+17**

### Nie zrobione w tej gałęzi
- [x] **Wykrywanie odebranego dostępu** — po teście na dwóch telefonach (patrz „Do zrobienia — Kolejne branche") — **zrobione w 2.0** (wyżej)

## Zrobione (fix/049-stan-wyslania-przekazan)
Zgłoszenie z testu 1.7.6 (27.10.2026): Wojciech dodał przekazanie mienia,
a Dawid go nie widział, także na Dysku, mimo prób synchronizacji.

**Co sprawdzone.** Zapis przekazania, wysyłka, folder `handovers` na Dysku
i pobranie na drugim telefonie działają jak przy wyjazdach — nowy test dwóch
telefonów przechodzi dla przekazania (dodanie, poprawka, usunięcie),
przejazdu z ewidencji, ratownika i pojazdu od administratora oraz własnego
podtypu zagrożenia. Zrzut z Dysku po aktualizacji: przekazanie Wojciecha
pojawiło się w `handovers` o 21:26, przekazanie Dawida o 21:27 — przyczyna
ta sama, co przy wypadku z 1.7.4: do 1.7.4 zapis niczego nie wysyłał,
a przekazanie wyszło dopiero przy synchronizacji z nowszej wersji.

Drugie zgłoszenie z tej samej rozmowy (Wojciech): „musiałem dwa razy
synchronizować, raz nie pokazało, dopiero po naciśnięciu chmurki". Telefon
pobiera zmiany kolegów przy uruchomieniu, po powrocie z tła, co 5 minut
i po „chmurce" — przejście w aplikacji z listy na ekran główny i z powrotem
niczego nie pobierało.

- [x] **Stan wysłania przekazania** — na ekranie przekazania ten sam pasek co na ekranie wyjazdu („Zapisano na Dysku jednostki" / „Czeka na wysłanie" z „Wyślij teraz" / błąd z powodem i godziną), na liście przekazań ikona chmurki przy tych, które czekają. Pasek jest wspólnym widżetem dla wyjazdów i przekazań
- [x] **Dane z drugiego folderu o tej samej nazwie** — przekazania, przejazdy i wyjazdy były czytane tylko z pierwszego znalezionego folderu `handovers`, `trips`, `reports`. Dwa telefony, które zapisują pierwszy wpis w tej samej chwili, mogą oba założyć folder (np. `trips` przy pierwszym przejeździe) — wtedy wpisy z drugiego były dla kolegów niewidoczne. Teraz czytane są wszystkie, a zapis idzie zawsze do najstarszego, tego samego na każdym telefonie (lista folderów według daty założenia). Konfiguracja (`config`) czytana dalej z jednego — najstarszego
- [x] **Pobieranie przy otwarciu listy** wyjazdów, przekazań i ewidencji przejazdów — po cichu, najwyżej raz na pół minuty (także po nieudanej próbie), żeby przechodzenie między ekranami nie pytało Dysku za każdym razem. Synchronizacja w tle co 5 minut bez zmian
- [x] Ekran przekazania odświeża się po pobraniu nowszej wersji z Dysku (wcześniej trzymał stan z chwili otwarcia)
- [x] Komunikat po zapisie przekazania mówił „Synchronizacja z Google Drive w toku…" także poza jednostką; teraz jak przy wyjeździe
- [x] 15 nowych testów: wszystkie rodzaje danych na dwóch telefonach, dane w drugim folderze `handovers`, `trips` i `reports`, zapis do najstarszego folderu, pobieranie przy otwarciu listy i jego limit, stan wysłania przekazania w usłudze i na ekranach (czeka / na Dysku / błąd / bez jednostki / lista). Łącznie **354**
- [x] Wersja **1.7.7+20**

### Do sprawdzenia na telefonach
- [x] Na telefonie Wojciecha (1.7.7): czy jego przekazanie pokazuje „Czeka na wysłanie" — wtedy „Wyślij teraz"; czerwony komunikat pokaże powód, jeśli jest inny — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)
- [x] Na Dysku ospkielno, w folderze jednostki: czy jest jeden folder `handovers` i jeden `trips` — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)

## Zrobione (fix/050-nawigacja)
Zgłoszenie z testu 1.7.6: po dodaniu przekazania lista przekazań nie miała
żadnej nawigacji, a systemowe „wstecz" zamykało aplikację. Zasada Dawida:
z każdego miejsca wstecz albo do menu głównego; w operacji z kilku kroków —
przechodzenie między krokami.

**Przyczyna.** Wszystkie trasy leżały obok siebie, więc każde `context.go`
zostawiało na stosie jeden ekran: zapis wyjazdu i przekazania, przyciski
„Lista wyjazdów" / „Lista przekazań", usunięcie wyjazdu i przekazania. Bez
ekranu pod spodem nie było strzałki wstecz, a „wstecz" zamykało aplikację.
Ekrany wyjazdu i przekazania miały domek zamiast strzałki, reszta ekranów —
żadnego przejścia do menu.

- [x] **Trasy jako drzewo pod ekranem głównym** — lista jest rodzicem formularza i podglądu, np. `/handovers/view/x` to menu → lista przekazań → przekazanie. Po zapisie „wstecz" prowadzi do listy, z listy do menu; aplikację zamyka dopiero „wstecz" na ekranie głównym. Stary adres `/home` przekierowuje na ekran główny
- [x] **Na każdym ekranie** (19) strzałka wstecz po lewej i „Menu główne" (domek) po prawej. Ustawienia i „O aplikacji" miały własną strzałkę, która przy innym stosie nie miałaby dokąd wrócić — teraz standardowa
- [x] **Kreator wyjazdu**: systemowe „wstecz" i strzałka cofają o krok, jak przyciski „Wróć do…"; na pierwszym kroku — wyjście z kreatora
- [x] **Niezapisane dane**: kreator wyjazdu, formularze (przekazanie, przejazd, pojazd, ratownik) i dane jednostki w Ustawieniach z wpisanymi zmianami pytają „Wyjść bez zapisywania?" przy wstecz i przy domku. Pusty formularz zamyka się bez pytania, po zapisie też
- [x] 10 nowych testów na prawdziwym drzewie tras: po zapisie przekazania wstecz do listy i do menu (aplikacja się nie zamyka), po „Lista wyjazdów" wstecz do menu, strzałka i domek na każdym z 19 ekranów, kreator cofa o krok i pyta na pierwszym, bez wpisanych danych bez pytania, „Zostań" zostawia, formularz pyta domkiem i wstecz, zapis zamyka bez pytania, Ustawienia pytają przed zapisem, a po nim nie. Łącznie **364**
- [x] Wersja **1.7.8+21**

## Zrobione (fix/065-karty-excel-i-tyl)
Pytanie Dawida z 18.11.2026: czy PDF i Excel mają „DOKŁADNIE taki sam
format" jak jego karty. Porównanie ze zdjęciami (karta drogowa i przody kart
sprzętu z 8.11, tył karty motopompy Niagara z 5.11) wykazało dwie różnice —
obie poprawione.

- [x] **Excel o 7–16% węższy niż PDF** — szerokość kolumny w pliku `.xlsx` zawiera już 5 px marginesu komórki (ECMA-376, 18.3.1.13; Excel liczy `Truncate(((256·w + 18)/256)·7)` pikseli), a zapis go odejmował. Każda kolumna wychodziła o 5 px węższa: okładka karty drogowej 236 mm zamiast 273 mm, tabela przejazdów 255 mm, karty sprzętu ok. 230 mm, a wąskie kolumny traciły najwięcej. Teraz `w = px / 7`, krawędzie zaokrąglone do pełnych pikseli od lewego brzegu (błąd się nie sumuje) — 273,1 mm na 273,0 mm PDF. Wysokości wierszy (w punktach), scalenia, linie i kroje były dobre
- [x] **Tył karty pracy sprzętu jak na zdjęciu** — dotąd uproszczony. Teraz:
  - u góry ciąg dalszy tabeli pracy (nagłówek jak z przodu, wiersz „Z przeniesienia" z „xxxxxx" nad celem i podpisem, trzy puste wiersze), pod nim na tych samych kolumnach tabela „Data / Stan Licznika / Minuty pracy / Stan Licznika / Zużycie paliwa" (pogrubiona), ostatni wiersz tylko pod trzema pierwszymi kolumnami
  - „POBRANO W LITRACH" jako scalony nagłówek nad „Dnia / Nr kwitu / paliwa / oleju", podpisy mechanika i magazyniera na dwa wiersze nagłówka, sześć równych kolumn, „Razem" tylko pod czterema kolumnami litrów
  - „LITRÓW :" — nagłówek bez pionowych linii, pozycje 4 i 5 w jednym wierszu (czas pracy w okienku, „5. zużyto", litry z prawej), „8 POZOSTAŁO…" bez kropki; wszystko zwykłym krojem 9 pt — szerokości napisów zgadzają się ze zdjęciem co do milimetra (np. pozycja 8: 59,3 mm)
  - „Obliczył" i „Sprawdził" z linią w tym samym wierszu, bez dopisków pod spodem
  - **czas rozruchów znika z karty** (decyzja Dawida) — papier nie ma na niego rubryki, zostają litry w pozycji 6; na ekranie karty urządzenia czas rozruchów jest dalej
- [x] Sprawdzone: PDF tyłu obok zdjęcia; Excel — linie ramek odtworzone z pliku (szerokości wzorem Excela, wysokości, marginesy) nałożone na stronę PDF: przed poprawką rozjechane, po — na liniach PDF na wszystkich czterech stronach; w pliku żadnej linii w środku scalonych komórek
- [x] Testy: tył jak na zdjęciu (napisy, scalenia, „Razem" i ostatni wiersz licznika w kształcie L, pozycje 4 i 5 w jednym wierszu, bez czasu rozruchów, krój 9 pt, nagłówek bez linii, podpisy bez dopisków), szerokości w Excelu (każda krawędź najwyżej 0,2 mm od PDF, wzorem Excela). Łącznie **527**
- [x] Wersja **1.9.14+37** (nowy AAB do testu zamkniętego zamiast 1.9.13+36)

## Zrobione (fix/066-ewidencja-drobne)
Uwagi Dawida z 18.11.2026 po sprawdzeniu kart z Deringiem (wygląd tabel bez
zmian).

- [x] **Licznik na miejscu — połowa drogi**: puste pole „Na miejscu" zapisuje się jako stan przed wyjazdem + połowa przejechanych km, przy nieparzystej liczbie w dół (1200 → 1221: 1210). W pustym polu widać tę liczbę jako podpowiedź z opisem „Puste — zapisze się połowa drogi: …", wpisana liczba wygrywa. Połowa zapisana wcześniej otwiera się jako puste pole, więc po poprawce licznika liczy się od nowa. Przejazdy zapisane przed zmianą dostaną połowę po otwarciu i zapisaniu; bez stanu przed albo po powrocie (lub przy sprzecznym liczniku) zostaje puste
- [x] **Dysponent z listy** — jak kierowca: pole podpowiada wszystkich ratowników (nie tylko kierowców), nazwisko spoza kartoteki da się wpisać. Wcześniej lista była tylko przy wyjeździe z raportu (załoga zastępu); ta zostaje, a „Inna osoba…" też podpowiada z kartoteki
- [x] **„Wyślij PDF" i „Wyślij Excel"** zamiast „Wyślij" i „Excel" na ewidencji przejazdów i karcie urządzenia, ikony formatu (PDF, arkusz). Na ekranach z samym PDF (wyjazd, przekazanie, statystyki) zostaje „Wyślij" — przy pięciu przyciskach dłuższy napis by się ucinał
- [x] **Cel jazdy pełną nazwą, bez skrótów**: przy wyjeździe z raportu rodzaj zdarzenia z raportu („Pożar", „Miejscowe Zagrożenie", „Fałszywy Alarm") — na liście przejazdów (z ikonami jak na liście wyjazdów), w formularzu (tylko do odczytu, zmiana w raporcie), na karcie drogowej i karcie pracy sprzętu („Miejscowe Zagrożenie, Kielno"). Do wyboru przy przejeździe bez raportu te trzy zdarzenia zamiast „Wyjazd alarmowy"; „Ćwiczenia" zamiast „Ć". W zapisie przejazd z raportu ma dalej znacznik „Wyjazd alarmowy" — rozumieją go starsze wersje u kolegów, bez zmiany formatu synchronizacji. Długa nazwa zmniejsza się w rubryce (karta drogowa: „Miejscowe Zagrożenie" ok. 6,5 pt)
- [x] Sprawdzone na emulatorze (zmyślone dane z testu zrzutów): lista z pełnymi nazwami i nowymi przyciskami, podpowiedź połowy drogi, cel z raportu, lista celów, lista dysponentów. Karty PDF z pełnymi nazwami obejrzane. Odświeżone zrzuty do sklepu 05 (ewidencja) i 06 (karta pracy)
- [x] Testy: połowa drogi (zaokrąglenie, brak danych, sprzeczny licznik), podpowiedź i zapis, wpisana wartość wygrywa, przeliczenie po poprawce licznika, kursor w „Po powrocie" przy podpowiedzi, dysponent z listy i z ręki, lista celów bez „Wyjazd alarmowy", cel z raportu w formularzu i na liście, pełne nazwy na kartach, nowe napisy przycisków na obu ekranach. Łącznie **536**
- [x] Wersja **1.9.15+38** — UAT Dawida 18.11.2026: w porządku poza drobnym „Miejscowe Zagrożenie" na karcie drogowej
- [x] **„Miejscowe Zagrożenie" w dwóch liniach** w rubryce „Cel jazdy" karty drogowej (tabela bez zmian): „Miejscowe / Zagrożenie" 7,5 pt zamiast ok. 6,5 pt w jednej linii. W Excelu komórka z podziałem linii jest zawijana zamiast zmniejszana (inaczej Excel skleja linie), dlatego krój stały — dwie linie 7,5 pt mieszczą się w wierszu 7 mm także tam; 8 pt by się ucinało. Krótsze nazwy bez zmian. Na karcie pracy sprzętu („Miejscowe Zagrożenie, Kielno") wiersz ma 5,8 mm — dwie linie nie byłyby większe niż jedna, więc zostaje w jednej
- [x] Testy: dwie linie na karcie (także cel wybrany bez raportu), w Excelu zawijanie bez zmniejszania, reszta wiersza zmniejsza się jak dotąd. Łącznie **537**
- [x] Wersja **1.9.16+39** — UAT Dawida 19.11.2026: wszystko w porządku, scalone

## Zrobione (fix/067-weryfikacja-zmian)
Pytanie Dawida z 19.11.2026: czy ktoś może się włamać — wykraść albo
podmienić dane, przejąć konto jednostki. Ocena: z zewnątrz aplikacja jest
zamknięta (bez serwera, folder udostępniany tylko konkretnym adresom, sam kod
zaproszenia nic nie daje). Słaby punkt był w środku: każdy członek ma na Dysku
prawo edycji całego folderu, a role z aplikacji (autor, administrator)
sprawdzał tylko telefon. Członek mógł przez drive.google.com zmienić cudzy
wpis, oznaczyć go jako usunięty albo dopisać się do administratorów.

Teraz telefon sprawdza, kto według Google zmienił plik ostatni
(`lastModifyingUser` — ustawia go Dysk, nie da się go podrobić zapisem pliku):
- [x] **Założyciel = właściciel folderu jednostki** według Dysku, a nie `createdBy` z `unit_config.json`. Zmieniony ręcznie plik każdy telefon zapisuje z powrotem
- [x] **`admins.json`**: zmianę przyjmuje się tylko od właściciela folderu albo od administratora z listy znanej telefonowi. Telefon świeżo w jednostce bierze zastaną listę (nie ma z czym porównać). Telefon administratora od razu zapisuje znaną listę z powrotem. Gdy plik zniknie, zostaje znana lista
- [x] **Listy ratowników, pojazdów i sprzętu** — tylko od administratora (tylko on je wysyła); zmiana od innych nie trafia na telefony, administrator wysyła swoją
- [x] **Wpisy** (wyjazdy, przekazania, przejazdy, praca sprzętu, także znaczniki usunięcia): zmianę wpisu, który telefon już ma, przyjmuje się tylko wtedy, gdy aplikacja pozwoliłaby na nią temu kontu — autor, administrator, a wpis bez autora każdy (`SyncState.mayEditDocument`). Wyjątek: przejazd z raportu — godziny, trasę, kierowcę i datę uzgadnia każdy telefon. Nowe wpisy przyjmowane od każdego (dodawać może każdy członek)
- [x] Odrzucona zmiana: telefon zostaje przy swojej wersji. **Telefon administratora** daje jej nowy stempel, więc wraca na Dysk i na wszystkie telefony. **Zwykły telefon swojej nie odsyła** — telefon, który zmianę przyjął (np. świeżo w jednostce), odsyłałby swoją i oba nadpisywałyby się w kółko
- [x] **Ostrzeżenie dla administratora** w Ustawieniach → „Członkowie jednostki": co, kto, kiedy i czy przywrócone; „Rozumiem, wyczyść". Ostatnie 20, zostają po ponownym uruchomieniu
- [x] Gdy Dysk nie poda autora zmiany — zmiana przyjęta jak dawniej (nie ma czego sprawdzić)
- [x] Testy (`test/drive_tamper_test.dart`, 11): założyciel z właściciela folderu; dopisanie się do administratorów odrzucone, przywrócone przez założyciela; zmiana listy przez administratora przyjęta; lista ratowników z Dysku odrzucona i przywrócona; cudzy wyjazd zmieniony i „usunięty" przez Dysk odrzucony, zwykły członek nie odsyła swojej wersji (zero zapisów przy kolejnej synchronizacji), administrator przywraca; autor i wpis bez autora przyjmowani; przejazd z raportu — godziny przyjęte, licznik odrzucony; nowy wpis od członka przyjęty; Dysk bez autora. Ostrzeżenie na ekranie. Testy kilku telefonów zapisują teraz na Dysk od konta danego telefonu. Próba: każde odrzucenie wywracało test — odrzucenia wystąpiły **tylko** w testach ataków, w pozostałych 543 żadne. Łącznie **550**
- [x] Emulator: ostrzeżenie w Ustawieniach (stan podstawiony w teście integracyjnym)
- [x] **UAT na prawdziwym Dysku** — dwa konta w jednej jednostce: czy Google podaje adres autora zmiany (jeśli nie, zmiany są przyjmowane jak dawniej i ochrona nie działa); zmiana pliku wyjazdu przez drive.google.com z konta zwykłego członka → po synchronizacji wpis bez zmian, ostrzeżenie u administratora, plik przywrócony — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)
- [x] Wersja **1.9.17+40**

Do zrobienia po stronie jednostki (bez programowania): weryfikacja dwuetapowa
na kontach administratorów i wspólnym koncie jednostki (aplikacja lub klucz,
nie SMS), blokada ekranu na tablecie i bez prywatnych kont na nim, „Odbierz
dostęp" od razu po odejściu z jednostki, co jakiś czas kopia folderu jednostki
z Dysku. Odebranie dostępu nie kasuje kopii na telefonie tej osoby ani plików,
które sama utworzyła (na Dysku Google to ona jest ich właścicielem).

## Zrobione (feature/068-zaproszenie-sms)
Zgłoszenie Dawida z 19.11.2026: kolega go zaprosił, Dawid dostał udostępnienie
folderu z kodem, ale „nie dostał maila" — powiadomienie Google wygląda jak
każde inne udostępnienie z Dysku i nie dało się w nim rozpoznać zaproszenia.
Gałąź wychodzi z fix/067 (ta sama sekcja „Członkowie jednostki").

- [x] Po „Zaproś strażaka" (dziś „Zaproś do jednostki") okno **„Zaproszenie wysłane"**: na jaki adres i z jakim kodem Google wyśle powiadomienie, że wygląda jak zwykłe udostępnienie i bywa w Spamie. Przycisk **„Wyślij koledze"** otwiera systemowe „Udostępnij" (SMS, WhatsApp, Messenger, poczta) z tą samą treścią co powiadomienie Google; „Gotowe" zamyka bez wysyłania. Własny e-mail z aplikacji odpadł: potrzebny byłby serwer albo uprawnienie Google do wysyłania poczty z konta zapraszającego (kolejna zgoda i trudniejsza weryfikacja)
- [x] Treść zaproszenia z adresem strony aplikacji (`https://mionsek.github.io/osp-app/`) — skąd ją pobrać; także w powiadomieniu Google
- [x] Naprawione przy okazji: okno „Zaproś strażaka" zwalniało pole adresu, zanim samo zniknęło („TextEditingController used after being disposed" — w wersji sklepowej po cichu, w trybie debug błąd). Okno ma teraz własne pole
- [x] Emulator: „Udostępnij" otwiera się z treścią zaproszenia (na emulatorze bez SMS-ów i komunikatorów)
- [x] Testy: okno po zaproszeniu i wysłanie tej samej treści, „Gotowe" bez wysyłania, treść z adresem strony i ta sama w SMS-ie co w powiadomieniu. Łącznie **552**
- [x] Wersja **1.9.18+41** (zawiera fix/067) — UAT Dawida 19.11.2026: działa, do zmiany tylko napis „Wyślij koledze" (nie każdy zaproszony to kolega, a zaproszenie jest już wysłane)
- [x] **„Udostępnij kod"** zamiast „Wyślij koledze" (wybór Dawida z trzech propozycji), w oknie „przekaż kod także SMS-em albo komunikatorem"
- [x] **Napisy bez „kolegi" i „strażaka"**: „Zaproś do jednostki" (przycisk, okno i podpowiedź przy nieznalezionym kodzie), „Zanim ktoś dołączy kodem, musi dostać zaproszenie…", „…którym ta osoba loguje się", „Potem zaprosisz pozostałych", „Wpis innej osoby — poprawić go może autor…", „…i u pozostałych członków"
- [x] Emulator: sekcja „Członkowie jednostki", okno zaproszenia z adresem, „Zaproszenie wysłane" z „Udostępnij kod" i listą członków (prawdziwa aplikacja, atrapa Dysku z testów)
- [x] Testy: nowe napisy; w sekcji i obu oknach żadnego „kolegi" ani „strażaka". Łącznie **552**
- [x] Wersja **1.9.19+42** — scalone razem z fix/067 na prośbę Dawida
- [ ] **Niestabilne testy przy pełnym przebiegu** (19.11.2026, raz na kilka przebiegów, za każdym razem inny): `entered_by_test` — zapis wyjazdu z kreatora kończy się po zamknięciu bazy w teście („Box not found … after the test had completed"), wcześniej też `equipment_card_screens_test` (rozruch całego sprzętu). Osobno przechodzą. Do poprawy: czekać w teście na koniec zapisu (`runAsync`)

## Zrobione (fix/079-podpis-autora) — czeka na UAT
Prośba Dawida z 27.11.2026: „czasem jest dawid.mionskowski, a czasem
raporty.osp@gmail.com — ujednolicić". W kodzie i na stronie adres kontaktowy
był już wszędzie `raporty.osp@gmail.com`; niespójny był **podpis autora**
(ekran główny „Dawid Mionskowski", „O aplikacji", strona i polityka „mionsek").

- [x] Podpis wszędzie **„Dawid Mionskowski"** (decyzja Dawida): stała `kAuthorName`, ekran główny, „O aplikacji", stopki strony, polityka PL i EN, strona usuwania danych. „mionsek" zostaje tylko w adresach kont (GitHub, buycoffee.to)
- [x] Adres strony w treści zaproszenia ze wspólnej stałej `kWebsiteUrl` (był wpisany drugi raz w `SyncService`)
- [x] Test: na stronie i w kodzie żadnego adresu e-mail z nazwiskiem; podpis na wszystkich stronach i w obu ekranach z jednej stałej; „O aplikacji" pokazuje nazwisko
- [ ] **Do sprawdzenia przez Dawida poza kodem** (tam prywatny adres mógł się pojawić):
  - Google Cloud → Google Auth Platform → **Elementy marki → „Adres e-mail pomocy dla użytkowników"** — widać go na ekranie logowania Google; ma być `raporty.osp@gmail.com` (wymaga dodania tego konta jako Właściciela w IAM i wybrania go po zalogowaniu na nie). **27.11.2026: odłożone** — konsola Firebase pokazuje, że zmiana nazwy („OSP Raporty") albo adresu wymaga weryfikacji marki, a z zakresem pełnego Dysku to ciężka weryfikacja. Robimy razem z weryfikacją marki po przejściu na bazę (feature/081)
  - Play Console → **Ustawienia sklepu → Dane kontaktowe** (`raporty.osp@gmail.com`) i **Strona dewelopera / dane konta dewelopera** (nazwa publiczna, e-mail kontaktowy)
  - **Mail z zaproszeniem z Dysku** przychodzi z konta osoby zapraszającej (np. prywatnego konta administratora) — to szablon Google, kod tego nie zmieni; zniknie po przejściu na bazę (PLAN_BAZA_DANYCH.md)

## Zrobione (feature/080-kto-dolaczyl) — czeka na UAT, razem z fix/079
Prośba Dawida z 25.11.2026: lista członków pokazywała uprawnienia do folderu
(kogo zaproszono), a nie kto naprawdę zainstalował aplikację i dołączył.

- [x] **Notatka członka** w `members/<adres>.json` w folderze jednostki: adres, data dołączenia, ostatnia synchronizacja, wersja aplikacji — nic więcej. Zapis przy założeniu jednostki i dołączeniu, przy synchronizacji najwyżej co 6 godzin albo po zmianie wersji (bez zapisu na Dysku co 5 minut). Data dołączenia zostaje po ponownej instalacji
- [x] **Lista „Członkowie jednostki"**: przy każdej osobie z dostępem „W aplikacji od 25.11.2026 · ostatnio dziś 14:05 · wersja 1.9.20" albo „Brak śladu w aplikacji — zaproszenie nieprzyjęte albo starsza wersja aplikacji" (wersje do 1.9.19 notatki nie zapisują). Błąd odczytu notatek nie blokuje listy
- [x] Notatkę zmienioną przez kogoś innego niż jej właściciel lista pomija (jak sprawdzanie autora zmian z fix/067); „Wyloguj i usuń dane" usuwa własną notatkę z Dysku przed wylogowaniem
- [x] **RODO:** polityka prywatności PL i EN — punkt „Członkowie jednostki" i poprawione zdanie „przechowuje wyłącznie to, co wpisze użytkownik"; nowa data obowiązywania 1.12.2026; strona usuwania danych wspomina notatkę
- [x] `store/sklep-play.md`: dwa nowe typy w „Bezpieczeństwie danych" — **do wpisania w Play Console przy wgrywaniu 1.9.20** (Interakcje z aplikacją, Inne dane o działaniu aplikacji; cel także Zarządzanie kontem)
- [x] Testy (`member_notes_test.dart`, `member_status_test.dart`, `docs_site_test.dart`): notatki założyciela i dołączającego (tylko 5 pól), ograniczenie zapisów, zmiana wersji, data dołączenia po reinstalacji, podrobiona notatka pominięta, usuwanie własnej, napisy dziś/wczoraj/wcześniej, ekran z notatką i bez, błąd odczytu; polityka zgodna z polami w kodzie. Łącznie **564**
- [x] Emulator: lista członków — założyciel z dzisiejszą synchronizacją, osoba z notatką z wczoraj, osoba bez śladu (prawdziwa aplikacja, atrapa Dysku)
- [x] Wersja **1.9.20+43** (zawiera fix/079)

## W toku (feature/081-firebase) — przejście z Dysku na bazę danych
Prośba Dawida z 27.11.2026: „zajmijmy się implementacją (mamy na nią trochę
czasu)". Plan i decyzje: [PLAN_BAZA_DANYCH.md](PLAN_BAZA_DANYCH.md). Gałąź
wychodzi z feature/080 (czeka na UAT razem z fix/079).

- [x] **Konsola Firebase** (Dawid, 27.11.2026): projekt `osp-app-2026` dołączony do istniejącego projektu Google Cloud, plan Spark, bez Analytics; Firestore `(default)` w `europe-central2` (Warszawa), tryb produkcyjny; logowanie Google i e-mail z linkiem; aplikacja Android `pl.osp.osp_app` z odciskami SHA-1 (klucz wydań i testowy z tego komputera). `android/app/google-services.json` tylko lokalnie (w `.gitignore`)
- [x] **Zasady bezpieczeństwa** [firebase/firestore.rules](firebase/firestore.rules): odczyt tylko dla członków; wpis dodaje członek jako autor tylko on sam (administrator także cudze — migracja); zmiana i znacznik usunięcia — autor albo administrator, autor niezmienny także po usunięciu; pola przejazdu z raportu zmienia każdy członek (jak fix/067); listy — administrator; słownik zagrożeń — każdy członek; dołączenie tylko z adresem z listy zaproszonych i z rolą z zaproszenia; role nadaje administrator, właściciela nie da się usunąć ani zdegradować; czas serwera i „kto zapisał” nie do podrobienia; rejestr akceptacji umowy powierzenia bez zmian i usuwania; tylko potwierdzone adresy e-mail
- [x] **Testy zasad na emulatorze** ([firebase/test](firebase/test), Node 22 w `D:\dev\node22`, Java z `D:\dev\jdk-21`): `npm test` — 42 przypadki dla właściciela, administratora, członka, obcego i niezalogowanego; `npm run mutations` — 26 celowo osłabionych zasad, każdą wykrywa co najmniej jeden test (pierwszy przebieg znalazł lukę: kod zaproszenia innej jednostki — test dopisany)
- [x] **Zasady i indeks wgrane na serwer** (27.11.2026, `firebase deploy --only firestore --project osp-app-2026`). Narzędzie zalogowane na konto właściciela projektu: `firebase login` w trybie z kodem — link w przeglądarce, kod wklejony z powrotem (okno PowerShell blokowało `npx.ps1`; zamiast tego `npx.cmd`). Aplikacja `pl.osp.osp_app.test` zarejestrowana, odciski obu aplikacji: 2× SHA-1, 2× SHA-256 (testowy dopisany przez CLI)
- [x] **Pakiety Firebase** (core, auth, firestore) i wtyczka `google-services` — tylko gdy plik konfiguracji jest na miejscu, inaczej głośne ostrzeżenie (jak przy kluczu wydań)
- [x] **`ServerSyncService`** (`lib/services/server_sync_service.dart`, część `sync_service.dart`): dziedziczy całe scalanie po `SyncService` (stemple, znaczniki usunięcia, numeracja, przejazdy z raportów), wymienia transport — pobiera tylko zmiany od ostatniego razu (`serverAt` z zapasem 2 min), wysyła tylko to, co różni się od serwera (skrót niezależny od kolejności pól), paczkami po 200; odmowa serwera przy jednym wpisie nie blokuje reszty i nie jest ponawiana. Zakładanie jednostki (kod jako identyfikator, przy kolizji losuje ponownie), zaproszenia z rolą i nazwą jednostki, dołączanie (nowy telefon tego samego konta bez nowego zaproszenia), role, wspólne konto, odbieranie dostępu („nie ma już dostępu" zamiast ogólnego błędu), „kto dołączył" z rekordów członków, przejście na własne konto
- [x] **`ServerAuthService`**: Google tylko e-mail i imię; dostęp do Dysku dopiero przy migracji (`requestDriveAccess`, to samo konto); usuwanie konta z ponownym logowaniem, gdy Firebase go zażąda
- [x] ~~Tryb Dysk albo serwer wykrywany przy starcie~~ — **zastąpione: tylko Firebase** (Dawid, 27.11.2026: „skoro nie ma jeszcze żadnej jednostki … mamy się przerzucić na firebase i tyle, najwyżej przerzucę wszystko ręcznie"). Aplikacja zawsze łączy się z serwerem, logowanie nigdy nie prosi o Dysk. Telefon z wersji na Dysku po aktualizacji zapomina folder jednostki, ale zachowuje dane — idą na serwer, gdy założy jednostkę (administrator przenosi też cudze wpisy z autorami) albo do niej dołączy. Ekrany bez wariantów „Dysk": „na serwerze jednostki", zaproszenie bez maila od Google („wyślij kod SMS-em, komunikatorem albo e-mailem"), „Zaproszony — jeszcze nie dołączył", bez przycisku folderu
- [x] **Wersja testowa obok wersji ze Sklepu** (Dawid, 27.11.2026 — jest testerem i nie chce odinstalowywać aplikacji ze Sklepu): `pl.osp.osp_app.test`, nazwa „Raporty OSP TEST", granatowa ikona z żółtym napisem TEST (`tool/osp_icons/build_test_icon.py`), plakietka TEST w rogu ekranu, wersja z dopiskiem „(test)" na liście członków. Ten sam serwer co wersja ze Sklepu. Budowanie: `flutter build apk --release --target-platform android-arm64 --android-project-arg=testowa=true --dart-define=OSP_TEST=true`; zwykły build bez zmian. Wymaga aplikacji `pl.osp.osp_app.test` w konsoli Firebase i nowego `google-services.json`
- [x] ~~„Przełącz na swoje konto” tylko przy koncie jednostki~~ — **zastąpione: przełączania nie ma wcale** (Dawid, 27.11.2026: „jak w samochodzie jednostki loguję się na tablecie, to kontem jednostki, a jak ze swojego telefonu, to swoim kontem i tyle”). Zniknęło z Ustawień, z okna kodu po założeniu jednostki i z samouczka tabletu
- [x] **Wspólne urządzenie przy dowolnym koncie**, nie tylko przy koncie założyciela — inaczej tablet z kontem jednostki w jednostce założonej z prywatnego konta (jak „Kielno Test”) nie pytałby „Kto wpisuje?”. Na serwerze nowa rola `shared`: uprawnienia zwykłego członka, nadaje i cofa ją administrator; zaproszenie od razu jako wspólne urządzenie (pole w oknie „Zaproś do jednostki”). Założyciel jak dotąd przez `sharedOwner` w jednostce; bezpiecznik ostatniego administratora na własnym koncie bez zmian. Telefon pamięta rolę po restarcie bez zasięgu. Zasady wgrane na serwer 27.11.2026
- [x] **Lista członków z imionami**: imię i nazwisko z konta Google, pod nim adres; nad listą „W jednostce: N · zaproszeni, którzy jeszcze nie dołączyli: M”; przy każdej osobie menu ⋮ — Administrator, Wspólne urządzenie (tablet), Odbierz dostęp (u założyciela tylko wspólne urządzenie). Przełącznik „Konto jednostki jest wspólne” nad listą zniknął — jest w menu przy założycielu. Okno dołączania pokazuje imię zapraszającego obok adresu (`invitedByName` w zaproszeniu)
- [x] **Wprowadzenie: które konto na którym urządzeniu** — karty „Konto jednostki” (tablet lub telefon jednostki, np. w wozie) i „Swoje konto” (swój telefon); plakietka „zalecane” na karcie pasującej do urządzenia (według ekranu: najkrótszy bok ≥ 600 dp = tablet). Przy dołączaniu ta sama podpowiedź z pogrubionym wierszem dla tego urządzenia. Okno kodu po założeniu bez nieaktualnego „każdy dostanie e-mail z tym kodem”
- [x] „Ostatnio” na liście członków od razu po założeniu jednostki i dołączeniu (wcześniej dopiero po 6 godzinach — wyszło przy sprawdzaniu bazy po pierwszym prawdziwym teście)
- [x] Wersja **2.0.0+44**
- [x] Testy: 21 scenariuszy synchronizacji na bazie w pamięci (`fake_cloud_firestore`) + napisy w trybie serwera; łącznie **587**
- [x] Testy wspólnego urządzenia i imion: serwer (rola `shared` u członka i w zaproszeniu, „Kto wpisuje?” i brak uprawnień także po restarcie, wyłączenie, konto założyciela, bezpiecznik ostatniego administratora, imię zapraszającego i członków), ekrany (imiona i podsumowanie, menu przy członku i założycielu, zaproszenie jako wspólne urządzenie, podpowiedź na tablecie i telefonie, tablet spoza założycieli w Ustawieniach); zasady — 46 przypadków, 28 mutacji wykrytych. Łącznie **598**
- [ ] **Logowanie linkiem z e-maila** — wymaga Firebase Hosting (domena `osp-app-2026.firebaseapp.com`), odcisków **SHA-256** w konsoli Firebase i obsługi linku w aplikacji (App Links); ekran logowania z wyborem „Google" / „Link na e-mail"
- [x] **Usuwanie konta w aplikacji** (wymóg Play, docs/085): Ustawienia → „Usuń konto". Członek: najpierw wysyła zmiany, potem znika jego rekord członka, konto Firebase i dane jednostki z telefonu; jego wpisy zostają w jednostce (należą do niej). Założyciel: po przepisaniu kodu usuwa całą jednostkę (wpisy, listy, słownik, zaproszenia, pozostałych członków, kod) i konto; rejestr umowy powierzenia zostaje. Najpierw dane, potem konto — gdy Google zażąda ponownego logowania i ktoś zrezygnuje, wystarczy ponowić. Bez aplikacji: prośba e-mailem (strona usuwania danych). **Wspólne urządzenie nie usuwa konta** (pytanie Dawida 29.11.2026: „co, jak założyciel nie ma uprawnień, bo jest kontem wspólnym?") — tablet trzyma każdy, a kod jednostki widać w jego Ustawieniach, więc na koncie założyciela usunąłby całą jednostkę; zamiast tego okno z wyjaśnieniem (administrator odbiera dostęp albo wyłącza wspólne urządzenie), a usługa odmawia także sama (`SharedDeviceDeletionException`). 4 nowe testy; łącznie **569**
- [x] **Wymuszenie aktualizacji** (`config/app.minVersion`) — komunikat i link do Sklepu — **zrobione w feature/099** (niżej)
- [x] **Akceptacja umowy powierzenia** przy zakładaniu jednostki (docs/085): okno przed założeniem (wprowadzenie i Ustawienia) — KRS (uzupełniany zerami do 10 cyfr; od fix/088 pole „Jednostka nie ma numeru KRS” — wtedy adres siedziby), imię i nazwisko, funkcja, oświadczenie o upoważnieniu; zapis `type: dpa`, wersja `2026-12`, konto, czas serwera w `units/{u}/consents` w tej samej paczce co jednostka. Jednostki testowe Dawida założone wcześniej nie mają akceptacji — prawdziwą jednostkę założyć już z tą wersją
- [x] „O aplikacji" bez Dysku (chore/082): dane na telefonie i na serwerze aplikacji (Firebase, Warszawa), widzą je tylko członkowie; konto Google tylko do logowania
- [x] **Wzór umowy powierzenia** (`docs/umowa-powierzenia.html`, wersja `2026-12`, docs/085) — elementy art. 28 ust. 3; prowadzi do niego okno przy zakładaniu jednostki. Rejestr czynności przetwarzania w `prawne/` (poza stroną). Notatki do Sklepu Play dla 2.0 (opis, dostęp dla recenzenta, „Bezpieczeństwo danych") w `store/sklep-play.md`
- [x] **Polityka prywatności (PL i EN), strona usuwania danych i strona główna dla 2.0** — **opublikowane 12.12.2026 razem z wydaniem 1.10 (chore/100)** — gotowe na gałęzi **docs/086-polityka-2.0**: serwer w Warszawie, jednostka administratorem, autor podmiotem przetwarzającym, Google jako dalszy podmiot przetwarzający, dane konta, termin badań jako dana o zdrowiu, „Usuń konto" (także na wspólnym urządzeniu), prawa i skarga do PUODO; punkt 10 opisuje jeszcze wersje 1.x. **Scalić dopiero razem z wgraniem 2.0 do Sklepu** (Dawid, 30.11.2026: strona polityki nie może się zmienić w trakcie testu zamkniętego 1.9.19) — Google czyta politykę przy recenzji i porównuje z aplikacją i z „Bezpieczeństwem danych". Strona usuwania danych to też link z formularza w Play
- [ ] **Przegląd dokumentów przez prawnika** (polityka, umowa powierzenia) — przygotowane starannie, ale bez porady prawnej; przed prawdziwą jednostką warto pokazać komuś od RODO (np. przez ZOSP RP albo gminę)
- [ ] **Weryfikacja dwuetapowa** na koncie Google właściciela projektu Firebase (rejestr czynności, środki bezpieczeństwa) — potwierdzić albo włączyć
- [ ] Test na prawdziwym serwerze i telefonie — **APK `Raporty-OSP-2.0.0-TEST-arm64.apk` u Dawida** (27.11.2026). Emulator: start, plakietka TEST, ikona „OSP TEST", ekran logowania, anulowanie logowania bez awarii; samego logowania nie da się sprawdzić (brak konta Google na emulatorze). **30.11.2026: nowy APK z fix/087** (zawiera też docs/085 — umowa powierzenia, „Usuń konto”), podpis testowy SHA-1 `ac0242f2…`; emulator: wydanie startuje bez błędów do wprowadzenia (na emulatorze x86_64 trzeba budować `--target-platform android-x64` — wersja arm64 nie wczyta tam silnika Fluttera). **30.11.2026, później: APK z feature/090** (zawiera fix/088 i fix/089) — emulator: start bez błędów. Nie budować APK, gdy równolegle biegnie `flutter test`: testy podmieniają `GeneratedPluginRegistrant.java` na wersję z wtyczką `integration_test` i kompilacja wydania pada. **APK z fix/091** (zawiera wszystko od docs/085) — emulator: start bez błędów. Ten sam błąd zdarzył się też między dwiema kompilacjami bez testów w tle (plik przegenerowany przez narzędzia edytora); ponowienie kompilacji wystarcza
- [ ] **Przed prawdziwym użyciem** (tablet jednostki przed końcem roku): format danych na serwerze stały — kolejne wersje nie mogą wymagać czyszczenia bazy; wersja ze Sklepu zastąpi wersję z APK bez utraty danych (ten sam identyfikator i klucz podpisu, dane na serwerze)
- [x] ~~Przycisk migracji z Dysku~~ — **niepotrzebny** (decyzja Dawida 27.11.2026, wyżej): jednostki są tylko na serwerze
- [x] **Sprzątanie po Dysku** (chore/082, Dawid 28.11.2026: „zobacz, czy nie ma kodu, który można po prostu usunąć, albo zduplikowanego") — **65 plików, +1335 / −7419 linii**:
  - jedna klasa `SyncService` (scalanie + serwer) zamiast bazowej na Dysku i podklasy serwera; jedna `AuthService` zamiast `GoogleAuthService` + `ServerAuthService`; usunięte `GoogleDriveService`, `drive_retry`, pakiety `googleapis`, `googleapis_auth`, `http`
  - bez kodu Dysku: pamięć plików, foldery, nazwy plików (`FileNames.shortHash`, `sanitizeLegacy`), sprawdzanie, kto zmienił plik (fix/067 — karta „Zmiany z pominięciem aplikacji” i lista zaufanych administratorów; na serwerze pilnują tego zasady), notatki członków w plikach, „kod pasuje do kilku jednostek”, ostrzeżenie o zastąpieniu list przy dołączaniu (na serwerze nie da się go policzyć przed dołączeniem — nigdy się nie pokazywało), ochrona poprawek przejazdu przed plikami starszej wersji, resztki „Przełącz na swoje konto”
  - lista członków z jednego rekordu: `UnitMember` (adres, konto, imię, od kiedy, ostatnio, wersja) zamiast „uprawnienia do folderu” + osobnej notatki; napis „Brak śladu… starsza wersja” zniknął
  - nazwy po Dysku: `unitFolderId` → `unitId`, `folderId` → `unitId`, `permissionId` → `uid`; jednostka na telefonie w `settings.serverUnit` zamiast w polach konfiguracji (wersja testowa 2.0.0 przenosi się sama)
  - wprowadzenie: jedna strona logowania zamiast dwóch (karty „Konto jednostki” / „Swoje konto” otwierały to samo logowanie); przy zakładaniu dopisek, że założyciel zostaje stałym administratorem
  - testy scalania przeniesione z atrapy Dysku na atrapę serwera (`test/helpers/server_phones.dart` — wspólna dla wszystkich plików zamiast własnej `phone()` w każdym): dwa telefony, wysyłka po zapisie i numery, wszystkie rodzaje danych, listy, wspólne konto, zmiana konta. Usunięte testy samego Dysku (folderowe duplikaty, podrobione pliki, notatki członków). Łącznie **549**
  - zostaje tylko jednorazowe sprzątanie dla telefonów z wersji 1.x (`_forgetDriveUnit`)
- [x] **Wspólne konto przy administratorze tylko zaproszonym** (fix/083, pytanie Dawida 29.11.2026: „co, jakbym zrobił konto wspólne od razu na tablecie — nikt nie byłby administratorem?"). Od razu, bez nikogo innego — aplikacja nie pozwalała już wcześniej („Najpierw nadaj uprawnienia administratora komuś na jego własnym koncie"). **Luka:** wystarczyło jednak takiego administratora tylko zaprosić — zaproszony liczył się jak członek, więc tablet tracił uprawnienia od razu, a przy literówce w adresie nikt by nie dołączył i jednostka zostałaby bez administratora (tablet nie mógłby już nikogo zaprosić). Teraz liczą się tylko administratorzy, którzy dołączyli (`SyncState.invitedEmails`, także po restarcie bez zasięgu); to samo przy oddawaniu uprawnień przez ostatniego administratora. Komunikat: „…i poczekaj, aż dołączy". 2 nowe testy (oba wykryły lukę przed poprawką), 1 poprawiony; łącznie **551**
- [x] **Inspekcja gotowości operacyjnej** w celach jazdy ewidencji przejazdów (feature/084, Dawid 29.11.2026) — nazwa sprawdzona: niezapowiedziana kontrola gotowości jednostki do działań, prowadzona przez komendę powiatową PSP, także w OSP włączonych do KSRG. Na liście po „Ćwiczeniach", ikona listy kontrolnej; to nie wyjazd do zdarzenia. Na karcie drogowej pełna nazwa w dwóch liniach („Inspekcja gotowości / operacyjnej") krojem 7 pt zamiast 7,5 pt — przy 7,5 pt pierwsza linia ma 82 px, dokładnie szerokość kolumny „Cel jazdy" w Excelu, który zawinąłby ją w trzecią linię (zmierzone fontem Liberation Serif, metrycznie zgodnym z Times New Roman); „Miejscowe / Zagrożenie" bez zmian. Emulator: wybór na liście, zapis, ikona na liście przejazdów. 3 nowe testy; łącznie **552**
- [x] **Drobne błędy** (fix/087, Dawid 30.11.2026: „pozostałe małe zmiany w kodowaniu możesz dodać") — przekazanie mienia nie nadpisuje ręcznie wpisanego miejsca i daty ani godziny przy zmianie wyjazdu; „Skąd" wyczyszczone celowo nie wraca; dziennik błędów do „Zgłoś problem". Nocna akcja z drugim wozem okazała się większą zmianą (godziny dla każdego zastępu) — zostaje do decyzji. Przy okazji BACKLOG: zamknięte pozycje z czasów Dysku. 9 nowych testów (każdy z poprawionych błędów wykryty przed poprawką); łącznie **577**
- [x] **Umowa bez KRS i nocna akcja** (fix/088, Dawid 30.11.2026: „zrób pole KRS i małą nocną poprawkę"):
  - KRS nie jest wymogiem prawnym umowy (art. 28 RODO wymaga tylko wskazania stron), a jednostka w trakcie rejestracji go nie ma. W oknie umowy pole „Jednostka nie ma numeru KRS” — wtedy obowiązkowy adres siedziby. Na serwer idzie `address` zamiast `krs`; zasady przyjmują jedno albo drugie, ale nie brak obu (nowy test i mutacja). Umowa (§ 1, § 2) i rejestr czynności mówią „numer KRS albo adres siedziby” — umowa nieopublikowana, więc wersja `2026-12` bez zmiany
  - nocna akcja — mała poprawka (opis wyżej, w „Drobne”); duża (godziny dla każdego zastępu w kreatorze) czeka na Dawida i kolegów
  - skrypt mutacji ujednolica końcówki wierszy — po wyjęciu pliku zasad z CRLF (autocrlf) 10 z 29 mutacji „nie znajdowało miejsca” i przebieg kończył się błędem
  - testy: 10 nowych (nocna akcja: przeliczanie, zapis, dzień odjazdu, ekran z wyborem godziny — trzy z nich wykrywają stary błąd; umowa bez KRS: okno, zapis na serwer); łącznie **587**. Zasady: 49 testów, 29 mutacji wykrytych
  - [x] **Wgrać zasady na serwer** — wgrane 4.12.2026 (Dawid: „wgraj”, razem z feature/092; na serwerze identyczne z repozytorium) (`firebase deploy --only firestore --project osp-app-2026`) — bez tego założenie jednostki z adresem zamiast KRS serwer odrzuci; z KRS działa jak dotąd. Zmiana zgodna wstecz (stare wersje wysyłają KRS)
- [x] **„96/2026” i „0096/2026” to ten sam numer** (fix/089, zrzut Dawida 30.11.2026 — Wojtek dodał drugi wyjazd z „tym samym” numerem, żeby dać drugiemu wozowi inne godziny). Numery porównywaliśmy jako tekst, więc numer wpisany bez zer omijał ostrzeżenie „Ten sam numer ma inny wyjazd”, pytanie „Numer … jest zajęty” w kreatorze i rozstrzyganie przy synchronizacji. Teraz wszędzie `ReportNumbers.key` (bez spacji i zer z przodu). Po aktualizacji późniejszy z takiej pary (różne dni, różne godziny) dostanie przy synchronizacji nowy numer na telefonie autora — z komunikatem. Wpisany numer zostaje w zapisie, jaki wpisano. 4 nowe testy (dwa ekrany wykrywają stary błąd)
- [x] **Godziny każdego zastępu** (feature/090, Dawid 30.11.2026: „tu trzeba coś zrobić"; obejście Wojtka — dwa wyjazdy z jednym numerem — odradzone: przy 13:00 i 16:00 synchronizacja i tak nadałaby drugiemu nowy numer, a statystyki liczyłyby dwa wyjazdy):
  - kreator, krok 2: przy każdym wozie przełącznik **„Inne godziny niż wyjazd”** z polami „Wyjazd zastępu” i „Powrót zastępu”; domyślnie zastęp ma godziny z kroku 1. Wyjazd zastępu po północy nocnej akcji to następny dzień (ta sama reguła co powrót)
  - zapis (`CrewTimes`): raport ma wyjazd pierwszego i powrót ostatniego zastępu (statystyki czasu akcji bez zmian w znaczeniu), zastęp — własne godziny tylko tam, gdzie różnią się od raportu. Dawne raporty bez godzin zastępów znaczą to samo co przedtem
  - **potwierdzenie udziału**: nagłówek „w godzinach” — cała akcja; w tabeli każda osoba z godzinami swojego zastępu (`ReportPdf.participantRows`)
  - podsumowanie i szczegóły wyjazdu: godziny przy zastępie, który ma własne
  - ewidencja: przejazd każdego wozu od razu z godzinami swojego zastępu (zastęp po północy — data następnego dnia). Poprawka godzin w ewidencji wraca do **zastępu tego wozu** w raporcie (zamiast do godzin całego raportu z zamrażaniem drugiego wozu); `reportTimesFromTrips` usunięte
  - przy okazji: kreator przy edycji pracuje na **kopii** zastępów — dawniej zmieniał obiekt zapisany w bazie, więc wyjście bez zapisu zostawiało zmiany w pamięci, a porównanie „przed i po” nie widziało zmiany kierowcy
  - dane: dwa opcjonalne pola zastępu (Hive 5 i 6, w JSON tylko gdy są — dawne raporty nie idą na serwer drugi raz). **Wszyscy testerzy muszą zaktualizować aplikację**: starsza wersja przy edycji takiego raportu zgubi godziny zastępów. Zasady serwera bez zmian
  - testy: reguła zapisu, JSON, przejazdy, poprawka z ewidencji, wiersze wydruku, kreator (przykład 13–15 i 16–19 od kroku 1 do ewidencji) i edycja zapisanego wyjazdu
- [x] **Poprawki po teście na tablecie** (fix/091, Dawid 30.11.2026, zrzuty z tabletu):
  - **KPP u ratownika nie jest obowiązkowe** — po wybraniu ratownika bez KPP nie ma już pomarańczowego ostrzeżenia; zostaje przy kierowcy i dowódcy. Podpowiedzi na liście („✓ KPP", „[X] Brak daty badań…") bez zmian
  - **Komunikaty z przyciskiem nie znikały** — od Fluttera 3.29 `SnackBar` z akcją domyślnie zostaje do zamknięcia (`persist`), a ustawiony czas jest pomijany. „Wyjazd dopisany do ewidencji…" wisiał i na tablecie zasłaniał „Dalej" w następnym wyjeździe. Teraz 8 s, ✕ i przycisk akcji: wyjazd dopisany do ewidencji („Otwórz"), dwa wyjazdy z tym samym numerem („Pokaż"), nieudane połączenie z drukarką („Wybierz inną"). Komunikat o nowym numerze wyjazdu zostaje do „OK" — numer mógł już trafić na wydruk
  - przełącznik w kroku 2: **„Pojazd zadysponowany w innych godzinach"**, pod spodem „Godziny działań: 08:25 – 11:00" (godziny tego pojazdu); pola „Wyjazd pojazdu" / „Powrót pojazdu"; przy zastępie w podsumowaniu i szczegółach „Godziny działań: …" (napisy Dawida)
  - bez powrotu na ekranie „08:25, powrót nieznany" zamiast „08:25 – —" (kreator, podsumowanie, szczegóły wyjazdu). Wydruki zostają przy kresce, jak na papierowym formularzu
  - **usuwanie konta przez jedynego administratora na własnym koncie** przy wspólnym koncie założyciela (tablet): w oknie ostrzeżenie, że uprawnienia wrócą na tablet, i prośba, żeby najpierw nadać je komuś innemu. Bez blokady — Google wymaga, żeby konto dało się usunąć. Jednostka nie zostaje bez zarządcy: serwer zawsze traktuje założyciela jak administratora
  - **zapomniany kod**: „Dołącz do jednostki" (wprowadzenie po zalogowaniu i Ustawienia) najpierw sprawdza, czy konto już należy do jednostki, i proponuje dołączenie bez kodu („Wpiszę kod" — zwykłe okno). Wcześniej tylko w „Utwórz nową jednostkę"
  - zostaje bez zmian (decyzja Dawida): jednostkę usuwa założyciel razem z kontem; przy tablecie założyciela administrator najpierw wyłącza mu „Wspólne urządzenie"
  - testy: KPP przy ratowniku i kierowcy, komunikat po 8 s z ✕ i „Otwórz", ostrzeżenie przy usuwaniu (jedyny i drugi administrator), dołączenie bez kodu i „Wpiszę kod", format godzin; dwa pierwsze wykrywają stary błąd. Łącznie **605**. Raz w pełnym przebiegu padł niestabilny „numer zajęty w międzyczasie na innym telefonie" (osobno 3/3, drugi pełny przebieg zielony) — ten sam rodzaj co wyżej w „Niestabilne testy": 300 ms prawdziwego czasu na zapis to przy obciążeniu za mało
- [x] ~~Numer wyjazdu jako klucz~~ — **odradzone** (pytanie Dawida 28.11.2026): numer nadaje urządzenie, zanim serwer cokolwiek wie, więc bez zasięgu (tablet w wozie) klucz nie zapobiegnie powtórce — drugi zapis albo nadpisałby pierwszy wyjazd, albo utknąłby na tablecie. Zostaje losowy identyfikator i dotychczasowe rozstrzyganie: przy zasięgu kreator pobiera wyjazdy przed nadaniem numeru, a powtórka spod dwóch urządzeń bez zasięgu kończy się nowym numerem dla późniejszego wyjazdu i komunikatem dla autora
- [x] ~~Dokumenty: wzór umowy powierzenia, nowa polityka prywatności, strona usuwania danych, „Bezpieczeństwo danych" w Play, rejestr czynności~~ — docs/085 (wyżej). Regulamin uznaliśmy wtedy za zbędny, ale art. 8 ustawy o świadczeniu usług drogą elektroniczną wymaga go także przy darmowej usłudze — docs/095 niżej
- [x] **Regulamin** (docs/095, Dawid 4.12.2026 po wizycie u prawnika: „dosłownie nic mi nie powiedział, musimy działać po swojemu — w miarę czasu będziemy to poprawiać z prawnikami"; KRS w oknie umowy na razie zostaje):
  - `docs/regulamin.html`, wersja 2026-12: usługodawca (osoba prywatna bez działalności), rodzaj usług, wymagania techniczne, zakaz treści bezprawnych, zawarcie umowy (rozpoczęcie korzystania — logowanie albo tryb offline) i rozwiązanie („Usuń konto", jednostka — jak w umowie powierzenia, wyłączenie serwera — 30 dni wcześniej), zasady korzystania, odpowiedzialność (bez gwarancji dostępności; wobec niekonsumentów tylko szkoda rzeczywista z winy umyślnej albo rażącego niedbalstwa; bez ograniczeń tam, gdzie prawo ich nie pozwala), „Postaw mi kawę" — dobrowolna wpłata, nie zapłata, dane osobowe — odesłanie do polityki i umowy powierzenia (umowa ma pierwszeństwo), licencja, reklamacje e-mailem (odpowiedź w 14 dni), zmiany 14 dni wcześniej
  - wzory: Fakturownia i e-Remiza (Abakus, regulamin 3.06e z 5.11.2026 — linki od Dawida). W obu umowa powierzenia jest częścią regulaminu („Akceptacja Regulaminu jest równoznaczna z zawarciem niniejszej Umowy Powierzenia”, e-Remiza § 7); przy rejestracji e-Remiza chce tylko oświadczenia „działam za zgodą i wiedzą zarządu Jednostki”, bez KRS, imienia i funkcji. U nas zostaje osobna umowa akceptowana w oknie przy zakładaniu jednostki. Z e-Remizy przejęte: jednostka odpowiada za członków jak za siebie, zawiadamia o podejrzeniu nieuprawnionego dostępu (zgubiony telefon), zakaz pobierania danych z serwera poza aplikacją, czasowa blokada konta przy zagrożeniu bezpieczeństwa. Ich polityka prywatności jest uboższa od naszej (bez okresów, podstaw z art. 6/9 i skargi do UODO) — nic do przejęcia
  - aplikacja: pod przyciskiem logowania (wprowadzenie i Ustawienia) „Korzystając z aplikacji, akceptujesz jej regulamin." z przyciskami „Regulamin" i „Polityka prywatności"; „O aplikacji" → „Regulamin"
  - testy: części wymagane przez art. 8, linki, adres w aplikacji, przycisk w „O aplikacji", informacja przy logowaniu (wprowadzenie, Ustawienia)
  - testy: 6 nowych, łącznie **630**
  - treść zaakceptowana przez Dawida 4.12.2026 („myślę, że jest ok”); link „Regulamin” w stopce strony głównej jest na docs/086
  - [x] opublikowane 12.12.2026 razem z wydaniem 1.10 (chore/100, scalenie gałęzi wydania do `master`)
- [x] ~~Plan Blaze: kopie zapasowe Firestore i alert kosztów~~ — **bez kopii zapasowych** (Dawid 4.12.2026: „Kopii zapasowych nie rób”). Dokumenty nie obiecują kopii (polityka: „jeśli są”, umowa: usunięcie z kopii „z ich wygaśnięciem”); dane jednostki są też na telefonach członków; rejestr czynności poprawiony
- [ ] **Weryfikacja marki** po usunięciu zakresu Dysku z nowych instalacji: nazwa „Raporty OSP" (dziś „OSP Raporty"), adres pomocy `raporty.osp@gmail.com`, logo — przy samym „e-mail i profil" to lekka weryfikacja
- [x] **Przekazanie jednostki i usunięcie po 7 dniach** (feature/092, decyzje Dawida 30.11.2026: „jednostkę usuwa tylko założyciel, z opóźnieniem", „7 dni wystarczy", przy usunięciu konta założyciela jednostka przechodzi dalej):
  - **„Przekaż jednostkę"** — Ustawienia → Członkowie jednostki → ⋮ przy członku; tylko założyciel na własnym koncie, tylko komuś, kto dołączył (także tablet — założyciel staje się wtedy wspólnym kontem), potwierdzenie kodem jednostki. Dawny założyciel zostaje administratorem. Przekazanie z tabletu — jak usuwanie: administrator najpierw wyłącza mu „Wspólne urządzenie"
  - **„Usuń jednostkę"** (Ustawienia, tylko założyciel, kod jednostki) — zlecenie zamiast natychmiastowego usunięcia: `deleteRequestedAt` (czas serwera) i `deleteRequestedBy`. Pasek „Jednostka zostanie usunięta dd.mm — zlecił …" na ekranie głównym i w Ustawieniach u wszystkich, „Anuluj usunięcie" u każdego administratora. Po 7 dniach usuwa pierwsze urządzenie jednostki, które się połączy (zasady: `deletionDue` — każdy członek, dopiero po terminie liczonym zegarem serwera); pozostałe widzą „Jednostka została usunięta…", dane na telefonach zostają do „Wyloguj i usuń dane"
  - **„Usuń konto" u założyciela**: przy innych członkach jednostka przechodzi na następcę — administrator na własnym koncie najdłużej w jednostce, potem tablet, potem najdłużej obecny członek — i zostaje; okno mówi na kogo i radzi przekazać ręcznie, jeśli ma to być ktoś inny. Kod jednostki tylko wtedy, gdy założyciel jest sam (jednostka znika od razu)
  - **rejestr** (`units/{u}/consents`): zdarzenia `transfer` i `deletionRequested` — zapisuje tylko założyciel
  - zasady serwera: przekazanie tylko jedną paczką (dane jednostki + rola nowego „owner" + rola dawnego „admin"), więc nigdy dwóch założycieli ani żadnego; zlecenie usunięcia tylko założyciel, z czasem serwera; anulowanie — każdy administrator; usunięcie po terminie — każdy członek. Uwaga: założyciel przez API mógłby nadal usunąć jednostkę od razu (tak było i wcześniej) — aplikacja tego nie robi
  - **założyciel nieosiągalny**: ręcznie w konsoli po sprawdzeniu, kto prosi — [prawne/procedury-serwera.md](prawne/procedury-serwera.md) (tam też miesięczny przegląd zaległych usunięć: jednostka, z której nikt się nie połączył po terminie)
  - umowa powierzenia (§ 2 ust. 4–5, § 4, § 5, § 6 pkt 8), rejestr czynności; polityka prywatności 2.0 i strona usuwania danych — na docs/086
  - testy: zasady 56 (przekazanie, wspólne urządzenie, rejestr, zlecenie, anulowanie, usunięcie przed i po terminie), 40 mutacji wykrytych (jedna nowa jest równoważna i opisana w `mutations.mjs` — tę samą paczkę odrzuca reguła członka); synchronizacja (przekazanie, tablet, kolejność następców, zlecenie i anulowanie, pamięć po restarcie, usunięcie po terminie, „jednostka usunięta" zamiast „odebrano dostęp" — test wykrył, że telefon zlecający liczył termin swoim zegarem); ekrany (menu, kod, pasek, „Usuń jednostkę", okno „Usuń konto" z następcą); łącznie **624**
  - [x] **Wgrać zasady na serwer** razem z tymi z fix/088 — wgrane 4.12.2026 (`--only firestore:rules`, testy zasad 56/56) — bez tego przekazanie i zlecenie usunięcia serwer odrzuci
  - APK testowe z feature/092 (zawiera wszystko od docs/085) — emulator: start bez błędów; przekazania i usuwania na emulatorze nie da się sprawdzić (brak konta Google). **Na telefonie i tablecie potwierdzone przez Dawida 10.12.2026**: przekazanie jednostki i usuwanie działają
- [x] **Numer wersji 1.10.0+45 zamiast 2.0.0+44** (chore/093, Dawid 30.11.2026: „wolałbym wersję 1.x, ponieważ ta aplikacja dalej nie jest nigdzie używana") — w starszych wpisach tego BACKLOG-a „2.0" to ta sama wersja. Numeru nic w aplikacji nie porównuje. 1.10 > 1.9.19 w Sklepie, numer kompilacji 45 wyższy niż każdy wgrany. Polityka, strona usuwania danych (docs/086) i notatki do Sklepu: „wersje do 1.9 (Dysk Google)" i „od 1.10" zamiast „1.x" i „2.0". Nazwa gałęzi `docs/086-polityka-2.0` zostaje
- [x] **Scalone do mastera 30.11.2026** (Dawid po teście: „wszystko wygląda super, zmerguj to co możesz") — docs/085, fix/087, fix/088, fix/089, feature/090, fix/091, feature/092, chore/093 (przewinięcie, master był liniowy). Na stronie pojawiła się tylko `umowa-powierzenia.html` (bez linku — otwiera ją aplikacja 1.10); polityka i strona usuwania danych dla 1.10 czekają w docs/086 do wgrania 1.10 do Sklepu. Reguły serwera z fix/088 i feature/092 nadal do wgrania (`firebase deploy --only firestore`)
- [x] **„Godziny:" zamiast „Godziny działań:"** (fix/094, Dawid 30.11.2026, zrzut z telefonu: „godziny działań przechodzi na drugą linię") — na karcie pojazdu w kreatorze, w podsumowaniu i w szczegółach wyjazdu. Na telefonie „Godziny działań: 08:25 –" mieściło się w linii, a „15:55" spadało niżej. **Scalone do mastera 4.12.2026** (Dawid: „scal godziny do mastera”), APK testowe z mastera
- [x] **Prostsze okno umowy powierzenia** (fix/096, Dawid 6.12.2026: „możesz uprościć” — prawnik nic nie wniósł, więc decyzja nasza; e-Remiza nie pyta ani o KRS, ani o funkcję; przetestowane przez Dawida na telefonie i tablecie i scalone do mastera 6.12.2026):
  - pola: **adres siedziby** (zawsze; podpowiadany z adresu remizy — na wprowadzeniu z wpisanej miejscowości i ulicy, w Ustawieniach z konfiguracji jednostki), **„Numer KRS (jeśli jednostka ma)”** (nieobowiązkowy, ale wpisany musi być numerem), **imię i nazwisko**, oświadczenie o upoważnieniu. Bez „Funkcja w jednostce” i bez zaznaczenia „Jednostka nie ma numeru KRS”. Imię i nazwisko zostaje: przy wspólnym koncie jednostki (np. ospkielno@gmail.com) e-mail nie mówi, kto zaakceptował
  - umowa: wersja **2026-12-06** (§ 1, § 2 ust. 1–2, § 4); wersję 2026-12 zaakceptowały tylko jednostki testowe Dawida. Rejestr czynności poprawiony; polityka i strona usuwania danych — na docs/086
  - zasady serwera **bez zmian i bez ponownego wgrywania**: wymagają adresu albo KRS, imię i funkcja były dla nich nieobowiązkowe. Nowy test zasad dla nowego kształtu zapisu (57/57)
  - testy: okno (pola, brak funkcji, walidacja, pusty i błędny KRS, podpowiedź adresu), zapis na serwer bez funkcji; łącznie **626**. Testowy adres siedziby nie może zawierać „Kielno” — testy usuwania szukają tej nazwy na całym serwerze
  - **układ okna po zrzutach Dawida z 6.12**: odstęp 20 między polami; nazwa zawsze nad ramką (wcześniej podpowiedziany adres miał ją nad polem, puste pola w środku, a długa nazwa KRS się ucinała); jaśniejsze podpowiedzi „np. …”, żeby nie udawały wpisanych wartości; „Anuluj” i „Akceptuję” w jednym rzędzie (przycisk z motywu na całą szerokość spychał je w dwa rzędy i nad „Anuluj” robiła się duża przerwa); mniejsze marginesy okna — przy otwartej klawiaturze widać wszystkie trzy pola. Test na motywie aplikacji łapie każdy z tych błędów; łącznie **627**
- [x] **Porządki w repozytorium** (chore/098, Dawid 10.12.2026 po analizie projektu; scalone tego samego dnia): `README.md` opisuje aplikację zamiast szablonu Fluttera (co robi, technologie, katalogi, pliki tylko lokalne, wersja testowa, testy, autor); `.github/copilot-instructions.md` bez AdMob i zakupów (usunięte w feature/030), z Firebase w stosie; usunięty `.merge_file_Tm2nyH` — stara kopia `step_crew.dart` sprzed „Godziny:”, wrzucona przez pomyłkę w fix/094 — i wzorzec `.merge_file_*` w `.gitignore`. Opis w sklepie (`store/sklep-play.md`) bez zmian: tekst dla 1.10 już czeka w tym pliku, a obecny pasuje do 1.9.19 w Sklepie
- [x] **Wymuszenie aktualizacji** (feature/099, Dawid 10.12.2026: „niech jest — zaimplementuj”; sprawdzanie musi być już w 1.10 — wersji bez niego nie da się później zatrzymać):
  - w konsoli Firebase: Firestore → kolekcja `config` → dokument `app` → pole `minVersion` (tekst, np. `1.11.0`). Brak dokumentu albo pola — nic nie blokuje. Zapis tylko z konsoli (zasady: `config/app` czyta każdy, nie zapisuje nikt) — zasady bez zmian i bez wgrywania
  - starsza wersja **nie synchronizuje** (nic nie wysyła; pobiera tylko wyjazdy przed nadaniem numeru w kreatorze, jak dotąd), nie zakłada jednostki i do niej nie dołącza; reszta aplikacji działa — raport z akcji da się wypełnić bez aktualizacji, wpisy czekają na telefonie i wysyłają się po aktualizacji. Baner „Zaktualizuj aplikację … potrzebna co najmniej X” z przyciskiem „Zaktualizuj” (Sklep Play, zawsze `pl.osp.osp_app`, także z wersji testowej) na ekranie głównym i w Ustawieniach
  - porównanie liczbowe po częściach (1.10.0 > 1.9.19), dopiski „+45” i „ (test)” bez znaczenia; nieczytelna wartość (np. `nowa`, liczba zamiast tekstu) niczego nie blokuje; nieudany odczyt też nie — pomyłka w konsoli nie zatrzyma wszystkich telefonów
  - odczyt przy synchronizacji najwyżej co 6 godzin (synchronizacja co 5 minut dawałaby odczyt co chwilę z każdego telefonu) i przy każdym uruchomieniu aplikacji; po zablokowaniu — przy każdej synchronizacji, więc cofnięcie pomyłki w konsoli odblokowuje od razu. Przy zakładaniu i dołączaniu — zawsze
  - niezależne od `syncFormat` (format danych jednostki blokuje tylko starsze telefony tej jednej jednostki, gdy nowsza wersja zapisze dane w nowym formacie); `minVersion` działa na wszystkich naraz, np. przy błędzie w starej wersji
  - testy: porównanie wersji, synchronizacja zablokowana i odblokowana po aktualizacji (wpis czeka na telefonie, potem trafia na serwer), wersje i pomyłki, które nie blokują, odczyt co 6 godzin, zakładanie i dołączanie, baner na ekranie głównym; łącznie **636**
  - emulator: start bez błędów; banera na emulatorze nie widać (brak konta Google) — do sprawdzenia przez Dawida: w konsoli `config/app` → `minVersion` = `1.11.0`, zamknąć i otworzyć aplikację → baner i „Zaktualizuj”; potem pole usunąć i znów otworzyć aplikację → baner znika
  - **11.12.2026: `minVersion` = `1.11.0` ustawione na prośbę Dawida** („nie możesz tego zrobić za mnie?”) przez zalogowany Firebase CLI (konto właściciela, zapis przez REST Firestore — zasady dotyczą tylko aplikacji). Dokumentu `config/app` wcześniej nie było. **Sprawdzone przez Dawida 12.12.2026**: baner „Zaktualizuj aplikację…”, w Ustawieniach „Synchronizacja nie powiodła się…” z tym samym komunikatem. Pole usunięte tego samego dnia (dokument `config/app` został pusty — nic nie blokuje)
- [ ] **Wydanie 1.10 w Sklepie** (chore/100, Dawid 12.12.2026: dostęp do produkcji przyznany — „Ty przygotuj do wydania, ja testuję”):
  - gałąź wydania z feature/099 + docs/095 (regulamin: strona i notka przy logowaniu, „O aplikacji” → „Regulamin”) + docs/086 (polityka, strona usuwania danych, strona główna z linkiem do regulaminu). Konflikty: stałe w `support_links.dart` (oba adresy), BACKLOG (zostaje „bez kopii zapasowych” z 4.12; z docs/095 wypadła stara pozycja o kopiach), `docs_site_test.dart` w wersji z docs/086 (master zmienił tam tylko komentarze, nieaktualne po scaleniu polityki)
  - `store/sklep-play.md`, sekcja „Wersja 1.10”: kolejność w dniu wydania (test wewnętrzny przed produkcją — aktualizacja z 1.9.19 ze Sklepu, wersja podpisana przez Google), pełny opis do wklejenia, tekst dla recenzenta bez wymogu KRS (fix/096), „Bezpieczeństwo danych” — także dwa typy z 1.9.20, której w Play nie było, informacje o wersji
  - testy: analiza bez uwag, **645** (636 + regulamin + polityka 1.10)
  - zbudowane z tej gałęzi: `Pobrane\Raporty-OSP-1.10.0-TEST-wydanie-arm64.apk` (OSP TEST) i `Pobrane\Raporty-OSP-1.10.0-45.aab` (podpis `AC:02:…:35:BB`, uprawnienia jak w 1.9.19 + `READ_GSERVICES` z Firebase)
  - emulator: start bez błędów (wersja debug x86_64 — APK arm64 nie wczyta silnika na emulatorze), na ekranie logowania notka „Korzystając z aplikacji, akceptujesz jej regulamin.” z przyciskami „Regulamin” i „Polityka prywatności”
  - [x] Dawid: test na telefonie i tablecie (12.12) — baner aktualizacji **działa**, druk przekazania mienia na NETUM **działa**, czysta jednostka „Ochotnicza Straż Pożarna W Kielnie” założona od nowa po wyczyszczeniu serwera, „O aplikacji” → „Regulamin” otwiera stronę (przed scaleniem 404, jak zakładaliśmy); notka przy logowaniu sprawdzona na emulatorze
  - **APK „Raporty OSP”** (Dawid 12.12: „chciałbym APK, które będzie się nazywać Raporty OSP … testowa nie jest potrzebna”): `Pobrane\Raporty-OSP-1.10.0-arm64.apk`, `pl.osp.osp_app` 1.10.0 (45), ten sam kod co AAB, podpis `AC:02:…:35:BB` — ten sam klucz, którym Play podpisuje wersję ze Sklepu, więc instaluje się na 1.9.19 ze Sklepu jako aktualizacja (dane zostają). Rejestracja `pl.osp.osp_app.test` w Firebase zostaje — przyda się przy następnych wersjach testowych; odciski to `AC:02:…` (klucz wydań) i `B9:9F:…` (klucz debug tego komputera, emulator)
  - [x] `minVersion` usunięte (12.12); **scalone do `master` 12.12.2026** (Dawid: „Jeśli to ok, to scal”; przewinięcie — master był przodkiem gałęzi wydania) — razem z feature/099, docs/095 i docs/086; na stronie polityka 1.10, strona usuwania danych i regulamin
  - [x] Dawid, Play Console: **wysłane do sprawdzenia 12.12.2026** — produkcja 1.10.0 (45), Polska, pełny opis, „Bezpieczeństwo danych”, dane logowania; po drodze nowa deklaracja „Dostęp do lokalizacji” (odpowiedzi w `store/sklep-play.md`). Czekamy na Google (zwykle 1–3 dni)
  - [ ] **Osierocone jednostki po „Usuń konto”** (odczyt serwera 12.12.2026): „Testy” założona 12.12 o 11:32 kontem Dawida, konto usunięte przed 11:44 (nowe konto o 11:44 dołączyło do „OSP w Kielnie”), jednostka została bez założyciela; tak samo „Kielno Test” z 27.11. `deleteAccount` obsługuje tylko jednostkę, z którą połączony jest telefon — jednostka założona tym samym kontem na innym urządzeniu albo wcześniej zostaje bez nikogo (dostęp już tylko z konsoli). Rzadkie (jedno konto, dwie jednostki), ale dane zostają bez terminu. Do zrobienia po wydaniu (1.10.1): przy usuwaniu konta znaleźć wszystkie jednostki konta (zapytanie po rekordach członka, zmiana zasad) i każdą obsłużyć jak dziś bieżącą. Dawid nie pamięta, czy usuwał konto; **odtworzone testem** w `test/account_deletion_test.dart` („konto założyło drugą jednostkę na innym urządzeniu…”): konto członkiem jednostki na telefonie, to samo konto zakłada drugą jednostkę na innym urządzeniu, telefon usuwa konto — druga jednostka zostaje (test pada dokładnie na tym sprawdzeniu). Test zostaje z `skip` do czasu poprawki — po niej wystarczy usunąć `skip`
  - **Serwer wyczyszczony 12.12.2026** (Dawid: „wszystkie dane, które są w Firebase, to dalej testy — można wszystko usuwać”): `firebase firestore:delete --all-collections` (jednostki „Kielno Test”, „Testy”, „Ochotnicza Straż Pożarna W Kielnie”, ślad po jednostce usuniętej 6.12, 3 kody, `config/app`) i oba konta Firebase Auth. Sprawdzone: brak kolekcji, zapytania po grupach `consents`, `members`, `reports`, `firefighters` puste, 0 kont. Na telefonie i tablecie trzeba wyczyścić dane aplikacji, inaczej wyślą swoje kopie do następnej założonej jednostki
  - [x] **Opublikowane w Sklepie 12.12.2026** — przegląd publikowanych zmian: „Ostatnio opublikowano: 12 grudnia 2026”, bez oczekujących zmian; publiczna strona w Sklepie (bez logowania) pokazuje 1.10.0 (sprawdzone 16.12). Maila od Google Dawid nie dostał
  - [ ] po publikacji (chore/101): „Jak zdobyć aplikację” na stronie → link do Sklepu (gotowe na gałęzi, test: ten sam adres co `kPlayStoreUrl`); wiadomość do testerów (po aktualizacji jedna osoba zakłada jednostkę, reszta dołącza kodem)
  - [ ] **Wymagania Google od 15.02.2027** (ogłoszenie z 9.12.2026): zużycie pamięci poniżej progu P90 — sprawdzić w styczniu w Play Console → Android vitals, gdy będą dane od użytkowników (w 1.9.x druk Bluetooth na emulatorze: szczyt 233 MB); kod DEX — nie dotyczy (3,8 MB < 10 MB, R8 włączony); godła i pieczęcie urzędowe w zasadach o wprowadzaniu w błąd — nie dotyczy (własna ikona, bez godła i herbów, opis mówi, że to nie oficjalna aplikacja PSP ani ZOSP RP)
- [ ] Pomysł na później: **logowanie przez Facebooka** (Dawid, 27.11.2026: „faktycznie pomińmy") — w Firebase darmowe, ale wymaga aplikacji w Meta for Developers (z polityką prywatności i instrukcją usuwania danych dla Mety) i jej utrzymywania; dziś Google + link z e-maila obsłuży każdego

## Zgłoszenia po wydaniu 1.10 (Dawid, 18.12.2026)
Dawid 18.12.2026: „Apka jest w produkcji. Kilka rzeczy, które nie działają”,
po analizie: „zrób te 4 poprawki, ale nie rób jeszcze wersji 1.10.1 — są
kolejne poprawki/usprawnienia do dodania”. Gałęzie jedna na drugiej, od
`master` (fix/102 → …), więc ostatnia zawiera wszystkie; numer wersji bez
zmian. Do scalenia po teście Dawida.

Testy: **665** (było 645 + 1 pominięty), analiza bez uwag. Emulator
(18.12, wersja debug z fix/106): jednostka offline → ratownik i pojazd →
przejazd: po wybraniu kierowcy i dysponenta z podpowiedzi klawiatura znika
(przed wyborem otwarta); Ustawienia → „Usuń dane z telefonu” → okno →
ekran powitalny, nowa jednostka bez starych ratowników i pojazdów. Znane
ograniczenie Fluttera: ponowne dotknięcie osoby, która już jest wybrana
w polu, niczego nie robi (podpowiedzi i klawiatura zostają) — wystarczy
dotknąć obok. Dołączania i usuwania konta na emulatorze nie sprawdzimy
(brak konta Google).

- [x] **Nazwa jednostki po dołączeniu — z serwera** (fix/102; „po
  zainstalowaniu aplikacji w trybie offline dodałem OSP Testowo, a potem
  zalogowałem się Google i dołączyłem do OSP Kielno, to na górze dalej było
  OSP Testowo”). Przyczyna: nazwa i adres wpisane na telefonie liczą się
  jako zmiana nowsza od danych z serwera (żeby nie zgubić zmiany
  administratora zrobionej bez zasięgu) — także te wpisane offline przed
  dołączeniem. U zwykłego członka zostawały na telefonie; **u administratora
  szły na serwer i zmieniały nazwę i adres jednostki wszystkim** (odtworzone
  testem; w Kielnie nazwa na serwerze cała, bo dołączyło konto bez roli
  administratora). Teraz po zapisaniu członka nazwa, miejscowość i ulica na
  telefonie są czyszczone razem ze stemplem zmiany, a pobranie wpisuje dane
  jednostki. Zakładanie jednostki z danymi z telefonu bez zmian
  - testy: członek i administrator z nazwą offline (bez poprawki oba padają),
    zmiana nazwy po dołączeniu nadal idzie na serwer i do założyciela
  - doraźnie na urządzeniu z „OSP Testowo”: Ustawienia → Wyloguj → „Wyloguj
    i usuń dane”, zalogować się i dołączyć kodem jeszcze raz
- [x] **„Usuń dane z telefonu” w trybie offline** (feature/103; „nie ma opcji
  wylogowania/usunięcia testowej jednostki (w trybie offline)”). Bez
  logowania sekcja konta miała tylko „Zaloguj się kontem Google”, a „Wyloguj
  i usuń dane” pojawia się dopiero w jednostce — jedynym wyjściem było
  czyszczenie danych aplikacji w Androidzie. Teraz pod logowaniem (tylko bez
  logowania i bez jednostki) przycisk „Usuń dane z telefonu” → okno
  z potwierdzeniem → usunięcie jak przy „Wyloguj i usuń dane” (drukarka
  zostaje) i ekran powitalny. Bez synchronizacji przed usunięciem — nie ma
  serwera
  - testy: potwierdzenie usuwa i wraca do ekranu powitalnego, „Anuluj” nic
    nie usuwa, zalogowany i w jednostce nie widzą przycisku
- [x] **„Wspólne urządzenie jednostki” do zaznaczenia w oknie zaproszenia**
  (fix/104; „ten checkbox jest nieklikalny — jedynym sposobem jest dodanie
  kogoś i potem zmiana w członkach”). Samo pole działało; pole adresu od
  razu otwiera klawiaturę i na telefonie 360×740 okno przestawało się
  mieścić — `AlertDialog` niczego nie przewija, dół treści był ucięty i dotyk
  nie docierał do pola (na dużym ekranie działało, stąd testy tego nie
  łapały). Serwer to potwierdzał: tablet w Kielnie dołączył 17.12 jako zwykły
  członek, rola zmieniona 34 s później z listy członków. Teraz okno się
  przewija; tak samo „Dodaj ratownika” (krok „Załoga”) i „Nowy rodzaj”
  zagrożenia — jedyne inne okna z polem tekstowym bez przewijania
  - testy: zaproszenie jako wspólne urządzenie na ekranie 360×740
    z klawiaturą (bez poprawki: „RenderFlex overflowed by 318 pixels”);
    przegląd kodu — każde okno z polem tekstowym ma przewijanie (pilnuje też
    przyszłych okien)
- [x] **Klawiatura znika po wybraniu osoby z podpowiedzi** (fix/105; „fajnie
  byłoby, że jak już wybierzemy, to klawiatura znika — teraz znika po
  kliknięciu OK/Enter”). Podpowiedzi Fluttera zostawiają fokus w polu po
  wyborze. Teraz wybór zamyka klawiaturę w trzech polach: ratownik na
  miejscu w zastępie (kreator wyjazdu), kierowca w przejeździe, wspólne pole
  osoby (`PersonField` — obsługujący w przejeździe i w pracy sprzętu).
  W zastępie wyjście z pola dopasowuje wpisane z ręki nazwisko — po wyborze
  z listy to dopasowanie jest pomijane (bez tego osoba była przypisywana
  drugi raz i ostrzeżenie o uprawnieniach pokazywało się podwójnie)
  - testy: klawiatura po wyborze w trzech polach (bez poprawki widoczna),
    jedno przypisanie i jedno ostrzeżenie po wyborze, nazwisko wpisane
    z ręki nadal dopasowywane — także po wcześniejszym wyborze i wyczyszczeniu
- [x] **„Usuń konto” obejmuje wszystkie jednostki konta** (fix/106; zamyka
  „Osierocone jednostki po »Usuń konto«” z chore/100 — „Testy” i „Kielno
  Test” zostały bez nikogo). Przed usunięciem aplikacja szuka rekordów
  członka tego konta we wszystkich jednostkach (zapytanie po grupie
  `members` — zasady już na to pozwalały, **bez zmian na serwerze**)
  i każdą obsługuje jak bieżącą: członek usuwa swój rekord, założyciel
  przekazuje jednostkę następcy (ta sama kolejność: administrator, tablet,
  najdłużej obecny), a gdy jest sam — usuwa ją całą. Jeśli w którejś
  jednostce to konto jest wspólnym urządzeniem, nic się nie zmienia
  i aplikacja mówi, w której („najpierw administrator tej jednostki musi
  wyłączyć wspólne urządzenie”). Okno „Usuń konto” wymienia pozostałe
  jednostki („Konto należy też do: …”). Jednostka, której zasady nie
  pozwalają uporządkować z telefonu (np. już bez danych jednostki), nie
  blokuje usunięcia konta — zostaje do sprzątnięcia z konsoli. Strona
  usuwania danych: jedno zdanie o kilku jednostkach (PL i EN)
  - testy: pominięty test z chore/100 włączony (druga jednostka założona na
    innym urządzeniu znika razem z kodem), założyciel innej jednostki
    z członkami (przechodzi na następcę), członek innej jednostki na
    telefonie bez jednostki, wspólne urządzenie w innej jednostce (nic nie
    znika, komunikat z nazwą — także przed oknem); okno z listą jednostek
    i bez niej. Bez poprawki wszystkie cztery testy serwera padają
- [x] **Ustawienia: lista kategorii z podstronami** (feature/107; „póki co
  jest tam wszystko i ustawienia zrobiły się nieczytelne — zaproponuj, jak
  można to posegregować”, podział przyjęty: „taki podział jest chyba ok”).
  Ustawienia to teraz lista z krótkim podsumowaniem w każdym wierszu:
  **Jednostka** (nazwa · kod) — nazwa i adres na wydruki, kod zaproszenia,
  „Usuń jednostkę” u założyciela; **Członkowie jednostki** (tylko
  administrator w podłączonej jednostce); **Konto Google i synchronizacja**
  (adres · ostatnia synchronizacja albo „Błąd synchronizacji” na czerwono)
  — logowanie, wylogowanie, dołączanie, „Synchronizuj teraz”, „Usuń konto”
  na samym dole; **Drukarka Bluetooth** (wybrana drukarka); **O aplikacji**
  (wersja · rola). Pasek zleconego usunięcia jednostki i „zaktualizuj
  aplikację” stoją też nad listą. Podpowiedź „Dołącz do jednostki
  w Ustawieniach” na ekranie głównym prowadzi od razu na stronę konta.
  Ścieżki w tekstach poprawione: wiadomość z zaproszeniem, „O aplikacji”,
  komunikat po usunięciu jednostki, strona usuwania danych, polityka
  prywatności (PL i EN), regulamin, opis do Play Console
  („Ustawienia → Konto Google i synchronizacja → Usuń konto” — pasuje też
  do 1.10, gdzie to nagłówek sekcji)
  - testy (671): lista u administratora, członka i offline, błąd
    synchronizacji na liście, każdy wiersz otwiera swoją stronę, strona
    członków bez uprawnień; dotychczasowe testy Ustawień przestawione na
    podstrony, nawigacja („Menu główne” i strzałka) na każdej podstronie
- [x] **Raport e-mailem do stanowiska kierowania** (feature/108; „okienko
  z mailem do PSK — jak raport będziemy chcieli wysłać mailem, to jako
  odbiorca byłby od razu mail PSK”, potem: „Stanowisko Kierowania (PSK) —
  albo jakkolwiek to się nazywa, bo może też być MSK. Druga rubryka:
  dodatkowi odbiorcy maili (jak np. gmina), po przecinku, z limitem
  (np. 5)”, temat „jak zaproponowałeś, jest ok”). Ustawienia → Jednostka →
  „Raport e-mailem”: e-mail stanowiska kierowania i do 5 dodatkowych
  odbiorców po przecinku (sprawdzane adresy, powtórzenia usuwane). Wpisuje
  administrator; adresy idą na serwer jednostki razem z nazwą i adresem
  i trafiają do wszystkich (członek widzi je tylko do odczytu). W raporcie
  „Wyślij” pyta: **„E-mail do stanowiska kierowania”** (Do: PSK, DW:
  dodatkowi; bez PSK — dodatkowi jako główni) albo „Udostępnij inaczej”.
  E-mail otwiera się w programie pocztowym telefonu z odbiorcami, tematem
  „Wyjazd 12/2026 – OSP Kielno – 18.12.2026 – Pożar”, krótką treścią
  (godziny, miejsce, zagrożenie, pojazdy z liczbą osób, kierujący
  działaniem) i PDF w załączniku — wysyła strażak. Bez programu pocztowego
  — komunikat i zwykłe udostępnianie. Bez adresów „Wyślij” działa jak
  dotąd. Tylko wyjazdy (przekazania mienia bez zmian — pkt 2 pytania bez
  odpowiedzi). Polityka prywatności (PL i EN): adresy wśród danych
  jednostki, e-mail wysyła użytkownik
  - serwer: zasady dopuszczają pola `pskEmail` i `extraEmails` (tekst,
    254 i 1300 znaków) — **wdrożone na produkcję 18.12.2026** (przed
    wdrożeniem produkcja = `master`, sprawdzone). Aplikacja zapisuje te pola
    tylko w jednostkach, które ich używają; starsze wersje ich nie ruszają
  - PSK zostaje jednym adresem (Dawid, 18.12: „psk jako jeden odbiorca”)
  - APK testowe „OSP TEST” (obok wersji ze Sklepu):
    `Raporty-OSP-1.10.0-TEST-ustawienia-psk-arm64.apk` w Pobranych
  - Android: własny kanał `pl.osp.osp_app/email` i `MailFileProvider`
    (bez nowej biblioteki). Programy pocztowe wskazywane wprost (zapytanie
    o `mailto:`) — sposób z „selektorem” na emulatorze (Android 14, Gmail)
    kończył się „nie znaleziono” i lądował w zwykłym udostępnianiu
  - testy (695): odbiorcy, walidacja i limit 5, temat i treść, dane do
    Androida (PDF, nazwa pliku), zapis w bazie telefonu; okno wyboru
    (e-mail, inaczej, brak programu pocztowego, tylko dodatkowi); pola
    w Ustawieniach (zapis, błędy, widok członka); serwer: adresy do
    członka i ich usunięcie, członek ich nie zmienia, jednostka bez adresów
    nie zapisuje tych pól, adres wpisany offline nie przechodzi do
    jednostki przy dołączaniu (bez zmian w synchronizacji dwa testy padają);
    zasady serwera 58 testów + mutacje obu pól wykryte
  - emulator (18.12, debug): lista Ustawień i podstrony; adresy zapisane
    i ujednolicone („gmina@kielno.pl, wojt@kielno.pl”); **krok „Zastępy”
    w kreatorze wyjazdu: kierowca i dowódca z podpowiedzi — klawiatura
    otwarta przed wyborem, zamknięta po nim** (fix/105 na żywo); „Wyślij” →
    okno z odbiorcami → Gmail dostaje e-mail z PDF (na emulatorze bez konta
    Google zatrzymuje się na powitaniu — treść do sprawdzenia na telefonie)
  - niestabilny test (bez związku ze zmianą): „Wyjazd dopisany do
    ewidencji… znika sam po 8 s” raz przekroczył czas w pełnym przebiegu
    (zapis do Hive na prawdziwym czasie, 300 ms) — osobno przechodzi
  - **przetestowane przez Dawida na telefonie (18.12, OSP TEST): „Wszystko
    działa. Scal”.** Opis pola PSK w środku pustego pola to zwykłe
    zachowanie wszystkich pól w aplikacji (ulica też, gdy pusta) — bez
    zmian. Scalone do `master` 18.12.2026 razem z fix/102–feature/107
    i chore/101: 696 testów. W pełnym przebiegu raz padł niestabilny
    „wpisany stan na miejscu wygrywa z połową drogi” (trip_form_test: zapis
    Hive po zakończeniu testu) — osobno 2/2, drugi pełny przebieg zielony.
    Zasady serwera na produkcji = `master`. Strona (GitHub Pages z `master`)
    pokazuje już nowe ścieżki Ustawień, a w Sklepie jest jeszcze 1.10 —
    do wydania 1.10.1

## Wydanie 1.10.2 (chore/114, 22.12.2026)
Dawid 22.12.2026: „scal wszystko i wydaj 1.10.2 na produkcję”. Zawiera
feature/113. Numer **1.10.2+47**, zasady serwera i uprawnienia bez zmian.
- [x] Scalone do `master`: feature/113 z chore/109, 110 i 112
- [x] Paczka `Pobrane\Raporty-OSP-1.10.2-47.aab`, podpis ten sam co 1.10.1;
  732 testy, aktualizacja na emulatorze z zachowaniem danych
- [x] Nowe zrzuty w Sklepie (telefon, tablet 7" i 10") — `play.mjs
  production --wydaj --zrzuty`, w tej samej recenzji
- [x] Test wewnętrzny i produkcja: wysłane 22.12.2026, w recenzji Google
- [ ] Po publikacji: sprawdzić `node tool/play/play.mjs status`

## Wydanie 1.10.1 (chore/109, 18.12.2026)
Dawid 18.12.2026: „przygotuj 1.10.1 i paczkę AAB do Sklepu”. Zawiera
fix/102–feature/108 (wyżej). Numer **1.10.1+46** (w Sklepie 1.10.0 (45)).
Kroki w Play Console, notatki o wersji i nowy tekst „Dane logowania”
(ścieżka „Usuń konto” po feature/107) — `store/sklep-play.md`, sekcja
„Wersja 1.10.1”. „Bezpieczeństwo danych” bez zmian: adresy PSK
i dodatkowych odbiorców to „Adres e-mail” (już zadeklarowany, cel
„Funkcje aplikacji”), e-mail wysyła użytkownik ze swojego programu
pocztowego. Zasady serwera już na produkcji (feature/108).
- [x] **Paczka `Pobrane\Raporty-OSP-1.10.1-46.aab`** (65,3 MB):
  `pl.osp.osp_app` 1.10.1 (46), podpis kluczem wydań (SHA-256
  `7A:BD:…:EF:09`, ten sam co w 1.10.0), `jarsigner` — zweryfikowany.
  Uprawnienia bez zmian względem 1.10.0 (24); nowe w manifeście tylko
  zapytanie o programy `mailto:` i `MailFileProvider` (feature/108)
- testy: **697** (nowy: paczka w notatkach ma numer z `pubspec.yaml`,
  notatki i tekst dla recenzenta do 500 znaków, ścieżka „Usuń konto” jak
  w Ustawieniach — zły numer w `pubspec.yaml` test wykrywa), analiza bez
  uwag
- [x] **Test wewnętrzny: 1.10.1 (46) wgrane 19.12.2026** przez API (niżej)
- [x] **Aktualizacja 1.10.0 → 1.10.1 na emulatorze (19.12.2026)** — Dawid
  nie widział aktualizacji z testu wewnętrznego, a OSP TEST jej nie
  sprawdza (osobne dane). Na APK 1.10.0 (45) jednostka offline, pojazd,
  2 ratowników i wyjazd 0001/2026; na to APK 1.10.1 (46) z tego samego kodu
  i z tym samym kluczem co AAB: wszystko zostało, nowe Ustawienia działają,
  adres PSK zapisany na starych danych jest po ponownym uruchomieniu
  w oknie „Wyślij”, zero awarii. Bez konta Google — logowania
  i synchronizacji po aktualizacji emulator nie sprawdził. Instalacja APK
  arm64 na emulatorze x86 wymaga `adb install --abi arm64-v8a`
- [ ] Dawid: w Play Console „Dane logowania” (tekst w
  `store/sklep-play.md`)
- [x] **Produkcja: 1.10.1 (46) wysłane 19.12.2026** („Tak, wydaj na
  produkcję”), pełne wdrożenie po zatwierdzeniu; w Play „w recenzji”,
  do tego czasu w Sklepie jest 1.10.0
- [x] Opublikowane; chore/109 i chore/110 w `master` od 22.12.2026
- [x] **Wydania w Play bez klikania** (chore/110; „spróbujmy dać Ci dostęp
  do console google, tak żebyś mógł to zrobić beze mnie”): skrypt
  `tool/play/play.mjs` (`status`, `internal <aab>`, `production --wydaj`),
  konto usługi tylko z uprawnieniami do Raportów OSP, klucz poza
  repozytorium (`~/.keys`). Numer z `pubspec.yaml`, notatki ze
  `store/sklep-play.md`; na produkcję idzie tylko paczka, która jest już
  w teście wewnętrznym; trwającej recenzji skrypt nie anuluje. Testy:
  `node --test tool/play/notes.test.mjs` (4). „Dane logowania” i pozostałe
  deklaracje nadal ręcznie — w dokumentacji API nie ma do nich dostępu

## W toku (chore/064-paczka-play)
18.11.2026 konto osobiste w Play Console założone i zweryfikowane
(osoba niebędąca przedsiębiorcą — Dawid nie prowadzi działalności; publiczny
e-mail `raporty.osp@gmail.com`). Paczka do sklepu: AAB, wpis, grafiki
i odpowiedzi do formularzy. Kod aplikacji bez zmian — wersja zostaje **1.9.13+36**.

**Stan 20.11.2026:** aplikacja `pl.osp.osp_app` utworzona w Play Console;
wszystkie deklaracje (11/11), wpis w sklepie, ustawienia sklepu, zrzuty
telefonu i tabletów wgrane; klucz podpisywania zamieniony na nasz (PEPK);
**test wewnętrzny 1.9.19 (42) opublikowany i sprawdzony przez Dawida** —
instalacja ze Sklepu, logowanie Google i synchronizacja działają. Dalej:
test zamknięty (Polska, 12+ testerów, ta sama wersja z biblioteki, recenzja
Google), potem 14 dni i wniosek o produkcję.

**Stan 25.11.2026:** 21.11 wysłane 14 zmian do recenzji (test zamknięty
Alpha z 1.9.19 (42), Polska, lista 15 testerów, wpis, deklaracje). **Google
zatwierdził — test zamknięty działa, testerzy instalują** (Dawid, 25.11).
14 dni liczy się od dnia, w którym co najmniej 12 testerów ma przyjęte
zaproszenie. **27.11.2026: 12 testerów, dzień 1 z 14** (Play Console) — wniosek o produkcję najwcześniej ok. **10.12.2026**. Testerów
można dopisywać na bieżąco (lista e-mailowa ścieżki); kto przyjmie
zaproszenie, zostaje testerem do końca testu.
- [x] Wniosek o produkcję po 14 dniach (Panel → Produkcyjna → „Poproś
  o opublikowanie wersji produkcyjnej”; pytania o przebieg testu) — **wysłany
  10.12.2026**, odpowiedź Google do 7 dni. Testerzy: 10 strażaków z grupy OSP,
  reszta znajomi i rodzina, liczba zebrana w jeden dzień. Zgłosili drobne
  poprawki (m.in. inspekcja gotowości operacyjnej — już jest w 1.10,
  feature/084); we wniosku: w wersji ze sklepu jeszcze bez poprawek
- [ ] Do odpowiedzi Google: nie wstrzymywać testu zamkniętego, nie usuwać
  testerów, 1.9.19 (42) zostaje na ścieżce testu zamkniętego
- [ ] Po publikacji: na stronie `docs/index.html` „Jak zdobyć aplikację” →
  link do Sklepu Play; wybór krajów produkcji (komunikat o blokowaniu
  geograficznym w UE)

- [x] **AAB 1.9.13+36** podpisany kluczem wydań (SHA-1 `AC:02:…:BB`, ten sam co w kliencie OAuth), kopia w `Pobrane\Raporty-OSP-1.9.13-36.aab` — **zastąpiony przez 1.9.14+37** (fix/065), potem **1.9.16+39** (fix/066), a ostatecznie **1.9.19+42** (fix/067 i feature/068, `Pobrane\Raporty-OSP-1.9.19-42.aab`, 62,7 MB — tę wgrać do testu zamkniętego; uprawnienia bez zmian). Uprawnienia w paczce sprawdzone: bez `AD_ID`, zdjęć i filmów, usług na pierwszym planie — te deklaracje nie dotyczą
- [x] **`store/sklep-play.md`** — nazwa, krótki opis (77/80 znaków), pełny opis (z zastrzeżeniem, że to nie aplikacja PSP ani ZOSP RP), kategoria, dostęp dla recenzenta (po angielsku — tryb offline bez logowania), ankieta IARC, grupa docelowa 18+, pozostałe deklaracje, test zamknięty, informacje o wersji
- [x] **„Bezpieczeństwo danych"**: według pomocy Google wysłanie z telefonu to „zbieranie", a wyjątek dla Dysku obejmuje tylko kopię zapasową, której aplikacja nie czyta — my czytamy (synchronizacja), więc deklarujemy dane jako zbierane (imię i nazwisko, e-mail, adres, telefon, dokładna lokalizacja z „Wstaw adres z GPS", termin badań jako informacja o zdrowiu, treści użytkownika), opcjonalne, nieudostępniane, szyfrowane w przesyle. Na stronie „bez zbierania danych" → „autor nie zbiera danych", żeby nie przeczyć etykiecie w sklepie
- [x] **Strona „Usuwanie konta i danych"** (`docs/usuwanie-danych.html`, PL + EN) — Play wymaga linku, gdy aplikacja ma logowanie (Google jako OAuth): wylogowanie z usunięciem danych, odebranie dostępu na koncie Google, odebranie dostępu członkowi, folder `OSP_App_…` na Dysku, co zostaje u jednostki. Link ze strony głównej i obu wersji polityki
- [x] **Grafiki** (`store/grafiki/`): ikona 512 × 512 z logo A, grafika 1024 × 500 (źródło HTML obok, PNG z Edge bez okna, 24-bit bez przezroczystości)
- [x] **7 zrzutów ekranu** (`store/zrzuty/`, 1080 × 1857): ekran główny, wyjazdy, szczegóły wyjazdu, przekazanie mienia, ewidencja przejazdów, karta pracy pilarki, statystyki. Zmyślona jednostka „OSP Leśna Wola" i ratownicy — `integration_test/store_screenshots_test.dart` wpisuje dane prosto do bazy, sterownik `test_driver/store_screenshots.dart` zapisuje zrzuty. Emulator na czas zrzutów 9:16 (`wm size 1080x1920`) — Play nie przyjmuje proporcji ponad 2:1, a emulator ma 20:9
- [x] Test: strona usuwania danych podlinkowana, z nazwą aplikacji i krokami; przyciski, do których prowadzi („Wyloguj i usuń dane", „Członkowie jednostki", „Odbierz dostęp"), istnieją w aplikacji. Łącznie **525**

### Do zrobienia przez Dawida (kolejność)
- [x] Scalić (strona usuwania danych działa od 18.11.2026)
- [x] Google Cloud: ekran zgody OAuth „W produkcji" — inaczej recenzent nie zaloguje się swoim kontem (plan publikacji, pkt 5). **Zrobione 19.11.2026** bez weryfikacji (ekran „niezweryfikowana", limit 100 kont); w instrukcji dla recenzenta dopisane, jak przejść ten ekran. Logo do weryfikacji marki: `store/grafiki/logo-oauth-120.png`
- [ ] Play Console: utworzyć aplikację, wpis w sklepie, „Zawartość aplikacji" według `store/sklep-play.md`
- [ ] Test zamknięty: lista 12+ testerów, pierwsza wersja — **podpisywanie: „Użyj innego klucza" → eksport z magazynu kluczy Java (PEPK)**; pobrać `pepk.jar` i klucz szyfrowania, eksport zrobimy razem
- [ ] Wysłać do recenzji, potem link do testu dla kolegów

## Zrobione (chore/063-adres-kontaktowy)
Ustalenie z Dawidem z 18.11.2026: e-mail dewelopera w sklepie Play jest
publiczny, więc kontakt aplikacji to osobne konto `raporty.osp@gmail.com`
(Dawid je założył, przekazywanie poczty na prywatny adres), a nie prywatny
adres autora.

- [x] **`kContactEmail`** w `support_links.dart` — „Zgłoś problem" i „Zaproponuj usprawnienie" w „O aplikacji" piszą na adres aplikacji
- [x] Strona główna i polityka prywatności (PL i EN) — kontakt `raporty.osp@gmail.com`
- [x] Prywatny adres usunięty z kodu, strony i testów (w testach przykładowe konto). W historii publicznego repozytorium zostaje — przepisywanie historii nie jest warte zachodu
- [x] W Play Console: konto osobiste (rada z 18.11.2026 — aplikacja jest Dawida, nie jednej jednostki; konto organizacji wymaga D-U-N-S, dokumentów i zgody zarządu OSP), publiczny e-mail dewelopera `raporty.osp@gmail.com`
- [x] Test: strona i polityka mają tylko adres aplikacji, „O aplikacji" bez prywatnego adresu. Łącznie **524**
- [x] Wersja **1.9.13+36**

## Zrobione (fix/062-usuwanie-danych-z-dysku)
Decyzja Dawida z 16.11.2026 po znalezisku przy polityce prywatności: usunięty
wpis ma naprawdę znikać z Dysku jednostki, nie tylko z telefonów.

- [x] **Znacznik usunięcia bez treści** — sam `id`, `updatedAt`, `deleted`, `deletedAt` (`SyncJson.tombstone`). Dotąd był to pełny ostatni zapis rekordu, więc usunięty ratownik, osoba z przekazania mienia (imię, adres, telefon) czy adres wyjazdu zostawały w folderze jednostki. Scalanie korzysta tylko z tych czterech pól — sprawdzone w kodzie (wyjazdy, przekazania, przejazdy, praca sprzętu, listy ratowników, pojazdów i sprzętu, ochrona przejazdów w kreatorze)
- [x] **Stare pełne znaczniki odchudzane**: w telefonie przy starcie aplikacji (`slimStoredTombstones`), przychodzące z Dysku — przy zapisie (`saveTombstone` zawsze zapisuje bez treści). Najbliższa synchronizacja wysyła odchudzone znaczniki w miejsce plików z pełną treścią, a listy ratowników, pojazdów i sprzętu zapisują się na nowo bez usuniętych nazwisk
- [x] **Format synchronizacji 3** (`syncFormat`) — starsza wersja trzyma pełne znaczniki i odsyłałaby je na Dysk na zmianę z nową, a do tego gubiłaby „Wpisał" i wspólne konto (feature/058). Po pierwszej synchronizacji 1.9.12 na telefonie administratora (numer formatu i listy ratowników, pojazdów i sprzętu zapisuje administrator) telefony z wcześniejszą wersją dostają „zaktualizuj aplikację" i nie synchronizują, dopóki jej nie zainstalują
- [x] Polityka prywatności (PL i EN, docs/061): po usunięciu zostaje sam znacznik z identyfikatorem i datą, bez treści
- [x] Testy: znacznik bez treści i odchudzanie starego, format ≥ 3, dwa telefony — usunięty wyjazd i ratownik bez adresu i nazwiska na Dysku, stary pełny znacznik w telefonie odchudzony przy starcie i na Dysku, pełny znacznik z Dysku ze starszej wersji zapisany bez treści i zastąpiony na Dysku. Test blokady starszej wersji czyta numer formatu z kodu. Łącznie **523**
- [x] Wersja **1.9.12+35**

### Do sprawdzenia przez Dawida
- [x] Po instalacji 1.9.12 na swoim telefonie i synchronizacji: w folderze jednostki na Dysku plik usuniętego wcześniej wyjazdu (np. testowego) zawiera tylko `id`, daty i `deleted` — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)
- [x] Koledzy na starszej wersji widzą „zaktualizuj aplikację" — wysłać im 1.9.12 — **nieaktualne od 2.0** (bez Dysku, serwer jednostek; porządki 30.11.2026)

## Zrobione (docs/061-strona-i-polityka-prywatnosci)
Decyzja Dawida z 16.11.2026: strona aplikacji i polityka prywatności na
darmowym GitHub Pages, domena później. Pierwszy punkt planu publikacji w Play.

- [x] **Strona w `docs/`** (GitHub Pages z gałęzi `master`, folder `/docs`): strona główna (co robi aplikacja, cztery dokumenty, bez reklam i serwera, jak zdobyć, kontakt, kod źródłowy), polityka prywatności po polsku i po angielsku (angielska dla recenzentów Google). Logo z `assets/icon/osp_icon.svg`, jeden arkusz stylów, tryb jasny i ciemny, bez zewnętrznych skryptów i czcionek — strona o prywatności nie wysyła nic do innych firm. Plik `.nojekyll`
- [x] **Treść polityki sprawdzona z kodem**: dane w aplikacji (ratownicy, przekazania z adresem i telefonem osoby, autor wpisu), telefon i kopia zapasowa wyłączona, folder `OSP_App_…` na Dysku konta zakładającego, pełny dostęp do Dysku i dlaczego, oświadczenie o zasadach danych z API Google i ograniczonym użyciu (Limited Use, bez trenowania AI), lokalizacja tylko na „Wstaw adres z GPS" (geokodowanie systemu, zapisywany sam adres), Bluetooth, udostępnianie tylko na Dysk jednostki i tam, gdzie użytkownik sam wyśle, usuwanie (w tym znacznik usunięcia na Dysku — patrz „Ochrona danych"), RODO przez jednostkę jako administratora. Kontakt: adres z „Zgłoś problem", autor: mionsek
- [x] **„Polityka prywatności" w „O aplikacji"** (sekcja Kontakt) — Play wymaga linku także w samej aplikacji. Adres w `kPrivacyPolicyUrl` (`support_links.dart`) — przy przejściu na domenę zmienia się w jednym miejscu
- [x] Testy: strona główna prowadzi do obu wersji polityki, brak zewnętrznych skryptów i arkuszy, oświadczenie Google (zasady danych, Limited Use, cofnięcie dostępu), zgodność z kodem (nazwa folderu, zakres Dysku, `allowBackup="false"`), adres polityki, przycisk w „O aplikacji". Łącznie **517**
- [x] Wersja **1.9.11+34**

### Do zrobienia przez Dawida
- [x] Przeczytać stronę i politykę — zaakceptowane, scalone 18.11.2026
- [x] Po scaleniu: GitHub → repozytorium `osp-app` → Settings → Pages → „Deploy from a branch", gałąź `master`, folder `/docs` → Save. Po minucie strona jest pod `https://mionsek.github.io/osp-app/`

## Zrobione (feature/060-wybor-drukarki-bluetooth)
Pytanie Dawida z 15.11.2026: jak wygląda druk Bluetooth z niesparowaną
drukarką i czy da się wybrać urządzenie. Pierwszy raz wybór już był (lista
sparowanych, wyszukanie i sparowanie nowej), ale potem przycisk drukował
zawsze na zapamiętanej — przy dwóch drukarkach (np. w dwóch wozach) albo
wyłączonej trzeba było iść do Ustawień. Wybrany wariant A.

- [x] **„Wybierz inną" przy nieudanym połączeniu** — komunikat „Nie udało się połączyć z drukarką NETUM… Sprawdź, czy jest włączona, albo wybierz inną." z przyciskiem (8 s zamiast 4), który otwiera listę drukarek i drukuje na wybranej
- [x] **Przytrzymanie „Bluetooth"** — lista drukarek przed drukiem, także gdy jakaś jest zapamiętana. Na wyjeździe, przekazaniu mienia, statystykach, w ewidencji przejazdów i na karcie pracy urządzenia (przy pustych statystykach wyłączone jak sam przycisk). Wybrana drukarka zostaje domyślna. Zwykłe dotknięcie bez zmian — drukuje od razu. Przytrzymanie nie pokazuje już dymka z nazwą drukarki — tę widać na liście
- [x] Na liście drukarek obecna oznaczona „· obecna drukarka" i znaczkiem
- [x] **Połączenie z właściwą drukarką** — dotąd każde otwarte połączenie uznawano za dobre, więc po wybraniu innej drukarki wydruk poszedłby na poprzednią. Teraz aplikacja pamięta, z którą drukarką jest połączona, i przy innej najpierw się rozłącza (wtyczka nie łączy się ponownie przy otwartym połączeniu)
- [x] Podpowiedź w „O aplikacji" (druk na drukarce Bluetooth) i w Ustawieniach (Drukarka Bluetooth)
- [x] Testy: połączenie (ta sama drukarka bez ponownego łączenia, inna — po rozłączeniu, nieudane — od nowa), komunikat z „Wybierz inną" i druk na wybranej, która zostaje domyślna, przytrzymanie — lista bez łączenia i rezygnacja bez zmian, zwykłe dotknięcie bez listy, przytrzymanie tylko na „Bluetooth" na wszystkich pięciu ekranach. Łącznie **511**
- [x] Wersja **1.9.10+33**

### Do sprawdzenia przez Dawida
- [ ] Przytrzymanie „Bluetooth" na wyjeździe — lista drukarek, wydruk na wybranej
- [ ] Wyłączona drukarka — komunikat z „Wybierz inną"

## Zrobione (fix/059-jakosc-druku-bluetooth)
Zgłoszenie Dawida z 15.11.2026, po wydruku na NETUM XL-P801 z wersji 1.9.8:
„druk jest zdecydowanie za słaby. Ostatnim razem jak działała drukarka był
lepszej jakości" — poprawić, ale bez problemów z pamięcią.

- [x] **Przyczyna**: od fix/054 strona renderowała się od razu w rozdzielczości drukarki (201 DPI). Drukarka zna tylko „jest punkt / nie ma punktu", więc część cienkich kresek i drobnego tekstu wypadała z jednego punktu na granicy progu i chudła albo znikała. Do 1.9.3 strona szła dwa razy gęściej (402 DPI) i każdy punkt był średnią z czterech pikseli — druk był dobry, ale obraz całej strony (63 MB) i jego przekazanie przez wtyczkę `printing` (jeszcze 125 MB) wyłączały aplikację
- [x] **Nadpróbkowanie wraca, ale w pasach**: na Androidzie stronę renderuje własny kod (`PdfBandRasterizer.kt`, systemowy `PdfRenderer` — ten sam, którego używa `printing`) pasami po 64 wiersze druku, dwa razy gęściej, z uśrednieniem 2 × 2 i progiem 176 jak w 1.9.3. Naraz w pamięci jest jeden pas (ok. 2,4 MB) i obraz strony w szarości w rozdzielczości drukarki (ok. 4 MB, jeden bajt na punkt) — tylko on trafia do Darta. Próg i obrót bez zmian, po stronie Darta
- [x] **Strona po stronie**: kolejna renderuje się dopiero po wysłaniu poprzedniej. Wtyczka `printing` renderowała wszystkie strony od razu, niezależnie od tempa wysyłki — przy „Wszystkich kartach" obrazy stron mogły się zbierać w pamięci
- [x] Renderowanie na osobnym wątku Androida; błąd (także brak pamięci) wraca jako komunikat „Błąd druku: …", nie zamyka aplikacji. Na innych systemach (iOS w przyszłości) zostaje `Printing.raster` w rozdzielczości drukarki
- [x] **Sprawdzone na emulatorze w wersji wydania** (tymczasowo zamiast drukarki zapis zadania do pliku, potem usunięty): „Wszystkie karty" z listopada (karta drogowa i karta pracy sprzętu, 4 strony). Nowy druk: o 7–12 % więcej czarnych punktów niż w 1.9.4–1.9.8; w powiększeniu kropki linii wykropkowanych i cienkie kreski liter pełne, a dotąd miejscami chudły do jednego punktu. Pamięć: aplikacja przed drukiem 181 MB, w szczycie nowego druku 233 MB (z tworzeniem PDF kart), przy sposobie z 1.9.4–1.9.8 — 355 MB. Czas: 4,4 s zamiast 2,9 s na 4 strony
- [x] Testy: obraz w szarości na stronę A4 poniżej 5 MB, nadpróbkowanie tylko w pasie (pas < 8 MB, cała strona > 60 MB), uśrednianie i próg (punkt w połowie pokryty się drukuje, w ćwierci nie), RGBA na szarość, kolejność „renderuj stronę → wyślij → następna", parametry dla Androida (2×, pasy, DPI), błąd renderowania bez wysyłki, założenia kodu Androida (białe tło pasa, przesunięcie, osobny wątek). Łącznie **504**
- [x] Wersja **1.9.9+32**

### Do sprawdzenia przez Dawida
- [x] Wydruk na NETUM — **potwierdzone przez Dawida 15.11.2026** na potwierdzeniu udziału 0017/2026: „jakość wydruku jest o wiele lepsza"
- [x] Przekazanie mienia i „Wszystkie karty" na NETUM — karty działają (Dawid, 10.12.2026), przekazanie mienia też (Dawid, 12.12.2026, wersja 1.10)
- [ ] Przy kilku kartach naraz aplikacja się nie wyłącza

## Zrobione (feature/058-wspolne-konto-jednostki)
Decyzja Dawida z 12.11.2026: tablet w samochodzie ma działać na jednym koncie
jednostki (tym, na którym ją założono), bez zakładania drugiego konta. Bez
zmian każdy, kto weźmie tablet, byłby administratorem (założyciel jest nim
zawsze), a „Dodał" przy każdym wpisie pokazywałby adres jednostki.

- [x] **Przełącznik „Konto jednostki jest wspólne"** w Ustawieniach → Członkowie jednostki (widzi go administrator). Zapisany w `config/admins.json` jako `sharedFounder: true` i trzymany też lokalnie, jak lista administratorów — tablet bez zasięgu nie wraca po restarcie do uprawnień. Przed zmianą okno z opisem skutków
- [x] **Wspólne konto działa jak zwykły członek**: dodaje wyjazdy, przekazania i przejazdy, poprawia i usuwa tylko wpisy z konta jednostki; bez zarządzania członkami, uprawnieniami, listami i danymi jednostki. Z tabletu przełącznika nie widać, więc wyłączyć go może tylko administrator na własnym koncie. W Ustawieniach tabletu opis zamiast „Przełącz na swoje konto" (przełączenie nadawało wpisanemu adresowi uprawnienia administratora), rola „Wspólne konto jednostki", na czerwonym pasku „wspólne konto"
- [x] **Bezpiecznik**: włączyć można tylko przy co najmniej jednym administratorze na własnym koncie, a ostatniemu takiemu administratorowi nie da się odebrać uprawnień ani dostępu, dopóki przełącznik jest włączony. Gdyby mimo to nikogo takiego nie było (np. plik zmieniony ręcznie na Dysku), wspólne konto zachowuje uprawnienia — jednostka nie zostaje bez administratora. Wartość inna niż `true` w pliku = zwykły założyciel
- [x] **„Kto wpisuje?"** na wspólnym koncie — w podsumowaniu kreatora wyjazdu (podpowiedź: dowódca pierwszego zastępu) i w formularzu przekazania mienia (podpowiedź: przekazujący). Wybór z listy ratowników z wyszukiwarką, wymagany przy zapisie (chyba że lista ratowników jest pusta). Nie zapamiętuje ostatniej osoby — po zmianie załogi wpisy szłyby na złe nazwisko. Nowe pole `enteredById` (identyfikator ratownika, jak w obsadzie) w wyjeździe i przekazaniu, przez Dysk; wpisy z prywatnych kont mają plik bez zmian
- [x] **Szczegóły**: przy wpisie z tabletu „Wpisał: Nazwisko Imię" i „Konto: adres jednostki" zamiast „Dodał". Ratownik usunięty z listy — kreska. Poprawka z prywatnego konta (np. administratora) nie kasuje, kto wpisał. Wydruk bez zmian
- Ewidencja przejazdów i karta pracy sprzętu bez „Kto wpisuje?" — nie mają też „Dodał"; do dołożenia, jeśli tablet będzie wpisywał przejazdy
- **Ograniczenia**: blokada działa w aplikacji, nie na Dysku — konto jednostki zostaje właścicielem folderu, więc ktoś z tabletem mógłby otworzyć Dysk w przeglądarce. Na tablecie warto przypiąć aplikację (Ustawienia → Bezpieczeństwo → Przypinanie aplikacji). Wybór „Kto wpisuje?" to deklaracja, nie logowanie. Starsza wersja aplikacji nie zna nowego pola: poprawiając wpis z tabletu, zgubi „Wpisał", a zmieniając administratorów — wyłączy wspólne konto (konto jednostki odzyskuje wtedy uprawnienia). Format synchronizacji celowo bez podbicia, żeby test nie blokował telefonów kolegów na 1.9.6; przed publikacją rozważyć `syncFormat` 3 — **podbite w fix/062**
- [x] 24 nowe testy: reguła uprawnień (wspólne konto bez uprawnień przy administratorze na własnym koncie, bezpiecznik bez niego, założyciel na liście administratorów, telefon kolegi bez zmian, tablet poprawia tylko wpisy z konta jednostki), przełącznik na Dysku (bez administratora na własnym koncie się nie włączy, utrata uprawnień od razu i po restarcie, kolega widzi po synchronizacji, wyłączenie przywraca uprawnienia, ostatni administrator chroniony przy odbieraniu uprawnień i dostępu, zła wartość w pliku), pole na Dysku (przechodzi, stare wpisy bez zmian, zła wartość), ekrany (szczegóły z „Wpisał" i „Konto", ratownik usunięty, kreator na tablecie wymaga wyboru i go zapisuje, podpowiedź dowódcy, prywatne konto bez pytania i bez kasowania, przekazanie z podpowiedzią przekazującego, prywatne konto bez pola), Ustawienia (tablet bez „Przełącz na swoje konto" i bez zarządzania, administrator włącza po potwierdzeniu). Łącznie **491**
- [x] Wersja **1.9.7+30**

Dopytanie Dawida z 13.11.2026: czy opcja „konto współdzielone" nie powinna
być już przy zakładaniu jednostki, do tego samouczek i opis w „O aplikacji".

- [x] **Wspólne konto przy zakładaniu jednostki** — nie na ekranie „Nowa jednostka", tylko w oknie „Przełącz na swoje konto", które pojawia się zaraz po założeniu (i w Ustawieniach założyciela). Pole „Konto jednostki będzie wspólne": prywatne konto dostaje administratora i w tym samym kroku konto jednostki staje się wspólne. Na samym ekranie zakładania nie miałoby to skutku — nie ma jeszcze nikogo innego, kto byłby administratorem, więc konto jednostki i tak by nim zostało. W oknie z kodem zaproszenia dopisek, że konto jednostki może potem służyć np. na tablecie
- [x] **Samouczek „Tablet w samochodzie"** — okno z czterema krokami (administrator na własnym koncie → oznaczenie konta jako wspólne → zalogowanie tabletu kodem → „Kto wpisuje?") i „Dobrze wiedzieć" (co tablet może, kto wyłącza, co zrobić ze zgubionym tabletem). Otwiera się z Członków jednostki („Tablet w samochodzie — krok po kroku"), z Ustawień wspólnego konta („Jak to działa?") i z „O aplikacji"
- [x] **„O aplikacji" → „Jak korzystać"**: nowa pozycja „Tablet w samochodzie" z przyciskiem do samouczka
- [x] 7 nowych testów: przełączenie z zaznaczonym wspólnym kontem (konto jednostki bez uprawnień, prywatne administratorem) i bez zaznaczenia, okno przełączania przekazuje wybór i mówi o wspólnym koncie, samouczek z Członków jednostki, ze wspólnego konta i z „O aplikacji". Łącznie **498**
- [x] Wersja **1.9.8+31**

### Do sprawdzenia przez Dawida
- [ ] Samouczek: Ustawienia → Członkowie jednostki → „Tablet w samochodzie — krok po kroku" oraz „O aplikacji" → „Samouczek: tablet krok po kroku" — czy kroki są zrozumiałe
- [x] (Opcjonalnie, na jednostce testowej) założenie jednostki na koncie jednostki → „Przełącz na swoje konto" z zaznaczonym „Konto jednostki będzie wspólne" — po przełączeniu Ty administratorem, konto jednostki w Członkach jako wspólne — **nieaktualne**: przełączania nie ma od feature/081
- [x] Na swoim telefonie: Ustawienia → Członkowie jednostki → „Konto jednostki jest wspólne" — **nieaktualne**: przełącznik zastąpiło menu „Wspólne urządzenie” przy każdym koncie (feature/081)
- [x] Na drugim telefonie (albo tablecie) zalogowanym kontem jednostki: po synchronizacji rola „Wspólne konto jednostki", brak „Członków jednostki" i list do edycji; nowy wyjazd i przekazanie pytają „Kto wpisuje?"; u Ciebie w szczegółach „Wpisał" i „Konto" — **sprawdzone przez Dawida 29.11.2026** na tablecie (wersja 2.0)
- [x] Wyłączenie przełącznika ze swojego telefonu — konto jednostki znów administratorem — **nieaktualne**: zastąpione menu „Wspólne urządzenie”

## Zrobione (feature/056-kto-dodal)
Prośba Dawida z 11.11.2026, po teście na dwóch telefonach (wyjazd kolegi
widoczny u niego): przy wyjeździe i przekazaniu mienia mała informacja, kto
je dodał — tylko na ekranie, bez zmiany wydruku.

- [x] **„Dodał: e-mail"** w szczegółach wyjazdu (pod „Ratownicy") i przekazania mienia (pod „Miejscowość, dnia"). Adres to konto, z którego wpis zapisano (`createdBy` — zapisywane i synchronizowane przez Dysk od dawna, na nim stoi blokada „Edytuj" / „Usuń"), więc nic nie zmienia się w danych ani na wydruku. Wpisy dodane bez zalogowania nie mają autora — wtedy bez wiersza
- [x] Porządki w BACKLOG: odhaczone zrobione wcześniej SHA-1 w Google Cloud (15.10.2026), parowanie drukarki z aplikacji (fix/046) i ikona jednobarwna (feature/055); test na dwóch telefonach z różnymi kontami zaliczony; przy decyzji o nadpróbkowaniu druku Bluetooth dopisana zmiana z fix/054 i pomiar jakości z 11.11.2026
- [x] 3 nowe testy: „Dodał" z e-mailem kolegi na wyjeździe i na przekazaniu, brak wiersza przy wpisie bez autora. Łącznie **467**
- [x] Wersja **1.9.6+29**

## Zrobione (feature/055-ikony-kolory-logo)
Wybór Dawida z 9–11.11.2026: najpierw porównanie pięciu zestawów ikon, potem
klikalny katalog tylko z ikon wbudowanych (Material) i MDI, w którym sam
przypisał ikony. Do tego zasada: „Dodaj …" i lista pod nim to jedna sekcja —
ten sam kolor i nazwa w tej samej formie co reszta menu (wybrana opcja B:
„Wyjazdy", „Przekazania mienia", bez „Lista").

- [x] **Logo A — karta z płomieniem** na czerwieni OSP (#B71C1C). Źródło w `assets/icon/osp_icon.svg` (płótno 108 × 108 ikony adaptacyjnej, grupy: tło, karta, wycięcia); `tool/osp_icons/build_logo.py` renderuje z niego trzy PNG, a `flutter_launcher_icons` resztę. Nowe: **warstwa jednobarwna** do ikon tematycznych Androida 13+ (kształt karty z wyciętymi liniami i płomieniem), pierwszy plan bez wcięcia 16 % (to już całe płótno). Usunięty `tool/generate_icon.dart` — generator zastępczego logo z pierwszych gałęzi
- [x] **Ikony celów przejazdów** w ewidencji: wyjazd alarmowy — kogut (MDI), gospodarczy — wóz strażacki (był samochód), ćwiczenia — osoba przy tablicy (MDI, był biret), przegląd / naprawa — samochód z kluczem (MDI, był klucz). Tankowanie i „Inny" bez zmian. Ikony zagrożeń bez zmian
- [x] **Menu główne**: ewidencja przejazdów — droga z ołówkiem (`edit_road`), sprzęt — piła tarczowa (MDI). Te same ikony w „O aplikacji" → „Jak korzystać"
- [x] **Ikony MDI bez całego pakietu** — cztery rysunki z Material Design Icons (Pictogrammers, Apache 2.0) w czcionce `assets/fonts/OspIcons.otf` (1,3 KB), używane jak `Icons.*` przez `OspIcons` (`lib/core/theme/osp_icons.dart`). Pakiet `material_design_icons_flutter` odpadł: ostatnie wydanie z 2023, kilka tysięcy ikon. Czcionkę składa `tool/osp_icons/build_font.py` z niezmienionych plików SVG w `tool/osp_icons/svg/` (fontTools, ten sam plik przy każdym przebudowaniu). Licencja w `assets/fonts/MDI-LICENSE.txt` i na liście licencji w aplikacji
- [x] **Kolory par w menu**: „Wyjazdy" czerwone jak „Dodaj wyjazd" (było niebieskie), obie pozycje przekazań mienia niebieskie (były brązowe). Zielony odpadł — mają go ratownicy, a ewidencja morski. Niebieski to dalej kolor informacji i przycisku „Edytuj" (`OspTheme.info` = `sectionHandovers`); `sectionReportsList` usunięty. Karta „Postaw mi kawę" zostaje brązowa — własny kolor `OspTheme.coffee`
- [x] **„Lista wyjazdów" → „Wyjazdy"** w menu (`Wyjazdy (n)`, jak `Pojazdy (n)`) i w tytule ekranu listy. Przyciski „Lista wyjazdów" / „Lista przekazań mienia" pod wyjazdem i przekazaniem zostają — tam to polecenie „wróć do listy"
- [x] Sprawdzone na emulatorze w wersji wydania: menu (kolory par, „Wyjazdy", piła przy sprzęcie — czcionka przeżywa odchudzanie czcionek ikon), logo w szufladzie aplikacji
- [x] 6 nowych testów: każda ikona `OspIcons` ma znak w czcionce, a czcionka i licencja są w paczce; ikona aplikacji (czerwone tło z palety, warstwa jednobarwna, bez wcięcia); pary „Dodaj …" i lista w tym samym kolorze, niebieski przekazań nie powtarza się w innej sekcji; „Wyjazdy" bez „Lista"; ikony ewidencji i sprzętu te same w menu i w „O aplikacji"; ikona każdego celu przejazdu. Test nawigacji sprawdza tytuł „Wyjazdy". Łącznie **464**
- [x] Wersja **1.9.5+28**

## Zrobione (fix/054-bluetooth-i-karty-jak-na-papierze)
Zgłoszenia Dawida z testów 1.9.3 (8–9.11.2026, pięć zdjęć kart z Kielna
i dwa zrzuty podglądu ScanPrint): druk Bluetooth wyłącza aplikację; karta
w drukarce Bluetooth wychodzi pionowo i pomniejszona; karty mają być
„DOKŁADNIE TAKIE SAME" jak papierowe — także po eksporcie i wydruku z pliku;
Dering rozlicza wszystkie karty jednostki naraz; praca sprzętu przy
przejeździe ma być widoczna od razu pod licznikiem; cel jazdy P / MZ / Ć.

- [x] **Druk Bluetooth wyłączał aplikację** — odtworzone na emulatorze w wersji wydania: `OutOfMemoryError` przy przekazaniu obrazu strony z Androida do aplikacji. Strona była renderowana dwa razy gęściej niż drukarka (63 MB na stronę A4), a kanał wtyczki `printing` potrzebował na nią jeszcze 125 MB naraz. Teraz strona renderuje się od razu w rozdzielczości drukarki (16 MB). Sprawdzone tą samą ścieżką w wersji wydania (z tymczasowo podstawioną drukarką): „Wysyłanie do drukarki…" i odpowiedź drukarki zamiast zamknięcia aplikacji
- [x] **Karta w poziomie na Bluetooth** — wszystkie karty są teraz A4 w poziomie, a druk Bluetooth obraca je o 90°, więc wypełniają całą kartkę (test pilnuje, że krótszy bok A4 to dokładnie szerokość drukarki). Zrzuty z ScanPrint pokazywały zwykły PDF wysłany do aplikacji producenta, bo nasz druk się wyłączał — tam trzeba nacisnąć „Obracać"
- [x] **Karty jak na papierze** — jeden opis strony w milimetrach (`services/card_sheet.dart`: ramki, linie, scalone komórki, pogrubienia, kroje), z którego rysują się i PDF, i Excel. Układ, szerokości kolumn i wiersze odmierzone ze zdjęć:
  - karta drogowa (`services/trip_card.dart`) — kartka A4 składana na pół. Strona zewnętrzna: z lewej „ROZLICZENIE MATERIAŁÓW PĘDNYCH" (tabela „Pobrano (w litrach)" ze scalonym nagłówkiem i „Ogółem", 12 pozycji z kolumnami km/min · zużyto · Litry/Ilość litrów · ON · ET, „Obliczył", „Sprawdził"), z prawej okładka („OSP KIELNO", „Jednostka m..p.", ramka „NUMER EWIDENCYJNY KARTY PRACY / SERIA A/ /", tabela pojazdu: Marka · Typ · Rodzaj · Nr rej. · Numer operacyjny · Rodzaj paliwa ON/ET · normy, „Stan licznika autopompy", „ZAPISY DOTYCZĄCE OBSŁUG TECHNICZNYCH I TP."). Strona wewnętrzna: tabela przejazdów na całą szerokość, krojem jak Times, 24 wiersze, **bez kolumny „Lp."**, której papier nie ma; przypis „* np.. P-30…". Więcej niż 12 przejazdów — kolejne strony wewnętrzne
  - na karcie „Typ" to model (TGM 320), a „Rodzaj" to typ z formularza pojazdu (GBA 3/30), jak na papierze; normy w zapisie z karty: „26L", „0,26L/MIN", „0,13L/MIN", „2,5/M-C" (norma autopompy w aplikacji jest na godzinę — na karcie przeliczona na minutę)
  - karty pracy sprzętu (`services/equipment_card_sheet.dart`) — po dwie A5 obok siebie na kartce A4 w poziomie, jak drukuje je gmina: „Jednostka OSP Kielno", tytuł, „Na miesiąc", „Marka … Typ …", „Rodzaj … Stan Licznika ……", „Norma eksploatacyjna na 1 godz. Pracy … litrów", tabela na 20 wierszy. Tył z rozliczeniem — karty w odwrotnej kolejności, żeby po druku dwustronnym wypadły za swoim przodem
  - kroje Liberation Sans i Serif (wymiarami jak Arial i Times New Roman, SIL OFL — licencja w `assets/fonts/LIBERATION-OFL.txt`), w paczce aplikacji, bo karty drukuje się też bez internetu
- [x] **Excel taki sam jak wydruk** — każda strona karty to arkusz zbudowany z siatki granic wszystkich ramek: ramka to scalony zakres z tymi samymi liniami (cienkie i grube), krojem (Arial / Times New Roman), wielkością i pogrubieniem; wydruk A4 w poziomie, cała strona na jednej kartce. Liczby (liczniki, minuty, litry) jako liczby. Arkusz z feature/053 z formułami zastąpiony — formuły nie dawały się pogodzić z układem papierowej karty. Sprawdzone `openpyxl`: zero nachodzących scaleń, ustawienia wydruku jak trzeba
- [x] **Wszystkie karty miesiąca naraz** — przyciski w ewidencji przejazdów pytają: „Wszystkie karty — listopad 2026 (karty drogowe: 2, karty pracy sprzętu: 6)" albo „Tylko karta drogowa …". Wszystkie to każdy pojazd i każde urządzenie z własnym silnikiem, także nieużywane w tym miesiącu — jeden PDF albo jeden plik Excela. Pojedyncza karta urządzenia dalej z jego ekranu (`widgets/card_output.dart` — wspólny druk, wysyłka, Bluetooth i Excel)
- [x] **Cel jazdy** — „P" (pożar), „MZ", „Ć" (ćwiczenia), „Tankowanie", „Powrót"; w rubryce na środku
- [x] **Praca sprzętu przy przejeździe** — sekcja zaraz pod „Stanem licznika pojazdu" (dotąd na samym dole formularza), w ramce jak licznik, każde urządzenie w osobnym kafelku, wyraźny przycisk „Dodaj urządzenie". Na liście sprzęt wozu tego przejazdu i „Bez przypisanego wozu"; sprzętu innych wozów nie ma (wybrany wcześniej zostaje, żeby nie zniknął)
- [x] „Stan licznika" → **„Stan licznika pojazdu"** w formularzu przejazdu
- [x] **„Rozruch kontrolny"** na liście sprzętu w całości (był ucięty do „Rozruch kontr…" — pojedynczy przycisk paska miał limit szerokości jak jeden z pięciu). To wpis rozruchu kontrolnego od razu na kartach pracy wszystkich urządzeń z silnikiem (pozycja 6 rozliczenia)
- [x] Usunięte: stare generatory kart (`trip_card_pdf.dart`, `equipment_card_pdf.dart`, `trip_card_xlsx.dart`, `equipment_card_xlsx.dart`), formuły, wypełnienia i podziały stron w `xlsx_writer.dart`, kolor `OspTheme.spreadsheetHeader`
- [x] „O aplikacji": karty jak papierowe (kartka składana, druk dwustronny wzdłuż krótszej krawędzi, dwie A5 na kartce), wszystkie karty naraz, sprzęt pod licznikiem; Excel bez obietnicy przeliczania
- [x] Testy: druk Bluetooth (rozmiar obrazu strony, obrót, próg czerni), karty (napisy i wartości z papieru, normy, rozliczenie, scalenia, 24 wiersze bez „Lp.", „Ć" na środku, dwie A5 i odwrócony tył, marginesy ≥ 8 mm, napisy bez nakładania), Excel z tego samego opisu (te same napisy, scalenia, grube linie, kroje, liczby), PDF (liczba stron), cel jazdy, sprzęt pod licznikiem i lista bez sprzętu innych wozów, wybór „wszystkie karty / jedna", pełny „Rozruch kontrolny"
- [x] Wersja **1.9.4+27**

Do rozważenia: norma autopompy w formularzu pojazdu jest „na godzinę pracy",
a karta i Dering podają ją na minutę (0,26 l/min). Pole można przestawić na
minuty (zapis dalej w godzinach, bez zmiany danych na Dysku).

## Zrobione (feature/053-powitanie-na-pasku)
Uwagi Dawida z testów 1.9.1 (6.11.2026): „Witaj, Dawid" ma stać na samej
górze, na czerwonym pasku, razem z nazwą jednostki — nie pod nim na białym;
w pojeździe „Marka — Mitsubishi, Model — L200, Typ — GCBA / SLRt", a marka
i model tak samo w sprzęcie.

- [x] **Marka, Model, Typ w pojeździe** — dotąd model był podpisany „Typ" („np. L200"), a typ — „Rodzaj" („np. SLRr"), jak na starych drukach, gdzie „typ" znaczył model (Star 244). Teraz: Marka (np. MITSUBISHI), Model (np. L200), Typ (np. GCBA, SLRt). Tak samo w nagłówku karty drogowej. Pola w bazie i na Dysku bez zmian (`make`, `model`, `kind`) — pojazdy wpisane wcześniej same pokazują się pod nowymi podpisami, starsze wersje aplikacji czytają je jak dotąd
- [x] **Marka i Model w sprzęcie** — „Typ (opcjonalnie)" to teraz „Model (opcjonalnie)", także w nagłówku karty pracy urządzenia („Rodzaj" na karcie urządzenia to dalej jego nazwa z listy, np. „Motopompa pływająca")
- [x] **Powitanie na pasku ekranu głównego** — wyższy pasek z dwiema liniami: „Witaj, Dawid", a pod spodem „OSP w Kielnie · administrator" / „· członek jednostki" / „· dane tylko na tym telefonie". Nazwa jednostki stoi na ekranie raz, nie dwa (dotąd była na pasku i pod nim); bez nazwy — „OSP". Za długie imię lub adres e-mail kończy się wielokropkiem, ikona synchronizacji zostaje po prawej
- [x] Zalogowany bez jednostki: wskazówka „Dołącz do jednostki w Ustawieniach" pod paskiem — teraz kafelek, który od razu otwiera Ustawienia (na pasku się nie mieści)
- [x] Porządek w opisach w kodzie ekranu głównego — opisy karty „postaw mi kawę" i „Pierwszych kroków" stały nad powitaniem, wróciły nad swoje klasy
- [x] Testy powitania sprawdzają, że napis jest na pasku i że nazwa jednostki nie powtarza się pod nim; nowe: kafelek prowadzi do Ustawień, jednostka bez nazwy. Nowe testy formularza pojazdu (Marka / Model / Typ trafiają do swoich pól, pojazd wpisany wcześniej pokazuje je pod nowymi podpisami) i sprzętu (marka i model zapisane)
- [x] Wersja **1.9.2+25**

Dalsze uwagi z testów 1.9.2 (6.11.2026, zrzuty „Ewidencja przejazdów"
i „Przekazanie mienia"): ikony obok tytułu ucinały go („Ewidencj…",
„Przekazanie …"), a druk był raz w ikonach na górze, raz w przyciskach na dole
treści. Z trzech pokazanych układów Dawid wybrał A — tytuł na górze, niżej
podpisane przyciski, wszędzie tak samo. Do tego eksport do Excela: „może
trzeba będzie to wysłać, lub ewentualnie poprawić przed wysłaniem (bo paliwo
się nie zgadza czy coś)" — na początek ewidencja przejazdów i spalanie.

- [x] **Pasek akcji pod tytułem** (`widgets/action_strip.dart`) — na czerwonym pasku zostają tylko strzałka wstecz, tytuł i domek, więc tytuł się nie ucina. Pod nim jasny pasek z ikonami podpisanymi pod spodem, zawsze w tej kolejności: Drukuj · Bluetooth · Wyślij · Excel · Edytuj · Usuń (czerwone). Pasek nie przewija się z treścią
  - wyjazd i przekazanie mienia: druk przeszedł z dołu przewijanej treści na pasek; Edytuj i Usuń jak dotąd tylko dla autora i administratora. Pod treścią zostały „Lista wyjazdów" / „Lista przekazań" i „Wróć do menu głównego"
  - ewidencja przejazdów i karta pracy urządzenia: ikony z paska tytułu na pasek akcji, z nowym przyciskiem Excel
  - statystyki: przyciski z dołu na pasek, **nowy druk przez Bluetooth** (w pionie, bez obrotu); w roku bez wyjazdów przyciski zostają na miejscu, wyszarzone
  - lista sprzętu: „Rozruch kontrolny" z podpisem zamiast samej ikony
  - formularz przejazdu i pracy sprzętu: „Usuń przejazd" / „Usuń wpis" pod przyciskiem zapisu zamiast kosza obok tytułu
  - dłuższy opis przycisku po przytrzymaniu, np. „Drukuj (2 egzemplarze)", „Drukuj na <nazwa drukarki>"
  - pusty miesiąc: przy „Wyślij" i „Excel" okno pyta „Wyślij pustą kartę" zamiast „Drukuj pustą kartę"
  - ostrzeżenie o zdublowanym numerze wyjazdu odsyła do „Usuń" pod tytułem zamiast do „kosza u góry ekranu"
- [x] **Ekran „O aplikacji" aktualny** — dopisana karta pracy sprzętu silnikowego (dokumenty), „Dodaj sprzęt" i „Karta w Excelu" (jak korzystać); pojazd z marką, modelem, typem i normami paliwa; druk i wysyłka opisane jako pasek pod tytułem („Drukuj", „Bluetooth", „Wyślij", „Edytuj", „Usuń") zamiast „przycisku na górze" i „Udostępnij / Wyślij"; statystyki także przez Bluetooth; karta pracy drukuje się w pionie
- [x] **Karta drogowa w Excelu** (`services/trip_card_xlsx.dart`) — przycisk Excel w ewidencji wysyła plik `karta_drogowa_<wóz>_<rrrr-mm>.xlsx` tym samym oknem „Udostępnij" co PDF. Treść jak na wydruku (te same wiersze z `TripCardPdf.tripRowTexts`, liczniki, minuty i postój jako liczby), ale rozliczenie materiałów pędnych to formuły: poprawiony licznik, minuty urządzeń, postój albo norma w nagłówku przeliczają kilometry i litry same. Kolumna pomocnicza „Przebyto km" liczy kilometry każdego przejazdu z liczników i nie drukuje się (obszar wydruku A–N). Arkusz liczy też to, czego wydruk nie zna: pozycję 2 z tabeli „Pobrano", 3 (1 + 2) i 11 (3 − 9); dopóki nikt nie wpisze stanu z poprzedniego miesiąca ani kwitów, zostają puste. Wydruk z Excela: A4 w poziomie, rozliczenie od nowej strony (skala zamiast „dopasuj do strony", bo przy dopasowaniu Excel pomija ręczny podział strony)
- [x] **Karta pracy sprzętu w Excelu** (`services/equipment_card_xlsx.dart`) — to samo dla urządzenia z własnym silnikiem: A4 w pionie, litry w kolumnie ET albo ON według rodzaju paliwa, godziny jako „1 godz. 30 min". Ukryta przed wydrukiem kolumna „Rozruch" (tak / puste) rozdziela minuty na pozycję 4 i 6 — dopisany w Excelu wiersz z „tak" liczy się jako rozruch kontrolny
- [x] Plik .xlsx składany z ręki (`services/xlsx_writer.dart`: tekst, liczby, formuły z policzonym wynikiem dla podglądu w poczcie, ramki, scalenia, obszar wydruku, podział strony) na `archive`, który już był w aplikacji przez bibliotekę PDF. Wysyłka przez nowy pakiet `share_plus` — `Printing.sharePdf` oznacza każdy plik jako PDF. Tło nagłówków tabel w palecie (`OspTheme.spreadsheetHeader`)
- [x] Sprawdzone poza testami: oba pliki otwiera `openpyxl` bez ostrzeżeń, a silnik formuł `pycel` liczy te same liczby co aplikacja i przelicza je po poprawce (licznik po powrocie +10 km → 110 km i 35,2 l; dopisany rozruch → pozycja 6)
- [x] Testy: zapis arkusza (litery kolumn, części pliku, polskie znaki i znaki specjalne, jeden styl dla wielu komórek, ramka scalonych), karta drogowa (wiersze jak w PDF, liczby zamiast tekstu, kilometry z liczników, normy w komórkach, rozliczenie, „Pobrano" i „pozostało", pojazd bez norm, pusty miesiąc, ustawienia wydruku, nagłówek, nazwa pliku), karta pracy (wiersze i rozruchy, ET/ON, bez rodzaju paliwa, wydruk). Widok: pasek na wyjeździe (autor i kolega), przekazaniu, statystykach (pusty rok wyszarzony), ewidencji (z Excelem) i „Usuń przejazd" pod zapisem
- [x] Wersja **1.9.3+26**

Na później: raport z wyjazdu i przekazanie mienia w Wordzie — na razie nie,
bo poprawka w Wordzie nie wraca do aplikacji ani na Dysk; poprawia się
w aplikacji („Edytuj") i drukuje jeszcze raz. Do powrotu, jeśli gmina zacznie
wymagać pliku .docx.

## Zrobione (feature/052-karta-pracy-sprzetu)
Wzór „Miesięcznej karty pracy sprzętu silnikowego" z OSP Kielno (zdjęcia
karty motopompy pływającej Niagara, 5.11.2026) i odpowiedzi Deringa:
karta miesięczna; wpisuje się „rozruch 15 min" albo czas pracy przy akcji;
czas w minutach; paliwo z kanistrów rozpisuje się na cały sprzęt; na karcie
wozu tylko przejazdy, km, minuty postoju i minuty pompy. Część
nierozstrzygnięta — w „Sprzęt i karty pracy urządzeń" (Do zrobienia).

### Karta pracy urządzenia
- [x] **Wydruk karty** dla każdego urządzenia z własnym silnikiem — A4 w pionie, dwie strony jak na papierze. Przód: jednostka, miesiąc, marka, typ, rodzaj (nazwa z listy sprzętu), stan licznika, norma na godzinę pracy, tabela „Data / Nazwisko i imię obsługującego / Minut pracy / Cel użycia / Podpis dysponenta". Tył: tabela licznika, „Pobrano w litrach" (dnia, nr kwitu, paliwa, oleju, podpisy) i rozliczenie w litrach ET / ON w ośmiu pozycjach, „Obliczył" i „Sprawdził". Drukarka systemowa, Bluetooth (bez obrotu — strona jest w pionie) i udostępnianie
- [x] **Wypełnia się samo**: praca przy akcjach i ćwiczeniach z ewidencji przejazdów (także wpisy sprzed listy sprzętu — po nazwie), rozruchy z nowych wpisów. „Cel użycia": skrót zdarzenia i miejscowość z wyjazdu alarmowego („MZ, Kielno"), inaczej cel i miejsce przejazdu („Ćwiczenia, Szemud"), przy rozruchu „Rozruch kontrolny"
- [x] **Rozliczenie**: pozycja 4 (przepracowano godz. i min.) i 5 (zużyto) z pracy, pozycja 6 (zużyto na rozruchy i kontrole) z rozruchów, 7 — suma; litry normą urządzenia, w kolumnie ET (benzyna, mieszanka) albo ON. Bez normy albo rodzaju paliwa — puste i ostrzeżenie na ekranie przed drukiem. Pobrane paliwo, stany z poprzedniego miesiąca i licznik — puste, do wypełnienia długopisem (zasada karty drogowej: lepiej puste niż zmyślone)
- [x] **Ekran karty**: dotknięcie urządzenia z własnym silnikiem na liście sprzętu; wybór miesiąca, podsumowanie (praca, rozruchy, paliwo), wiersze z przejściem do przejazdu albo wpisu, „Dodaj pracę". Sprzęt zasilany z wozu nie ma karty — jego minuty są na karcie drogowej

### Rozruchy i praca bez wyjazdu
- [x] **„Rozruch kontrolny"** na liście sprzętu — jeden zapis dla zaznaczonych urządzeń (domyślnie wszystkich z własnym silnikiem), 15 min, data, obsługujący. Z karty urządzenia — „Inna praca" z celem użycia (ćwiczenia w remizie, prace gospodarcze). Wpisy może dodawać każdy członek jednostki; poprawia i usuwa autor albo administrator
- [x] Synchronizowane przez Dysk jako osobne pliki w nowym folderze `equipment_work/`, ze stemplami i znacznikami usunięcia. Starsze wersje aplikacji folder pomijają — format danych bez zmian (`syncFormat` 2)

### Obsługujący i marka
- [x] **„Obsługujący"** przy urządzeniu z własnym silnikiem w przejeździe — podpowiada najpierw zastęp z wyjazdu, potem resztę kartoteki; można wpisać nazwisko spoza niej. W pliku przejazdu tylko gdy wpisany — wpisy bez niego mają tę samą treść co dawniej. Uwaga: przejazd poprawiony na telefonie z 1.8.0 lub starszą traci obsługującego
- [x] **Marka** sprzętu osobno od typu — jak w nagłówku karty („Niagara", „GXV160KN/5")

### Karta drogowa wozu: dwa wiersze na wyjazd, jak na papierze
Wypełniona karta Kielna (zdjęcie z 7.08.2026, wyjaśnione przez Dawida
5.11.2026) ma na każdy wyjazd dwa wiersze: „OSP – Kielno · MZ" i „Kielno –
OSP · Powrót". Aplikacja drukowała jeden wiersz z pełnymi adresami i celem
„Wyjazd alarmowy". Dawid wybrał wersję jak na papierze.
- [x] **Dwa wiersze na przejazd**: wyjazd (odjazd z OSP i licznik przed wyjazdem → przyjazd na miejsce i licznik na miejscu) i „Powrót" (wyjazd z miejsca i licznik na miejscu → przyjazd do OSP i licznik po powrocie). Minuty sprzętu, dodatki i postój w wierszu wyjazdu — tak jest na wypełnionej karcie. Data wiersza „Powrót" z wyjazdu z miejsca albo powrotu (akcja po północy). Lp. tylko przy wierszu wyjazdu
- [x] **Skróty jak w Kielnie**: „OSP" zamiast adresu remizy, sama miejscowość zamiast adresu („Kielno, Szkolna 5" → „Kielno"), cel wyjazdu alarmowego z raportu jako MZ / P / AF; pozostałe cele bez zmian („Ćwiczenia", „Tankowanie", „Wyjazd gospodarczy"). Te same skróty w „Celu użycia" karty pracy sprzętu (`TripLabels`)
- [x] **Pobyt na miejscu w przejeździe** — nowe, nieobowiązkowe pola: godzina przyjazdu na miejsce, godzina wyjazdu z miejsca i licznik na miejscu. Godziny ułożone w formularzu jak wiersze karty (Odjazd · Na miejscu / Z miejsca · Przyjazd). Puste zostają puste na wydruku — także we wszystkich przejazdach sprzed tej wersji. Licznik na miejscu spoza zakresu przejazdu ostrzega (formularz i lista), nie blokuje. Na Dysk tylko gdy wpisane — przejazdy bez nich mają tę samą treść co dawniej. Uwaga: przejazd poprawiony na telefonie z wersją sprzed 1.9.1 traci pobyt na miejscu
- [x] Szersze kolumny godzin — nagłówki „Odjazdy / Godz.Min." i „Przyjazdy" łamały się w połowie słowa
- [x] **Błąd złapany na emulatorze**: ostrzeżenie o liczniku na miejscu wstawiało się jako osobny wiersz między pola, przez co pole „Po powrocie" budowało się od nowa i w trakcie pisania traciło kursor — kolejne cyfry trafiały do innego pola (3529 → „35" i „35259"). Ostrzeżenie jest teraz podpisem pod polem; test wpisuje licznik cyfra po cyfrze i sprawdza, że kursor zostaje (bez poprawki test nie przechodzi)

### Porządki
- [x] Druk przez Bluetooth w jednym miejscu (`printOnBluetoothPrinter`) — raport, przekazanie mienia i karta drogowa miały trzy kopie tych samych kroków; liczby z przecinkiem i linie podpisu wspólne dla obu kart (`PdfOutput`); wybór miesiąca wspólny dla obu kart

### Testy i wersja
- [x] 24 nowe testy: wiersze karty (praca z przejazdów i rozruchy, tylko tego urządzenia i miesiąca, wpis sprzed listy po nazwie, cel użycia, obsługujący), rozliczenie z normą i bez, miesiące, kolumna ET / ON, zapis na Dysk (praca sprzętu, obsługujący, marka), baza (kolejność, znacznik usunięcia, usunięcie danych), dwa telefony (rozruch dociera, usunięcie też), wydruk (pusta karta, sprzęt bez danych, przejście na kolejne strony), ekrany (karta z podsumowaniem, ostrzeżenie o braku normy, rozruch całego sprzętu, inna praca z karty, otwarcie karty z listy, obsługujący w przejeździe, nawigacja). Łącznie **411**
- [x] Karta drogowa w dwóch wierszach — 10 testów: skróty zdarzeń i miejsc, oba wiersze z pobytem na miejscu i bez, ćwiczenia w remizie, akcja po północy, ostrzeżenie o liczniku na miejscu, zapis na Dysk (przejazd bez pobytu ma tę samą treść), formularz (układ godzin, licznik na miejscu z ostrzeżeniem i zapisem). Łącznie **421**
- [x] Wersja **1.9.1+24** (1.9.0 zbudowana wcześniej tego dnia, bez dwóch wierszy)

## Zrobione (feature/051-sprzet-i-powitanie)
Prośby Dawida z 5.11.2026: powitanie na ekranie głównym oraz lista sprzętu
po rozmowie z Deringiem o kartach pracy urządzeń. Część zależna od wzoru
karty urządzenia — w „Sprzęt i karty pracy urządzeń" (Do zrobienia).

### Powitanie
- [x] **„Witaj, Dawid"** na górze ekranu głównego — imię z konta Google, a bez niego adres e-mail. Pod spodem jednostka i rola: „OSP w Kielnie · administrator" / „· członek jednostki", a bez jednostki „Dane tylko na tym telefonie — dołącz do jednostki w Ustawieniach". „Administrator" zamiast „jesteś administratorem" — aplikacja nie wie, czy pisze do kobiety, czy do mężczyzny

### Sprzęt
- [x] **Lista sprzętu** w menu pod „Pojazdy" (agregat, pilarka, autopompa…): nazwa, wóz (opcjonalnie), **napędzany silnikiem wozu albo własny silnik**, rodzaj paliwa (benzyna, mieszanka, ON) i norma w l/godz. (dla własnego silnika), typ / model i numer fabryczny lub inwentarzowy. Pogrupowana według wozów; sprzęt usuniętego wozu wraca do „bez przypisanego wozu"
- [x] Listę prowadzi administrator, jak listę pojazdów: synchronizowana przez Dysk (`config/equipment.json`) ze stemplami i znacznikami usunięcia; telefon bez uprawnień jej nie wysyła; przy dołączaniu obowiązuje lista jednostki, a ostrzeżenie wymienia sprzęt z telefonu, który zostanie usunięty; „Wyloguj i usuń dane" usuwa też sprzęt
- [x] **Wybór w przejeździe**: najpierw sprzęt wozu tego przejazdu, pod „Inne" sprzęt nieprzypisany i z innych wozów (z nazwą wozu), na końcu „Spoza listy — wpisz nazwę". Wpis zapamiętuje urządzenie i kopię nazwy — zmiana nazwy na liście nie zmienia historii, a starsze wersje aplikacji czytają samą nazwę. Wpis sprzed listy dostaje urządzenie przy zapisie, gdy nazwa pasuje. Bez listy sprzętu — dawna stała lista, jak dotąd
- [x] **Karta drogowa: kolumna 10 i pozycja 5 tylko ze sprzętu zasilanego z wozu.** Dotąd minuty wszystkich urządzeń (pilarka, agregat) liczyły się normą autopompy i zawyżały paliwo z baku wozu. Wpisy sprzed listy: autopompa i wyciągarka się liczą, agregat, piła i wentylator nie; nazwy wpisane ręcznie i przejazdy z jedną dawną liczbą — jak dotąd. Ta sama suma w podsumowaniu miesiąca w ewidencji. Ponowny wydruk starej karty może się więc różnić, jeśli wpisano tam pilarkę albo agregat
- [x] Format danych na Dysku bez zmian (`syncFormat` 2) — starsze wersje działają dalej, nowy plik `equipment.json` po prostu pomijają

### Testy i wersja
- [x] 23 nowe testy: co liczy się na karcie wozu (sprzęt z wozu, z własnym silnikiem, wpisy ze starej listy, nazwa spoza listy, przejazd z jedną liczbą, rozpoznanie po nazwie), zapis sprzętu i przejazdu na Dysk (wpis bez urządzenia ma tę samą treść co dawniej — nie jest wysyłany ponownie), baza (kolejność, znacznik usunięcia, usunięcie danych, lista przy dołączaniu), dwa telefony (dodanie, zmiana i usunięcie docierają, telefon bez uprawnień nie wysyła, ostrzeżenie przy dołączaniu), ekrany (powitanie w czterech stanach, lista pogrupowana, blokada dla członka, formularz bez paliwa dla sprzętu z wozu, zapis nowego sprzętu, wybór w przejeździe z „Inne" i „Spoza listy", nawigacja na ekranach sprzętu). Łącznie **387**
- [x] Wersja **1.8.0+22**
