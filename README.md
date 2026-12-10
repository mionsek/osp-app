# Raporty OSP

Darmowa aplikacja na Androida dla Ochotniczych Straży Pożarnych. Na miejscu
zdarzenia wypełnia się w niej dokumenty wymagane po działaniach ratowniczych,
a w jednostce prowadzi ewidencję przejazdów i pracy sprzętu.

Strona aplikacji: <https://mionsek.github.io/osp-app/>

Raporty OSP to niezależny, społeczny projekt. Nie jest oficjalną aplikacją
Państwowej Straży Pożarnej ani Związku Ochotniczych Straży Pożarnych RP.

## Co robi

- **Cztery dokumenty w układzie papierowych formularzy:** potwierdzenie
  udziału w działaniu ratowniczym, potwierdzenie przekazania terenu, obiektu
  lub mienia (wzór z rozporządzenia MSWiA z 17 września 2021 r.), karta
  drogowa i karta pracy sprzętu.
- **Druk i wysyłka:** zwykła drukarka albo przenośna drukarka Bluetooth,
  PDF, karty także jako plik Excel.
- **Ewidencja** ratowników (z terminami badań lekarskich), pojazdów
  i sprzętu oraz roczne statystyki wyjazdów.
- **Cała jednostka na kilku telefonach i tabletach:** druhowie dołączają
  kodem zaproszenia, administrator decyduje, kto ma dostęp i kto może
  poprawiać dane. Od wersji 1.10 dane jednostki synchronizuje serwer
  aplikacji (Firebase, Warszawa); wcześniejsze wersje — folder na Dysku
  Google jednostki.
- Działa też bez logowania i bez internetu — wtedy dane są tylko na
  telefonie.

## Technologie

Flutter (Dart ^3.11.4), Riverpod, Hive (dane na telefonie), go_router,
Firebase Authentication i Cloud Firestore (serwer jednostek).

| Katalog | Zawartość |
|---|---|
| `lib/` | kod aplikacji: `models`, `services`, `providers`, `screens`, `widgets`, `core` |
| `test/`, `integration_test/` | testy aplikacji |
| `firebase/` | zasady dostępu do Firestore (`firestore.rules`) i ich testy |
| `docs/` | strona aplikacji (GitHub Pages z `master`): polityka prywatności, umowa powierzenia, usuwanie danych |
| `store/` | teksty i odpowiedzi do formularzy Google Play |
| `prawne/` | RODO: rejestr czynności przetwarzania i procedury serwera |
| `BACKLOG.md` | lista zadań, decyzji i stan wydań |

## Uruchomienie

```sh
flutter pub get
flutter run
```

Dwa pliki są tylko lokalnie, poza repozytorium (`.gitignore`):

- `android/app/google-services.json` — konfiguracja Firebase, z konsoli
  Firebase projektu;
- `android/key.properties` i magazyn kluczy — podpisywanie wydań do
  Google Play.

### Wersja testowa obok wersji ze sklepu

```sh
flutter build apk --release --target-platform android-arm64 \
  --android-project-arg=testowa=true --dart-define=OSP_TEST=true
```

Powstaje aplikacja „OSP TEST” (`pl.osp.osp_app.test`), która instaluje się
obok „Raporty OSP” ze Sklepu Play i nie nadpisuje jej danych.

## Testy

```sh
flutter analyze
flutter test
```

Zasady Firestore testuje się na emulatorze Firebase (potrzebne Node.js
i Java 21):

```sh
cd firebase/test
npm install
npm test
```

## Autor

Dawid Mionskowski — kontakt: raporty.osp@gmail.com
