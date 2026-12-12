import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/core/constants/support_links.dart';
import 'package:osp_app/screens/info/info_screen.dart';
import 'package:osp_app/screens/onboarding/onboarding_screen.dart';

import 'helpers/test_app.dart';

/// Regulamin aplikacji (docs/095): strona w `docs/` i linki w aplikacji.
///
/// Art. 8 ustawy o świadczeniu usług drogą elektroniczną wymaga regulaminu
/// udostępnionego przed zawarciem umowy, z rodzajem usług, wymaganiami
/// technicznymi, zakazem treści bezprawnych, zasadami zawierania
/// i rozwiązywania umowy oraz trybem reklamacji.
void main() {
  final page = File('docs/regulamin.html').readAsStringSync();

  test('regulamin ma części wymagane przez art. 8 ustawy', () {
    for (final heading in [
      'Rodzaj i zakres usług',
      'Wymagania techniczne',
      'Zawarcie i rozwiązanie umowy',
      'Reklamacje',
    ]) {
      expect(page, contains(heading));
    }
    expect(page, contains('treści o charakterze bezprawnym'));
    expect(page, contains('art. 8 ustawy'));
  });

  test('regulamin odsyła do umowy powierzenia, polityki i usuwania danych',
      () {
    expect(page, contains('href="umowa-powierzenia.html"'));
    expect(page, contains('href="polityka-prywatnosci.html"'));
    expect(page, contains('href="usuwanie-danych.html"'));
    expect(page, contains('mailto:$kContactEmail'));
    expect(page, contains('Dawid Mionskowski'));
  });

  test('regulamin bez zewnętrznych skryptów i arkuszy stylów', () {
    expect(page, isNot(contains('<script')));
    expect(RegExp(r'<link[^>]+href="https?://').hasMatch(page), isFalse);
  });

  test('adres regulaminu w aplikacji wskazuje plik z folderu docs', () {
    expect(kTermsUrl, startsWith(kWebsiteUrl));
    expect(File('docs/${kTermsUrl.substring(kWebsiteUrl.length)}').existsSync(),
        isTrue);
  });

  testWidgets('„O aplikacji" ma przycisk regulaminu', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(testApp(const InfoScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Regulamin'));
    expect(find.text('Regulamin'), findsOneWidget);
    expect(find.text('Zasady korzystania z aplikacji'), findsOneWidget);
  });

  group('wprowadzenie', () {
    // Hive poza `testWidgets` — w jego udawanym czasie operacje na plikach
    // nigdy się nie kończą.
    late Directory dir;
    setUp(() async => dir = await setUpTestHive());
    tearDown(() => disposeTestHive(dir));

    testWidgets('logowanie przy zakładaniu jednostki pokazuje regulamin',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(testApp(const OnboardingScreen()));
      await tester.pumpAndSettle();

      final create = find.text('Utwórz nową jednostkę');
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();

      expect(find.text('Zaloguj się kontem Google'), findsOneWidget);
      expect(find.text('Korzystając z aplikacji, akceptujesz jej regulamin.'),
          findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Regulamin'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Polityka prywatności'),
          findsOneWidget);
    });
  });
}
