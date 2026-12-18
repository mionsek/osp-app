import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/services/auth_service.dart';
import 'package:osp_app/models/dpa_consent.dart';
import 'package:osp_app/models/unit_member.dart';
import 'package:osp_app/services/sync_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

class _MockAuth extends Mock implements AuthService {}

/// Sekcja konta Google w Ustawieniach.
///
/// Zgłoszenie z testów 1.7.1: „niby jest »zalogowano«, ale nie ma żadnych
/// informacji o koncie i nie da się wylogować ani przełączyć konta". Ekran
/// znał tylko dwa stany — w jednostce i poza nią — więc zalogowany bez
/// jednostki wyglądał tak samo jak niezalogowany.
void main() {
  late Directory tempDir;
  late FakeSyncService sync;
  late SyncState lastState;

  setUpAll(() {
    registerFallbackValue(const UnitCandidate(unitId: '', unitName: ''));
    registerFallbackValue(
        const DpaConsent(unitName: '', address: '', personName: ''));
  });

  setUp(() async {
    tempDir = await setUpTestHive();
    PackageInfo.setMockInitialValues(
      appName: 'Raporty OSP',
      packageName: 'pl.osp.osp_app',
      version: '1.7.2',
      buildNumber: '15',
      buildSignature: '',
    );
  });

  tearDown(() => disposeTestHive(tempDir));

  const founderInUnit = SyncState(
    status: SyncStatus.idle,
    userEmail: 'ospkielno@gmail.com',
    unitId: 'folder',
    unitInviteCode: 'ABC234',
    founderEmail: 'ospkielno@gmail.com',
  );

  Future<void> pumpSettings(WidgetTester tester, SyncState state,
      {Widget screen = const AccountSettingsScreen()}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _MockAuth();
    when(() => auth.displayName).thenReturn('Dawid Mionskowski');
    sync = fakeSync();
    when(() => sync.authService).thenReturn(auth);
    lastState = state;

    await tester.pumpWidget(testApp(
      screen,
      sync: sync,
      overrides: [
        syncStateProvider.overrideWith(
            (ref) => FixedSyncState(ref.watch(syncServiceProvider), state)),
      ],
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('niezalogowany widzi logowanie, a nie konto', (tester) async {
    await pumpSettings(tester, const SyncState());

    expect(find.text('Zaloguj się kontem Google'), findsOneWidget);
    expect(find.text('Zalogowano jako'), findsNothing);
    expect(find.text('Wyloguj'), findsNothing);
    // Regulamin przed zalogowaniem (docs/095).
    expect(find.text('Korzystając z aplikacji, akceptujesz jej regulamin.'),
        findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Regulamin'), findsOneWidget);
  });

  group('tryb offline: usunięcie danych z telefonu', () {
    // Dawid 18.12.2026: „nie ma opcji wylogowania/usunięcia testowej
    // jednostki (w trybie offline)”.
    Future<void> pumpOffline(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      sync = fakeSync();
      when(() => sync.wipeLocalUnitData()).thenAnswer((_) async {});
      await tester.pumpWidget(testRouterApp(
        GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => const AccountSettingsScreen()),
          GoRoute(
              path: '/onboarding',
              builder: (_, _) => const Text('Ekran powitalny')),
        ]),
        sync: sync,
        overrides: [
          syncStateProvider.overrideWith((ref) =>
              FixedSyncState(ref.watch(syncServiceProvider), const SyncState())),
        ],
      ));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Usuń dane z telefonu'));
      await tester.tap(find.text('Usuń dane z telefonu'));
      await tester.pumpAndSettle();
    }

    testWidgets('po potwierdzeniu dane znikają i wraca ekran powitalny',
        (tester) async {
      await pumpOffline(tester);
      expect(find.text('Usunąć dane z telefonu?'), findsOneWidget);
      await tester.tap(find.text('Usuń dane'));
      await tester.pumpAndSettle();
      verify(() => sync.wipeLocalUnitData()).called(1);
      expect(find.text('Ekran powitalny'), findsOneWidget);
    });

    testWidgets('„Anuluj” niczego nie usuwa', (tester) async {
      await pumpOffline(tester);
      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();
      verifyNever(() => sync.wipeLocalUnitData());
      expect(find.text('Ekran powitalny'), findsNothing);
    });

    testWidgets('zalogowany albo w jednostce — bez tego przycisku',
        (tester) async {
      await pumpSettings(tester, const SyncState(userEmail: 'dawid@gmail.com'));
      expect(find.text('Usuń dane z telefonu'), findsNothing);
      await pumpSettings(tester, founderInUnit);
      expect(find.text('Usuń dane z telefonu'), findsNothing);
    });
  });

  testWidgets(
      'zalogowany bez jednostki widzi konto, zmianę konta, wylogowanie '
      'i dołączenie kodem', (tester) async {
    await pumpSettings(tester, const SyncState(userEmail: 'dawid@gmail.com'));

    expect(find.text('Zalogowano jako'), findsOneWidget);
    expect(find.text('dawid@gmail.com'), findsOneWidget);
    expect(find.text('Dawid Mionskowski'), findsOneWidget);
    expect(find.text('Zmień konto'), findsOneWidget);
    expect(find.text('Wyloguj'), findsOneWidget);
    expect(find.text('Dołącz do jednostki kodem'), findsOneWidget);
    expect(find.text('Utwórz jednostkę'), findsOneWidget);
    expect(find.text('Zaloguj się kontem Google'), findsNothing);
  });

  // Przejścia z konta jednostki na swoje już nie ma (Dawid, 27.11.2026):
  // tablet loguje się kontem jednostki, telefon swoim.
  testWidgets('założyciel widzi konto i kod, bez przechodzenia na inne '
      'konto', (tester) async {
    await pumpSettings(tester, founderInUnit);

    expect(find.text('ospkielno@gmail.com'), findsOneWidget);
    expect(find.text('Przełącz na swoje konto'), findsNothing);
    expect(find.textContaining('Jednostka jest założona'), findsNothing);
    expect(find.text('Dołącz do jednostki kodem'), findsNothing);

    // Kod zaproszenia jest na stronie „Jednostka” (feature/107).
    await pumpSettings(tester, founderInUnit,
        screen: const UnitSettingsScreen());
    expect(find.text('ABC234'), findsOneWidget);
  });

  testWidgets('członek jednostki nie dostaje propozycji przejścia',
      (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'jan@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
      ),
    );

    expect(find.text('jan@gmail.com'), findsOneWidget);
    expect(find.text('Przełącz na swoje konto'), findsNothing);
  });

  // Wspólne konto jednostki (feature/058) — np. tablet w samochodzie.
  testWidgets('wspólne konto jednostki: bez przejścia na „swoje", które '
      'nadałoby uprawnienia administratora, i bez zarządzania jednostką',
      (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'ospkielno@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
        adminEmails: ['dawid@gmail.com'],
        sharedFounder: true,
      ),
    );

    expect(find.text('Przełącz na swoje konto'), findsNothing);
    expect(find.textContaining('To wspólne konto jednostki'), findsOneWidget);
    // Rola i brak „Członków jednostki” — na liście Ustawień (feature/107).
    await pumpSettings(tester, lastState, screen: const SettingsScreen());
    expect(find.text('Wersja 1.7.2 · Wspólne konto jednostki'), findsOneWidget);
    expect(find.text('Członkowie jednostki'), findsNothing);
  });

  testWidgets('administrator na własnym koncie robi z konta założyciela '
      'wspólne urządzenie w menu przy nim', (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'dawid@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
        adminEmails: ['dawid@gmail.com'],
      ),
      screen: const MembersSettingsScreen(),
    );
    when(() => sync.listMembers()).thenAnswer((_) async => const [
          UnitMember(email: 'ospkielno@gmail.com', uid: 'a', isOwner: true),
          UnitMember(
              email: 'dawid@gmail.com', uid: 'd', name: 'Dawid Mionskowski'),
        ]);
    when(() => sync.setSharedDevice(any(), any())).thenAnswer((_) async {});

    await tester.ensureVisible(find.text('Pokaż członków'));
    await tester.tap(find.text('Pokaż członków'));
    await tester.pumpAndSettle();
    final founderMenu = find.descendant(
      of: find.ancestor(
          of: find.text('ospkielno@gmail.com').last,
          matching: find.byType(Card)).first,
      matching: find.byTooltip('Rola i dostęp'),
    );
    await tester.ensureVisible(founderMenu);
    await tester.tap(founderMenu);
    await tester.pumpAndSettle();
    // Założyciela nie da się pozbawić administratora ani usunąć — w menu
    // tylko wspólne urządzenie.
    expect(find.byWidgetPredicate((w) => w is CheckedPopupMenuItem),
        findsOneWidget);
    expect(find.text('Odbierz dostęp'), findsNothing);
    await tester.tap(find.text('Wspólne urządzenie (tablet)'));
    await tester.pumpAndSettle();
    expect(find.text('Wspólne urządzenie jednostki?'), findsOneWidget);

    await tester.tap(find.text('Włącz'));
    await tester.pumpAndSettle();
    verify(() => sync.setSharedDevice('ospkielno@gmail.com', true)).called(1);
  });

  testWidgets('wspólne urządzenie, które nie zakładało jednostki, też pyta, '
      'kto wpisuje, i nie zarządza jednostką', (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'ospkielno@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'dawid@gmail.com',
        sharedEmails: ['ospkielno@gmail.com'],
      ),
    );

    expect(find.textContaining('To wspólne konto jednostki'), findsOneWidget);
    // Rola i brak „Członków jednostki” — na liście Ustawień (feature/107).
    await pumpSettings(tester, lastState, screen: const SettingsScreen());
    expect(find.text('Wersja 1.7.2 · Wspólne konto jednostki'), findsOneWidget);
    expect(find.text('Członkowie jednostki'), findsNothing);
  });

  /// Okno samouczka „Tablet w samochodzie" — jego treść jest w jednym
  /// miejscu, więc wystarczy sprawdzić, że się otwiera.
  Future<void> expectGuideFrom(WidgetTester tester, String button) async {
    await tester.ensureVisible(find.text(button));
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(find.text('Tablet w samochodzie'), findsOneWidget);
    expect(find.text('Zaloguj tablet'), findsOneWidget);
    expect(find.text('Wpisuj z tabletu'), findsOneWidget);
    await tester.tap(find.text('Rozumiem'));
    await tester.pumpAndSettle();
    expect(find.text('Zaloguj tablet'), findsNothing);
  }

  testWidgets('samouczek tabletu u administratora przy członkach jednostki',
      (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'dawid@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
        adminEmails: ['dawid@gmail.com'],
      ),
      screen: const MembersSettingsScreen(),
    );
    await expectGuideFrom(tester, 'Tablet w samochodzie — krok po kroku');
  });

  testWidgets('samouczek tabletu na samym wspólnym koncie', (tester) async {
    await pumpSettings(
      tester,
      const SyncState(
        status: SyncStatus.idle,
        userEmail: 'ospkielno@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
        adminEmails: ['dawid@gmail.com'],
        sharedFounder: true,
      ),
    );
    await expectGuideFrom(tester, 'Jak to działa?');
  });

  /// Otwiera okno dołączania i wysyła w nim kod.
  Future<void> submitCode(WidgetTester tester, String code) async {
    await tester.ensureVisible(find.text('Dołącz do jednostki kodem'));
    await tester.tap(find.text('Dołącz do jednostki kodem'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(TextField)),
      code,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Dołącz').last);
    // Nie pumpAndSettle: pod oknem potwierdzenia kręci się wskaźnik okna
    // dołączania, więc ekran nigdy się nie „uspokaja".
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets(
      'przed dołączeniem widać, kto zaprosił, a rezygnacja niczego nie '
      'zmienia', (tester) async {
    await pumpSettings(tester, const SyncState(userEmail: 'jan@gmail.com'));
    when(() => sync.lookupUnit(any())).thenAnswer((_) async => const UnitFound(
          UnitCandidate(
            unitId: 'wabik',
            unitName: 'OSP Kielno',
            ownerEmail: 'obcy@gmail.com',
            ownerName: 'Jan Obcy',
          ),
        ));

    await submitCode(tester, 'ABC234');

    expect(find.text('Dołączyć do tej jednostki?'), findsOneWidget);
    expect(find.text('Zaproszenie od'), findsOneWidget);
    expect(find.text('Jan Obcy'), findsOneWidget);
    expect(find.text('obcy@gmail.com'), findsOneWidget);
    expect(find.text('OSP Kielno'), findsOneWidget);

    await tester.tap(find.text('Anuluj').last);
    await tester.pumpAndSettle();
    expect(find.text('Dołączyć do tej jednostki?'), findsNothing);
    verifyNever(() => sync.joinFoundUnit(any(), any()));
  });

  testWidgets(
      'ręczna synchronizacja kończy się zielonym potwierdzeniem z liczbą '
      'zmian', (tester) async {
    await pumpSettings(tester, founderInUnit);
    when(() => sync.syncAll()).thenAnswer((_) async => 0);
    when(() => sync.state).thenReturn(SyncState(
      status: SyncStatus.idle,
      userEmail: 'ospkielno@gmail.com',
      unitId: 'folder',
      unitInviteCode: 'ABC234',
      founderEmail: 'ospkielno@gmail.com',
      lastSyncTime: DateTime.now(),
      lastSyncSent: 2,
      lastSyncReceived: 1,
    ));

    await tester.ensureVisible(find.text('Synchronizuj teraz'));
    await tester.tap(find.text('Synchronizuj teraz'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Zsynchronizowano: wysłano 2 zmiany, pobrano 1 zmianę.'),
        findsOneWidget);
  });

  testWidgets('błąd synchronizacji pokazuje godzinę i zrozumiały komunikat',
      (tester) async {
    final now = DateTime.now();
    await pumpSettings(
      tester,
      SyncState(
        status: SyncStatus.error,
        userEmail: 'ospkielno@gmail.com',
        unitId: 'folder',
        unitInviteCode: 'ABC234',
        founderEmail: 'ospkielno@gmail.com',
        errorMessage: 'Połączenie z internetem zostało przerwane.',
        errorTime: DateTime(now.year, now.month, now.day, 13, 34),
      ),
    );

    expect(
        find.text('Synchronizacja nie powiodła się o 13:34: Połączenie '
            'z internetem zostało przerwane.'),
        findsOneWidget);
  });

  testWidgets('jednostka na serwerze — bez przycisku folderu na Dysku '
      '(feature/081)', (tester) async {
    await pumpSettings(tester, founderInUnit);
    expect(find.textContaining('folder'), findsNothing);
    expect(find.textContaining('Dysk'), findsNothing);
  });

  testWidgets(
      'wylogowanie z usunięciem danych najpierw synchronizuje, a gdy się nie '
      'uda — ostrzega, zanim cokolwiek usunie', (tester) async {
    await pumpSettings(tester, founderInUnit);
    when(() => sync.syncAll()).thenAnswer((_) async => 0);
    when(() => sync.state).thenReturn(SyncState(
      status: SyncStatus.error,
      userEmail: 'ospkielno@gmail.com',
      unitId: 'folder',
      errorMessage: 'Połączenie z internetem zostało przerwane.',
      errorTime: DateTime.now(),
    ));

    await tester.ensureVisible(find.text('Wyloguj'));
    await tester.tap(find.text('Wyloguj'));
    await tester.pumpAndSettle();
    expect(find.text('Wyloguj i usuń dane'), findsOneWidget);

    await tester.tap(find.text('Wyloguj i usuń dane'));
    await tester.pumpAndSettle();

    verify(() => sync.syncAll()).called(1);
    expect(find.text('Nie wysłano zmian'), findsOneWidget);

    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    verifyNever(() => sync.wipeLocalUnitData());
  });

  testWidgets(
      'zakładanie jednostki, gdy konto już do jakiejś należy — propozycja '
      'dołączenia zamiast kolejnej', (tester) async {
    await pumpSettings(
        tester, const SyncState(userEmail: 'ospkielno@gmail.com'));
    when(() => sync.ownUnits()).thenAnswer((_) async => [
          UnitCandidate(
            unitId: 'stara',
            unitName: 'Ochotnicza Straż Pożarna w Kielnie',
            ownerEmail: 'ospkielno@gmail.com',
            inviteCode: 'URZEAZ',
            createdAt: DateTime(2026, 10, 27),
          ),
        ]);

    await tester.ensureVisible(find.text('Utwórz jednostkę'));
    await tester.tap(find.text('Utwórz jednostkę'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Utwórz'));
    await tester.pumpAndSettle();

    expect(find.text('Na tym koncie jest już jednostka'), findsOneWidget);
    expect(find.text('kod URZEAZ · założona 27.10.2026'), findsOneWidget);
    expect(find.text('Dołącz'), findsOneWidget);

    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    verifyNever(
        () => sync.createUnit(any(), consent: any(named: 'consent')));
  });

  testWidgets(
      '„Dołącz do jednostki kodem", gdy konto już do jednostki należy — '
      'dołączenie bez kodu (fix/091)', (tester) async {
    await pumpSettings(tester, const SyncState(userEmail: 'jan@gmail.com'));
    when(() => sync.ownUnits()).thenAnswer((_) async => [
          UnitCandidate(
            unitId: 'kielno',
            unitName: 'OSP Kielno',
            ownerEmail: 'ospkielno@gmail.com',
            inviteCode: 'URZEAZ',
            createdAt: DateTime(2026, 10, 27),
          ),
        ]);
    when(() => sync.joinFoundUnit(any(), any())).thenAnswer((_) async {});

    // Po dołączeniu idzie zapis do Hive. Ciąg dalszy po każdym `await`
    // biegnie w strefie, w której zaczęło się dołączanie — więc oba
    // stuknięcia na prawdziwym czasie, inaczej zapis nigdy się nie kończy
    // i blokuje następne testy.
    await tester.ensureVisible(find.text('Dołącz do jednostki kodem'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Dołącz do jednostki kodem'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('Na tym koncie jest już jednostka'), findsOneWidget);
    expect(find.textContaining('dołącz bez wpisywania kodu'), findsOneWidget);
    expect(find.text('Wpiszę kod'), findsOneWidget);
    expect(find.text('Utwórz nową'), findsNothing);

    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(ElevatedButton, 'Dołącz'));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle();
    verify(() => sync.joinFoundUnit(any(), 'URZEAZ')).called(1);
    expect(find.text('Na tym koncie jest już jednostka'), findsNothing);
  });

  testWidgets('„Wpiszę kod" — zwykłe okno z kodem (fix/091)', (tester) async {
    await pumpSettings(tester, const SyncState(userEmail: 'jan@gmail.com'));
    when(() => sync.ownUnits()).thenAnswer((_) async => [
          const UnitCandidate(
              unitId: 'kielno', unitName: 'OSP Kielno', inviteCode: 'URZEAZ'),
        ]);

    await tester.ensureVisible(find.text('Dołącz do jednostki kodem'));
    await tester.tap(find.text('Dołącz do jednostki kodem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wpiszę kod'));
    await tester.pumpAndSettle();

    expect(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextField)),
        findsOneWidget);
    verifyNever(() => sync.joinFoundUnit(any(), any()));
  });

  testWidgets('wylogowanie przypomina kod potrzebny do powrotu',
      (tester) async {
    await pumpSettings(tester, founderInUnit);

    await tester.ensureVisible(find.text('Wyloguj'));
    await tester.tap(find.text('Wyloguj'));
    await tester.pumpAndSettle();

    expect(find.textContaining('dołącz kodem ABC234'), findsOneWidget);

    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    expect(find.textContaining('dołącz kodem ABC234'), findsNothing);
  });
}
