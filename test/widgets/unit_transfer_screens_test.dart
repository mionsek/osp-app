import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/models/unit_member.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/screens/settings/unit_members_section.dart';
import 'package:osp_app/services/auth_service.dart';
import 'package:osp_app/widgets/unit_deletion_banner.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

class _MockAuth extends Mock implements AuthService {}

/// Przekazanie jednostki i usunięcie po 7 dniach na ekranach (feature/092).
void main() {
  late Directory tempDir;
  late FakeSyncService sync;

  setUpAll(() => registerFallbackValue(const UnitMember(email: '')));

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

  const founder = SyncState(
    status: SyncStatus.idle,
    userEmail: 'dawid@gmail.com',
    unitId: 'u1',
    unitInviteCode: 'ABC234',
    founderEmail: 'dawid@gmail.com',
  );
  final admin = founder.copyWith(
    userEmail: 'wojtek@gmail.com',
    adminEmails: ['wojtek@gmail.com'],
  );
  final member = founder.copyWith(userEmail: 'jan@gmail.com');

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pump(WidgetTester tester, Widget screen, SyncState state) async {
    tallScreen(tester);
    final auth = _MockAuth();
    when(() => auth.displayName).thenReturn('Dawid');
    sync = fakeSync();
    when(() => sync.authService).thenReturn(auth);
    when(() => sync.listMembers()).thenAnswer((_) async => const [
          UnitMember(
              email: 'dawid@gmail.com', uid: 'd', isOwner: true, name: 'Dawid'),
          UnitMember(email: 'wojtek@gmail.com', uid: 'w', name: 'Wojtek'),
          UnitMember(email: 'nowy@gmail.com'),
        ]);
    when(() => sync.transferUnit(any())).thenAnswer((_) async {});
    when(() => sync.scheduleUnitDeletion()).thenAnswer((_) async {});
    when(() => sync.cancelUnitDeletion()).thenAnswer((_) async {});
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

  Future<void> openMenuOf(WidgetTester tester, String name) async {
    await tester.tap(find.text('Pokaż członków'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(Card)).first,
      matching: find.byTooltip('Rola i dostęp'),
    ));
    await tester.pumpAndSettle();
  }

  const members =
      Scaffold(body: SingleChildScrollView(child: UnitMembersSection()));

  group('przekazanie jednostki', () {
    testWidgets('założyciel: „Przekaż jednostkę" przy członku, potwierdzenie '
        'kodem', (tester) async {
      await pump(tester, members, founder);
      await openMenuOf(tester, 'Wojtek');
      await tester.tap(find.text('Przekaż jednostkę'));
      await tester.pumpAndSettle();

      expect(find.text('Przekazać jednostkę?'), findsOneWidget);
      expect(find.textContaining('Wojtek zostanie założycielem'),
          findsOneWidget);
      final button = find.widgetWithText(ElevatedButton, 'Przekaż');
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'abc234');
      await tester.pump();
      await tester.tap(button);
      await tester.pumpAndSettle();
      verify(() => sync.transferUnit(any())).called(1);
    });

    testWidgets('administrator, który nie zakładał jednostki — bez tej '
        'opcji', (tester) async {
      await pump(tester, members, admin);
      await openMenuOf(tester, 'Dawid');
      expect(find.text('Przekaż jednostkę'), findsNothing);
    });

    testWidgets('zaproszony, który nie dołączył — bez tej opcji',
        (tester) async {
      await pump(tester, members, founder);
      await openMenuOf(tester, 'nowy@gmail.com');
      expect(find.text('Przekaż jednostkę'), findsNothing);
    });
  });

  group('usunięcie jednostki po 7 dniach', () {
    testWidgets('założyciel zleca w Ustawieniach, potwierdza kodem',
        (tester) async {
      await pump(tester, const UnitSettingsScreen(), founder);
      final open = find.widgetWithText(TextButton, 'Usuń jednostkę');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();

      expect(find.text('Usunąć jednostkę?'), findsOneWidget);
      expect(find.textContaining('każdy administrator może to anulować'),
          findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'ABC234');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Zleć usunięcie'));
      await tester.pumpAndSettle();
      verify(() => sync.scheduleUnitDeletion()).called(1);
    });

    testWidgets('administrator nie widzi „Usuń jednostkę"', (tester) async {
      await pump(tester, const UnitSettingsScreen(), admin);
      expect(find.widgetWithText(TextButton, 'Usuń jednostkę'), findsNothing);
    });

    final pending = DateTime.now().subtract(const Duration(days: 2));

    testWidgets('pasek z datą; administrator anuluje', (tester) async {
      await pump(
          tester,
          const Scaffold(body: UnitDeletionBanner()),
          admin.copyWith(
              unitDeleteRequestedAt: pending,
              unitDeleteRequestedBy: 'dawid@gmail.com'));

      expect(find.textContaining('Jednostka zostanie usunięta'),
          findsOneWidget);
      expect(find.textContaining('zlecił dawid@gmail.com'), findsOneWidget);
      await tester.tap(find.text('Anuluj usunięcie'));
      await tester.pumpAndSettle();
      verify(() => sync.cancelUnitDeletion()).called(1);
    });

    testWidgets('zwykły członek widzi datę, ale nie anuluje', (tester) async {
      await pump(
          tester,
          const Scaffold(body: UnitDeletionBanner()),
          member.copyWith(unitDeleteRequestedAt: pending));
      expect(find.textContaining('Jednostka zostanie usunięta'),
          findsOneWidget);
      expect(find.text('Anuluj usunięcie'), findsNothing);
    });

    testWidgets('bez zlecenia — nic', (tester) async {
      await pump(tester, const Scaffold(body: UnitDeletionBanner()), admin);
      expect(find.textContaining('zostanie usunięta'), findsNothing);
    });
  });

  testWidgets('„Usuń konto" u założyciela: jednostka przechodzi na '
      'następcę — bez przepisywania kodu', (tester) async {
    await pump(tester, const AccountSettingsScreen(), founder);
    when(() => sync.isUnitOwner).thenReturn(true);
    when(() => sync.accountDeletionHeir()).thenAnswer((_) async =>
        const UnitMember(email: 'wojtek@gmail.com', uid: 'w', name: 'Wojtek'));

    final open = find.widgetWithText(TextButton, 'Usuń konto');
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();

    expect(find.text('Usunąć konto?'), findsOneWidget);
    expect(find.textContaining('przejdzie na: Wojtek (członek)'),
        findsOneWidget);
    expect(
        tester
            .widget<ElevatedButton>(
                find.widgetWithText(ElevatedButton, 'Usuń konto'))
            .onPressed,
        isNotNull,
        reason: 'jednostka zostaje — kod niepotrzebny');
  });
}
