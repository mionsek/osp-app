import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/models/unit_config.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

/// Lista Ustawień (feature/107): kategorie z krótkim podsumowaniem, każda
/// na osobnej stronie. Wcześniej wszystko stało na jednym ekranie —
/// Dawid 18.12.2026: „ustawienia zrobiły się nieczytelne”.
void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await setUpTestHive();
    PackageInfo.setMockInitialValues(
      appName: 'Raporty OSP',
      packageName: 'pl.osp.osp_app',
      version: '1.10.1',
      buildNumber: '30',
      buildSignature: '',
    );
  });

  tearDown(() => disposeTestHive(tempDir));

  final adminInUnit = SyncState(
    status: SyncStatus.idle,
    userEmail: 'dawid@gmail.com',
    unitId: 'u1',
    unitInviteCode: 'ABC234',
    founderEmail: 'dawid@gmail.com',
    lastSyncTime: DateTime.now().subtract(const Duration(minutes: 5)),
  );

  const memberInUnit = SyncState(
    status: SyncStatus.idle,
    userEmail: 'jan@gmail.com',
    unitId: 'u1',
    unitInviteCode: 'ABC234',
    founderEmail: 'dawid@gmail.com',
  );

  Future<void> pumpList(WidgetTester tester, SyncState state,
      {UnitConfig? config}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    // Zapis do Hive na prawdziwym czasie — rozpoczęty w udawanym czasie
    // testu nigdy się nie kończy i blokuje zamknięcie bazy po teście.
    await tester.runAsync(() => DatabaseService().configBox.put(
        'main',
        config ??
            UnitConfig(unitFullName: 'OSP Kielno', onboardingCompleted: true)));
    final sync = fakeSync();
    when(() => sync.listMembers()).thenAnswer((_) async => const []);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(path: '/settings/unit', builder: (_, _) => const UnitSettingsScreen()),
      GoRoute(
          path: '/settings/members',
          builder: (_, _) => const MembersSettingsScreen()),
      GoRoute(
          path: '/settings/account',
          builder: (_, _) => const AccountSettingsScreen()),
      GoRoute(
          path: '/settings/printer',
          builder: (_, _) => const PrinterSettingsScreen()),
      GoRoute(path: '/info', builder: (_, _) => const Text('O APLIKACJI')),
    ]);
    await tester.pumpWidget(testRouterApp(
      router,
      sync: sync,
      overrides: [
        syncStateProvider.overrideWith(
            (ref) => FixedSyncState(ref.watch(syncServiceProvider), state)),
      ],
    ));
    await tester.pumpAndSettle();
  }

  Finder tile(String title) => find.widgetWithText(ListTile, title);

  testWidgets('administrator w jednostce: pięć kategorii z podsumowaniem',
      (tester) async {
    await pumpList(tester, adminInUnit,
        config: UnitConfig(
          unitFullName: 'OSP Kielno',
          onboardingCompleted: true,
          btPrinterMac: '00:11',
          btPrinterName: 'NETUM G5',
        ));

    expect(find.text('OSP Kielno · kod ABC234'), findsOneWidget);
    expect(tile('Członkowie jednostki'), findsOneWidget);
    expect(
        find.text('dawid@gmail.com\nOstatnia synchronizacja: 5 min temu'),
        findsOneWidget);
    expect(find.text('Liczba egzemplarzy, drukarka Bluetooth: NETUM G5'),
        findsOneWidget);
    expect(find.text('Wersja 1.10.1 · Administrator'), findsOneWidget);
    // Treść kategorii jest na podstronach, nie na liście.
    expect(find.text('Zapisz ustawienia'), findsNothing);
    expect(find.text('Wyloguj'), findsNothing);
  });

  testWidgets('członek: bez „Członków jednostki”', (tester) async {
    await pumpList(tester, memberInUnit);
    expect(tile('Jednostka'), findsOneWidget);
    expect(tile('Członkowie jednostki'), findsNothing);
    expect(find.text('Wersja 1.10.1 · Użytkownik'), findsOneWidget);
  });

  testWidgets('tryb offline: bez logowania i bez drukarki', (tester) async {
    await pumpList(tester, const SyncState());
    expect(find.text('OSP Kielno'), findsOneWidget);
    expect(find.text('Nie zalogowano'), findsOneWidget);
    expect(find.textContaining('drukarka Bluetooth: nie wybrano'),
        findsOneWidget);
    expect(tile('Członkowie jednostki'), findsNothing);
  });

  testWidgets('błąd synchronizacji widać już na liście', (tester) async {
    await pumpList(
        tester,
        adminInUnit.copyWith(
            status: SyncStatus.error, errorMessage: 'Brak internetu'));
    expect(find.text('dawid@gmail.com\nBłąd synchronizacji'), findsOneWidget);
  });

  testWidgets('każda kategoria otwiera swoją stronę', (tester) async {
    await pumpList(tester, adminInUnit);

    Future<void> open(String title) async {
      await tester.tap(tile(title));
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    await open('Jednostka');
    expect(find.widgetWithText(AppBar, 'Jednostka'), findsOneWidget);
    expect(find.text('Zapisz ustawienia'), findsOneWidget);
    expect(find.text('ABC234'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Usuń jednostkę'), findsOneWidget,
        reason: 'założyciel zleca usunięcie na stronie jednostki');
    await back();

    await open('Członkowie jednostki');
    expect(find.text('Zaproś do jednostki'), findsOneWidget);
    await back();

    await open('Konto Google i synchronizacja');
    expect(find.widgetWithText(AppBar, 'Konto Google'), findsOneWidget);
    expect(find.text('Wyloguj'), findsOneWidget);
    expect(find.text('Synchronizuj teraz'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Usuń konto'), findsOneWidget);
    expect(find.text('Usuń jednostkę'), findsNothing);
    await back();

    await open('Drukowanie');
    expect(find.text('Liczba egzemplarzy'), findsOneWidget);
    expect(find.text('Wybierz drukarkę'), findsOneWidget);
    await back();

    await open('O aplikacji');
    expect(find.text('O APLIKACJI'), findsOneWidget);
  });

  testWidgets('liczba egzemplarzy: wyjazd domyślnie 1, przekazanie 2; każde '
      'zmienia się osobno i zostaje w telefonie', (tester) async {
    await pumpList(tester, adminInUnit);
    await tester.tap(tile('Drukowanie'));
    await tester.pumpAndSettle();
    UnitConfig config() => ProviderScope.containerOf(
            tester.element(find.byType(PrinterSettingsScreen)))
        .read(unitConfigProvider);
    expect([config().reportCopies, config().handoverCopies], [1, 2]);

    final rows = find.byType(SegmentedButton<int>);
    await tester.runAsync(() async {
      await tester.tap(find.descendant(of: rows.first, matching: find.text('2')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect([config().reportCopies, config().handoverCopies], [2, 2]);

    await tester.runAsync(() async {
      await tester.tap(find.descendant(of: rows.last, matching: find.text('1')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect([config().reportCopies, config().handoverCopies], [2, 1]);
    final saved = DatabaseService();
    expect([saved.getConfig().reportCopies, saved.getConfig().handoverCopies],
        [2, 1]);
    expect(saved.unitConfigEditedAt, isNull,
        reason: 'ustawienie telefonu — nie idzie na serwer');
  });

  testWidgets('kilka wozów: domyślnie jedna karta, można wybrać osobne',
      (tester) async {
    await pumpList(tester, adminInUnit);
    await tester.tap(tile('Drukowanie'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Wszystkie wozy na jednej karcie'),
        findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Osobne karty'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('Każdy wóz ma swoją kartę'), findsOneWidget);
    final saved = DatabaseService();
    expect(saved.getConfig().separateCrewCards, isTrue);
    expect(saved.unitConfigEditedAt, isNull,
        reason: 'ustawienie telefonu — nie idzie na serwer');
  });

  testWidgets('strona członków bez uprawnień — tylko wyjaśnienie',
      (tester) async {
    await pumpList(tester, memberInUnit);
    GoRouter.of(tester.element(find.byType(SettingsScreen)))
        .push('/settings/members');
    await tester.pumpAndSettle();
    expect(find.text('Zaproś do jednostki'), findsNothing);
    expect(find.textContaining('zarządza administrator'), findsOneWidget);
  });
}
