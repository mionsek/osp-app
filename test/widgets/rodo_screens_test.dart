import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/core/theme/osp_theme.dart';
import 'package:osp_app/models/dpa_consent.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/services/auth_service.dart';
import 'package:osp_app/services/sync_service.dart';
import 'package:osp_app/widgets/delete_account_dialog.dart';
import 'package:osp_app/widgets/dpa_dialog.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

class _MockAuth extends Mock implements AuthService {}

/// RODO na ekranach (docs/085): umowa powierzenia przed założeniem
/// jednostki i „Usuń konto" w Ustawieniach (wymóg Google Play).
void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await setUpTestHive();
    PackageInfo.setMockInitialValues(
      appName: 'Raporty OSP',
      packageName: 'pl.osp.osp_app',
      version: '2.0.1',
      buildNumber: '45',
      buildSignature: '',
    );
  });
  tearDown(() => disposeTestHive(tempDir));

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('umowa powierzenia', () {
    /// Okno umowy nad przyciskiem; [onConsent] dostaje wynik. Z motywem
    /// aplikacji — to motyw rozciągał „Akceptuję” na całą szerokość.
    Future<void> openDialog(WidgetTester tester,
        {String initialAddress = '',
        void Function(DpaConsent?)? onConsent}) async {
      tallScreen(tester);
      await tester.pumpWidget(MaterialApp(
        theme: OspTheme.lightTheme,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final consent = await showDpaDialog(context, 'OSP Kielno',
                  initialAddress: initialAddress);
              onConsent?.call(consent);
            },
            child: const Text('załóż'),
          ),
        ),
      ));
      await tester.tap(find.text('załóż'));
      await tester.pumpAndSettle();
    }

    Finder field(String key) => find.byKey(ValueKey(key));

    Future<void> accept(WidgetTester tester) async {
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
    }

    testWidgets('adres siedziby, KRS (nieobowiązkowy), imię i nazwisko — '
        'bez funkcji w jednostce (fix/096)', (tester) async {
      await openDialog(tester);
      expect(find.text('Umowa powierzenia danych'), findsOneWidget);
      expect(find.text('OSP Kielno'), findsOneWidget);
      expect(find.text('Przeczytaj umowę'), findsOneWidget);
      expect(find.text('Adres siedziby jednostki'), findsOneWidget);
      expect(find.text('Numer KRS (jeśli jednostka ma)'), findsOneWidget);
      expect(find.text('Imię i nazwisko'), findsOneWidget);
      expect(find.text('Funkcja w jednostce'), findsNothing);
      expect(find.text('Jednostka nie ma numeru KRS'), findsNothing,
          reason: 'KRS nieobowiązkowy — zaznaczenie niepotrzebne');
      expect(find.byType(TextFormField), findsNWidgets(3));
    });

    testWidgets('bez adresu, osoby i zaznaczenia nie przechodzi; po '
        'uzupełnieniu okno się zamyka', (tester) async {
      await openDialog(tester);
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
      expect(find.text('Wpisz, żeby zaakceptować umowę'), findsNWidgets(2),
          reason: 'adres i imię z nazwiskiem');
      expect(find.text('Numer KRS ma do 10 cyfr'), findsNothing,
          reason: 'pusty KRS jest w porządku');
      expect(find.text('Zaznacz, żeby założyć jednostkę'), findsOneWidget);
      expect(find.text('Umowa powierzenia danych'), findsOneWidget,
          reason: 'okno zostaje');

      await tester.enterText(field('address'), 'Kielno, Szkolna 1');
      await tester.enterText(field('person'), 'Jan Prezes');
      await accept(tester);
      expect(find.text('Umowa powierzenia danych'), findsNothing);
    });

    testWidgets('akceptacja niesie dane do zapisu', (tester) async {
      DpaConsent? consent;
      await openDialog(tester, onConsent: (c) => consent = c);
      await tester.enterText(field('address'), ' ul. Szkolna 1, 84-208 Kielno ');
      await tester.enterText(field('krs'), '0000 123 456');
      await tester.enterText(field('person'), ' Jan Prezes ');
      await accept(tester);

      expect(consent?.unitName, 'OSP Kielno');
      expect(consent?.address, 'ul. Szkolna 1, 84-208 Kielno');
      expect(consent?.krs, '0000123456');
      expect(consent?.personName, 'Jan Prezes');
    });

    testWidgets('KRS nieobowiązkowy, ale wpisany musi być numerem',
        (tester) async {
      DpaConsent? consent;
      await openDialog(tester, onConsent: (c) => consent = c);
      await tester.enterText(field('address'), 'Kielno, Szkolna 1');
      await tester.enterText(field('krs'), 'KRS 12');
      await tester.enterText(field('person'), 'Jan Prezes');
      await accept(tester);
      expect(find.text('Numer KRS ma do 10 cyfr'), findsOneWidget);
      expect(consent, isNull);

      await tester.enterText(field('krs'), '');
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
      expect(consent?.krs, isNull);
      expect(consent?.address, 'Kielno, Szkolna 1');
    });

    testWidgets('adres podpowiedziany z adresu remizy', (tester) async {
      DpaConsent? consent;
      await openDialog(tester,
          initialAddress: 'Kielno, Szkolna 1', onConsent: (c) => consent = c);
      expect(find.text('Kielno, Szkolna 1'), findsOneWidget);
      await tester.enterText(field('person'), 'Jan Prezes');
      await accept(tester);
      expect(consent?.address, 'Kielno, Szkolna 1');
    });

    testWidgets('pola oddzielone, nazwy zawsze nad polem, przyciski '
        'w jednym rzędzie (zrzuty Dawida z 6.12)', (tester) async {
      // Szeroki ekran: czcionka testowa ma litery-kwadraty, na telefonie
      // przyciski nie zmieściłyby się tylko przez nią. Stary błąd (przycisk
      // z motywu na całą szerokość) wychodzi przy każdej szerokości.
      await openDialog(tester, initialAddress: 'Kielno');

      for (final key in ['address', 'krs', 'person']) {
        final decorator = tester.widget<InputDecorator>(find.descendant(
            of: field(key), matching: find.byType(InputDecorator)));
        expect(decorator.decoration.floatingLabelBehavior,
            FloatingLabelBehavior.always,
            reason: '$key: nazwa nad polem także, gdy pole puste — tak jak '
                'przy podpowiedzianym adresie');
        expect(decorator.decoration.hintStyle?.color?.computeLuminance(),
            greaterThan(0.3),
            reason: '$key: jasna podpowiedź, nie do pomylenia z wpisanym');
      }
      final address = tester.getRect(field('address'));
      final krs = tester.getRect(field('krs'));
      final person = tester.getRect(field('person'));
      expect(krs.top - address.bottom, greaterThanOrEqualTo(16));
      expect(person.top - krs.bottom, greaterThanOrEqualTo(16));

      expect(tester.getCenter(find.text('Anuluj')).dy,
          closeTo(tester.getCenter(find.text('Akceptuję')).dy, 1),
          reason: '„Anuluj” i „Akceptuję” w jednym rzędzie — dwa rzędy '
              'zabierały miejsce polom');
    });
  });

  group('usunięcie konta', () {
    testWidgets('założyciel musi przepisać kod jednostki', (tester) async {
      tallScreen(tester);
      bool? confirmed;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async => confirmed = await confirmDeleteAccount(
                context,
                email: 'ospkielno@gmail.com',
                unitName: 'OSP Kielno',
                unitCode: 'ABC234',
                isOwner: true),
            child: const Text('usuń'),
          ),
        ),
      ));
      await tester.tap(find.text('usuń'));
      await tester.pumpAndSettle();

      expect(find.text('Usunąć konto i jednostkę?'), findsOneWidget);
      final button =
          find.widgetWithText(ElevatedButton, 'Usuń konto i jednostkę');
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'abc234');
      await tester.pump();
      expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    });

    testWidgets('wspólne urządzenie (tablet na koncie założyciela): '
        'wyjaśnienie zamiast usuwania', (tester) async {
      tallScreen(tester);
      final auth = _MockAuth();
      when(() => auth.displayName).thenReturn(null);
      final sync = fakeSync();
      when(() => sync.authService).thenReturn(auth);
      when(() => sync.isUnitOwner).thenReturn(true);

      await tester.pumpWidget(testApp(
        const AccountSettingsScreen(),
        sync: sync,
        overrides: [
          syncStateProvider.overrideWith((ref) => FixedSyncState(
              ref.watch(syncServiceProvider),
              const SyncState(
                status: SyncStatus.idle,
                userEmail: 'ospkielno@gmail.com',
                unitId: 'u1',
                unitInviteCode: 'ABC234',
                founderEmail: 'ospkielno@gmail.com',
                adminEmails: ['dawid@gmail.com'],
                sharedFounder: true,
              ))),
        ],
      ));
      await tester.pumpAndSettle();

      final open = find.widgetWithText(TextButton, 'Usuń konto');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();

      expect(find.text('Wspólne urządzenie'), findsOneWidget);
      expect(find.textContaining('usunęłoby całą jednostkę'), findsOneWidget);
      expect(find.text('Usunąć konto i jednostkę?'), findsNothing);
      await tester.tap(find.text('Rozumiem'));
      await tester.pumpAndSettle();
      verifyNever(() => sync.deleteAccount());
    });

    testWidgets('członek w Ustawieniach: potwierdzenie, wysłanie zmian, '
        'usunięcie i powrót do wprowadzenia', (tester) async {
      tallScreen(tester);
      final auth = _MockAuth();
      when(() => auth.displayName).thenReturn('Wojtek Kolega');
      final sync = fakeSync();
      when(() => sync.authService).thenReturn(auth);
      when(() => sync.isUnitOwner).thenReturn(false);
      when(() => sync.syncAll()).thenAnswer((_) async => 0);
      when(() => sync.deleteAccount()).thenAnswer((_) async {});

      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const AccountSettingsScreen()),
        GoRoute(
            path: '/onboarding',
            builder: (_, _) => const Scaffold(body: Text('wprowadzenie'))),
      ]);
      await tester.pumpWidget(testRouterApp(
        router,
        sync: sync,
        overrides: [
          syncStateProvider.overrideWith((ref) => FixedSyncState(
              ref.watch(syncServiceProvider),
              const SyncState(
                status: SyncStatus.idle,
                userEmail: 'wojtek@gmail.com',
                unitId: 'u1',
                unitInviteCode: 'ABC234',
                founderEmail: 'ospkielno@gmail.com',
              ))),
        ],
      ));
      await tester.pumpAndSettle();

      final open = find.widgetWithText(TextButton, 'Usuń konto');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.text('Usunąć konto?'), findsOneWidget);
      expect(find.textContaining('zostają w jednostce'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Usuń konto'));
      await tester.pumpAndSettle();

      verify(() => sync.syncAll()).called(1);
      verify(() => sync.deleteAccount()).called(1);
      expect(find.text('wprowadzenie'), findsOneWidget);
    });

    // fix/106: usunięcie konta obejmuje wszystkie jednostki konta.
    Future<FakeSyncService> openDeleteWithOthers(WidgetTester tester,
        Future<List<String>> Function() others) async {
      tallScreen(tester);
      final auth = _MockAuth();
      when(() => auth.displayName).thenReturn('Dawid');
      final sync = fakeSync();
      when(() => sync.authService).thenReturn(auth);
      when(() => sync.isUnitOwner).thenReturn(false);
      when(() => sync.accountDeletionOtherUnits()).thenAnswer((_) => others());
      await tester.pumpWidget(testApp(
        const AccountSettingsScreen(),
        sync: sync,
        overrides: [
          syncStateProvider.overrideWith((ref) => FixedSyncState(
              ref.watch(syncServiceProvider),
              const SyncState(
                status: SyncStatus.idle,
                userEmail: 'dawid@gmail.com',
                unitId: 'u1',
                unitInviteCode: 'ABC234',
                founderEmail: 'ospkielno@gmail.com',
              ))),
        ],
      ));
      await tester.pumpAndSettle();
      final open = find.widgetWithText(TextButton, 'Usuń konto');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      return sync;
    }

    testWidgets('okno wymienia pozostałe jednostki konta', (tester) async {
      await openDeleteWithOthers(tester, () async => ['OSP Druga', 'Testy']);
      expect(find.text('Usunąć konto?'), findsOneWidget);
      expect(
          find.textContaining('Konto należy też do: „OSP Druga”, „Testy”'),
          findsOneWidget);
    });

    testWidgets('bez innych jednostek — bez tego akapitu', (tester) async {
      await openDeleteWithOthers(tester, () async => []);
      expect(find.text('Usunąć konto?'), findsOneWidget);
      expect(find.textContaining('Konto należy też do'), findsNothing);
    });

    testWidgets('wspólne urządzenie w innej jednostce: wyjaśnienie zamiast '
        'okna, nic nie znika', (tester) async {
      final sync = await openDeleteWithOthers(tester,
          () async => throw const SharedDeviceDeletionException(
              unitName: 'OSP Druga'));
      expect(find.text('Usunąć konto?'), findsNothing);
      expect(find.textContaining('wspólnym urządzeniem jednostki „OSP Druga”'),
          findsOneWidget);
      verifyNever(() => sync.deleteAccount());
    });

    Future<void> openDeleteAs(WidgetTester tester, SyncState state) async {
      tallScreen(tester);
      final auth = _MockAuth();
      when(() => auth.displayName).thenReturn('Dawid');
      final sync = fakeSync();
      when(() => sync.authService).thenReturn(auth);
      when(() => sync.isUnitOwner).thenReturn(false);
      await tester.pumpWidget(testApp(
        const AccountSettingsScreen(),
        sync: sync,
        overrides: [
          syncStateProvider.overrideWith(
              (ref) => FixedSyncState(ref.watch(syncServiceProvider), state)),
        ],
      ));
      await tester.pumpAndSettle();
      final open = find.widgetWithText(TextButton, 'Usuń konto');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
    }

    const tabletUnit = SyncState(
      status: SyncStatus.idle,
      userEmail: 'dawid@gmail.com',
      unitId: 'u1',
      unitInviteCode: 'ABC234',
      founderEmail: 'ospkielno@gmail.com',
      sharedFounder: true,
      adminEmails: ['dawid@gmail.com'],
    );

    testWidgets('jedyny administrator na własnym koncie przy tablecie '
        'założyciela — ostrzeżenie, że uprawnienia wrócą na tablet '
        '(fix/091)', (tester) async {
      await openDeleteAs(tester, tabletUnit);
      expect(find.textContaining('Jesteś jedynym administratorem'),
          findsOneWidget);
    });

    testWidgets('drugi administrator na własnym koncie — bez ostrzeżenia',
        (tester) async {
      await openDeleteAs(
          tester,
          tabletUnit.copyWith(
              adminEmails: ['dawid@gmail.com', 'wojtek@gmail.com']));
      expect(find.text('Usunąć konto?'), findsOneWidget);
      expect(find.textContaining('Jesteś jedynym administratorem'),
          findsNothing);
    });
  });
}
