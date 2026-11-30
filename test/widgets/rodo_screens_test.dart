import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/models/dpa_consent.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/services/auth_service.dart';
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
    testWidgets('bez KRS, osoby i zaznaczenia nie przechodzi; po '
        'uzupełnieniu okno się zamyka', (tester) async {
      tallScreen(tester);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDpaDialog(context, 'OSP Kielno'),
            child: const Text('załóż'),
          ),
        ),
      ));
      await tester.tap(find.text('załóż'));
      await tester.pumpAndSettle();
      expect(find.text('Umowa powierzenia danych'), findsOneWidget);
      expect(find.text('OSP Kielno'), findsOneWidget);
      expect(find.text('Przeczytaj umowę'), findsOneWidget);

      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
      expect(find.text('Numer KRS ma do 10 cyfr'), findsOneWidget);
      expect(find.text('Zaznacz, żeby założyć jednostkę'), findsOneWidget);
      expect(find.text('Umowa powierzenia danych'), findsOneWidget,
          reason: 'okno zostaje');

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '123456');
      await tester.enterText(fields.at(1), 'Jan Prezes');
      await tester.enterText(fields.at(2), 'prezes');
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
      expect(find.text('Umowa powierzenia danych'), findsNothing);
    });

    testWidgets('akceptacja niesie dane do zapisu', (tester) async {
      tallScreen(tester);
      DpaConsent? consent;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async =>
                consent = await showDpaDialog(context, 'OSP Kielno'),
            child: const Text('załóż'),
          ),
        ),
      ));
      await tester.tap(find.text('załóż'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '0000 123 456');
      await tester.enterText(fields.at(1), ' Jan Prezes ');
      await tester.enterText(fields.at(2), 'naczelnik');
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();

      expect(consent?.unitName, 'OSP Kielno');
      expect(consent?.krs, '0000123456');
      expect(consent?.address, isNull);
      expect(consent?.personName, 'Jan Prezes');
      expect(consent?.personFunction, 'naczelnik');
    });

    testWidgets('jednostka bez KRS: zamiast numeru adres siedziby '
        '(fix/088)', (tester) async {
      tallScreen(tester);
      DpaConsent? consent;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async =>
                consent = await showDpaDialog(context, 'OSP Kielno'),
            child: const Text('załóż'),
          ),
        ),
      ));
      await tester.tap(find.text('załóż'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jednostka nie ma numeru KRS'));
      await tester.pumpAndSettle();
      expect(find.text('Numer KRS jednostki'), findsNothing);
      expect(find.text('Adres siedziby jednostki'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(1), 'Jan Prezes');
      await tester.enterText(fields.at(2), 'prezes');
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();
      expect(find.text('Wpisz, żeby zaakceptować umowę'), findsOneWidget,
          reason: 'bez KRS adres jest obowiązkowy');

      await tester.enterText(fields.at(0), ' ul. Szkolna 1, 84-208 Kielno ');
      await tester.tap(find.text('Akceptuję'));
      await tester.pumpAndSettle();

      expect(consent?.krs, isNull);
      expect(consent?.address, 'ul. Szkolna 1, 84-208 Kielno');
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
        const SettingsScreen(),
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
        GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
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

    Future<void> openDeleteAs(WidgetTester tester, SyncState state) async {
      tallScreen(tester);
      final auth = _MockAuth();
      when(() => auth.displayName).thenReturn('Dawid');
      final sync = fakeSync();
      when(() => sync.authService).thenReturn(auth);
      when(() => sync.isUnitOwner).thenReturn(false);
      await tester.pumpWidget(testApp(
        const SettingsScreen(),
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
