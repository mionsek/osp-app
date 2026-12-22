import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/core/constants/constants.dart';
import 'package:osp_app/core/constants/support_links.dart';
import 'package:osp_app/models/dpa_consent.dart';
import 'package:osp_app/screens/info/info_screen.dart';

import 'helpers/test_app.dart';

/// Strona aplikacji i polityka prywatności (docs/061, GitHub Pages z `docs/`).
///
/// Polityka opisuje, co aplikacja robi z danymi — test pilnuje, żeby jej
/// twierdzenia nie rozjechały się z kodem, a sama strona nie wysyłała nic
/// do innych firm.
void main() {
  String read(String path) => File(path).readAsStringSync();

  final pages = {
    'index': read('docs/index.html'),
    'pl': read('docs/polityka-prywatnosci.html'),
    'en': read('docs/privacy-policy.html'),
    'usuwanie': read('docs/usuwanie-danych.html'),
    'umowa': read('docs/umowa-powierzenia.html'),
  };

  test('strona główna prowadzi do obu wersji polityki', () {
    expect(pages['index'], contains('href="polityka-prywatnosci.html"'));
    expect(pages['index'], contains('href="privacy-policy.html"'));
    expect(pages['index'], contains('href="regulamin.html"'),
        reason: 'regulamin (docs/095) — publikowany razem z tą stroną');
  });

  test('bez zewnętrznych skryptów, czcionek i arkuszy stylów', () {
    for (final MapEntry(:key, :value) in pages.entries) {
      expect(value, isNot(contains('<script')), reason: key);
      expect(RegExp(r'<link[^>]+href="https?://').hasMatch(value), isFalse,
          reason: key);
    }
    expect(read('docs/style.css'), isNot(contains('@import')));
    expect(File('docs/.nojekyll').existsSync(), isTrue,
        reason: 'GitHub Pages bez przetwarzania przez Jekylla');
  });

  // Zasady danych z API Google i „Limited Use" dotyczą zakresu Dysku z wersji
  // do 1.9 — polityka opisuje ją, dopóki ta wersja jest w Sklepie (punkt 10).
  test('wymagane przez Google: zasady danych z API i ograniczone użycie', () {
    for (final key in ['pl', 'en']) {
      expect(pages[key],
          contains('developers.google.com/terms/api-services-user-data-policy'),
          reason: key);
      expect(pages[key], contains('Limited Use'), reason: key);
      expect(pages[key], contains('myaccount.google.com/permissions'),
          reason: key);
    }
  });

  test('polityka zgadza się z kodem: kopia zapasowa Androida wyłączona', () {
    final manifest = read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:allowBackup="false"'),
        reason: 'polityka obiecuje brak kopii zapasowej Androida');
  });

  // RODO w wersji 1.10 (docs/085): serwer, role, umowa powierzenia, usuwanie
  // konta — strona mówi to samo, co robi aplikacja.
  test('polityka 1.10: serwer w Warszawie, jednostka administratorem, autor '
      'podmiotem przetwarzającym, umowa i usuwanie konta', () {
    for (final key in ['pl', 'en']) {
      expect(pages[key], contains('europe-central2'), reason: key);
      expect(pages[key], contains('Firebase Authentication'), reason: key);
      expect(pages[key], contains('href="umowa-powierzenia.html"'), reason: key);
      expect(pages[key], contains('Usuń konto'), reason: key);
    }
    expect(pages['pl'], contains('podmiotem przetwarzającym'));
    expect(pages['pl'], contains('(art. 9 RODO)'),
        reason: 'termin badań to dana o zdrowiu');
    expect(pages['en'], contains('(Art. 9 GDPR)'));
    expect(pages['pl'], contains('Prezesa Urzędu Ochrony Danych Osobowych'));
    expect(pages['en'], contains('processor'));
    expect(read('firebase/firestore.rules'),
        contains('email_verified == true'),
        reason: 'umowa obiecuje konta z potwierdzonym adresem e-mail');
  });

  test('umowa powierzenia: wersja jak w aplikacji, elementy z art. 28 '
      'ust. 3 RODO, link w aplikacji i na stronach', () {
    final umowa = pages['umowa']!;
    expect(umowa, contains('Wersja ${DpaConsent.version}'),
        reason: 'aplikacja zapisuje akceptację tej wersji');
    expect(kDpaUrl, endsWith('/umowa-powierzenia.html'));
    for (final part in [
      'Przedmiot, charakter i cel przetwarzania',
      'Rodzaj danych i kategorie osób',
      'Czas trwania',
      'udokumentowane polecenie',
      'tajemnicy',
      'art. 32 RODO',
      'Dalsze podmioty przetwarzające',
      'naruszeniu ochrony danych',
      'usuwa dane jednostki',
      'audyt',
      'Google Ireland Limited',
      'europe-central2',
    ]) {
      expect(umowa, contains(part), reason: part);
    }
    expect(pages['index'], contains('href="umowa-powierzenia.html"'));
    expect(umowa, contains('mailto:raporty.osp@gmail.com'));
  });

  test('usuwanie konta: w aplikacji i bez niej, jak robi to aplikacja '
      '(wymóg Google Play)', () {
    final page = pages['usuwanie']!;
    expect(page,
        contains('Ustawienia → Konto Google i synchronizacja → Usuń konto'));
    expect(page, contains('Usunięcie konta bez aplikacji'));
    expect(page, contains('Delete account'));
    expect(page, contains('Wspólne urządzenie jednostki'),
        reason: 'tablet nie usuwa konta (SharedDeviceDeletionException)');
    final lib = [
      read('lib/screens/settings/settings_screen.dart'),
      read('lib/widgets/delete_account_dialog.dart'),
    ].join();
    expect(lib, contains("Text('Usuń konto')"));
    // Ścieżka ze strony to kafelek listy Ustawień (feature/107).
    expect(read('lib/screens/settings/settings_screen.dart'),
        contains("title: 'Konto Google i synchronizacja'"));
    expect(read('lib/widgets/delete_account_dialog.dart'),
        contains('wpisz kod jednostki'),
        reason: 'założyciel usuwa jednostkę dopiero po przepisaniu kodu');
  });

  test('kontakt: adres aplikacji, nie prywatny adres autora (chore/063)', () {
    expect(kContactEmail, 'raporty.osp@gmail.com');
    // Prywatny adres to e-mail z nazwiskiem — samo imię i nazwisko w podpisie
    // jest w porządku (fix/079).
    final privateEmail =
        RegExp(r'[\w.]*mionskowski[\w.]*@', caseSensitive: false);
    for (final MapEntry(:key, :value) in pages.entries) {
      expect(value, contains('mailto:$kContactEmail'), reason: key);
      expect(privateEmail.hasMatch(value), isFalse, reason: key);
    }
    final lib = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync());
    expect(lib.where(privateEmail.hasMatch), isEmpty);
  });

  test('podpis autora wszędzie ten sam — imię i nazwisko (fix/079)', () {
    expect(kAuthorName, 'Dawid Mionskowski');
    expect(pages['index'], contains('autor: $kAuthorName'));
    expect(pages['pl'], contains('($kAuthorName)'));
    expect(pages['en'], contains('($kAuthorName)'));
    expect(pages['usuwanie'], contains('autor: $kAuthorName'));
    for (final MapEntry(:key, :value) in pages.entries) {
      // „mionsek" tylko w adresach (GitHub), nie jako podpis.
      expect(value.replaceAll('github.com/mionsek', '')
          .replaceAll('mionsek.github.io', ''),
          isNot(contains('mionsek')),
          reason: key);
    }
    for (final path in [
      'lib/screens/home/home_screen.dart',
      'lib/screens/info/info_screen.dart',
    ]) {
      final code = read(path);
      expect(code, contains('kAuthorName'), reason: path);
      expect(code, isNot(contains("'mionsek'")), reason: path);
    }
  });

  test('usuwanie konta i danych: link dla Play, kroki zgodne z aplikacją '
      '(chore/064)', () {
    final page = pages['usuwanie']!;
    expect(pages['index'], contains('href="usuwanie-danych.html"'));
    expect(pages['pl'], contains('href="usuwanie-danych.html"'));
    expect(pages['en'], contains('href="usuwanie-danych.html#english"'));
    expect(page, contains('id="english"'));
    // Play wymaga nazwy aplikacji i kroków na stronie.
    expect(page, contains('Raporty OSP'));
    expect(page, contains('myaccount.google.com/permissions'));
    expect(page, contains('OSP_App_'));

    // Strona prowadzi do przycisków, które muszą istnieć w aplikacji.
    final settings = read('lib/screens/settings/settings_screen.dart');
    expect(settings, contains("Text('Wyloguj')"));
    expect(settings, contains("Text('Wyloguj i usuń dane')"));
    final lib = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join();
    for (final label in ['Członkowie jednostki', 'Odbierz dostęp']) {
      expect(page, contains(label), reason: label);
      expect(lib, contains("'$label'"), reason: label);
    }
  });

  test('polityka wymienia adresy do wysyłki raportu, które jednostka '
      'trzyma na serwerze (feature/108)', () {
    expect(read('lib/services/sync_service.dart'), contains("'pskEmail'"));
    expect(pages['pl'], contains('stanowisko kierowania'));
    expect(pages['pl'], contains('do pięciu'));
    expect(pages['en'], contains('dispatch centre'));
  });

  test('polityka opisuje notatkę członka tak, jak zapisuje ją kod '
      '(feature/080)', () {
    final sync = read('lib/services/sync_service.dart');
    // Kod zapisuje w rekordzie członka te pola — polityka wymienia te same.
    for (final field in ["'email'", "'joinedAt'", "'lastSyncAt'", "'appVersion'"]) {
      expect(sync, contains(field), reason: field);
    }
    expect(pages['pl'], contains('Członkowie jednostki</strong>'));
    expect(pages['pl'], contains('wersja aplikacji'));
    expect(pages['pl'], isNot(contains('wyłącznie to, co wpisze użytkownik')),
        reason: 'notatka zapisuje się sama, nie jest wpisywana');
    expect(pages['en'], contains('Unit members</strong>'));
    expect(pages['usuwanie'], contains('rekord członka'));
    expect(read('store/sklep-play.md'), contains('Interakcje z aplikacją'),
        reason: 'deklaracja w Play musi się zgadzać z aplikacją');
  });

  test('umowa w polityce: adres siedziby, KRS nieobowiązkowy, bez funkcji '
      '(fix/096)', () {
    for (final key in ['pl', 'usuwanie']) {
      expect(pages[key], contains('jeśli go podano'), reason: key);
      expect(pages[key], isNot(contains('KRS albo adres')), reason: key);
    }
    expect(pages['pl'], isNot(contains('funkcja osoby')));
    expect(pages['en'], contains('KRS register number, if given'));
    expect(pages['en'], isNot(contains('name and role of')));
  });

  test('bieżące wydanie w Play: paczka z numerem z pubspec, teksty w limicie '
      '500 znaków, „Usuń konto” pod nową ścieżką Ustawień (chore/109)', () {
    final version = RegExp(r'^version: (\S+)\+(\d+)', multiLine: true)
        .firstMatch(read('pubspec.yaml'))!;
    final store = read('store/sklep-play.md');
    String sectionOf(String name) {
      final start = store.indexOf('### Wersja $name (');
      expect(start, greaterThan(0), reason: name);
      return store.substring(
          start, store.indexOf(RegExp(r'^#{2,3} ', multiLine: true), start + 4));
    }

    final section = sectionOf(version[1]!);
    expect(section,
        contains('Raporty-OSP-${version[1]}-${version[2]}.aab'),
        reason: 'notatki opisują paczkę o numerze z pubspec.yaml');

    List<String> blocksOf(String text) =>
        RegExp(r'```\r?\n([\s\S]*?)\r?\n```')
            .allMatches(text)
            .map((m) => m[1]!)
            .toList();
    final notes = blocksOf(section)
        .first
        .replaceAll(RegExp(r'</?pl-PL>'), '')
        .trim();
    expect(notes.length, lessThanOrEqualTo(500), reason: 'limit Play');
    expect(notes, isNotEmpty);
    // Tekst dla recenzenta nie zmienił się od 1.10.1.
    final reviewer = blocksOf(sectionOf('1.10.1'))[1].trim();
    expect(reviewer.length, lessThanOrEqualTo(500), reason: 'limit Play');
    expect(reviewer,
        contains('Settings -> "Konto Google i synchronizacja" -> "Usuń konto"'));
    expect(read('lib/screens/settings/settings_screen.dart'),
        contains("title: 'Konto Google i synchronizacja'"),
        reason: 'recenzent szuka tej pozycji w Ustawieniach');
  });

  test('strona główna prowadzi do Sklepu Play — ten sam adres co przycisk '
      '„Zaktualizuj” w aplikacji (chore/101)', () {
    expect(pages['index'], contains('href="$kPlayStoreUrl"'));
    expect(pages['index'], isNot(contains('przygotowuje się do publikacji')));
  });

  test('adres polityki w aplikacji wskazuje plik z folderu docs', () {
    expect(kPrivacyPolicyUrl, startsWith('https://'));
    expect(kPrivacyPolicyUrl, endsWith('/polityka-prywatnosci.html'));
  });

  testWidgets('„O aplikacji" ma przycisk polityki prywatności',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(testApp(const InfoScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Polityka prywatności'));
    expect(find.text('Polityka prywatności'), findsOneWidget);
    expect(find.text('Jakie dane są w aplikacji i gdzie'), findsOneWidget);
    expect(find.text('Dawid Mionskowski'), findsOneWidget,
        reason: 'podpis autora jak na ekranie głównym i stronie (fix/079)');
  });
}
