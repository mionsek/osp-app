import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/models/unit_config.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/screens/settings/settings_screen.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:osp_app/widgets/report_send.dart';

import '../helpers/test_app.dart';

/// Konfiguracja w pamięci — zapis do Hive w udawanym czasie testu nigdy by
/// się nie skończył.
class _MemoryConfig extends UnitConfigNotifier {
  _MemoryConfig(UnitConfig initial) : super(DatabaseService()) {
    state = initial;
  }

  @override
  Future<void> save(UnitConfig config) async => state = config;
}

/// „Wyślij” przy raporcie i adresy w Ustawieniach → Jednostka (feature/108).
void main() {
  group('„Wyślij” przy raporcie', () {
    late int emails;
    late int shares;
    late bool emailOpens;

    setUp(() {
      emails = 0;
      shares = 0;
      emailOpens = true;
    });

    Future<void> pump(WidgetTester tester, UnitConfig config) async {
      await tester.pumpWidget(testApp(Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => sendReport(
                context,
                config: config,
                email: () async {
                  emails++;
                  return emailOpens;
                },
                share: () async => shares++,
              ),
              child: const Text('Wyślij'),
            ),
          ),
        ),
      )));
      await tester.tap(find.text('Wyślij'));
      await tester.pumpAndSettle();
    }

    final withPsk = UnitConfig(
        pskEmail: 'skkp@psp.gda.pl',
        extraEmails: 'gmina@kielno.pl, wojt@kielno.pl');

    testWidgets('bez adresów jednostki — od razu udostępnianie, jak dotąd',
        (tester) async {
      await pump(tester, UnitConfig());
      expect(find.text('Wyślij raport'), findsNothing);
      expect(shares, 1);
      expect(emails, 0);
    });

    testWidgets('z adresami — wybór z odbiorcami; e-mail', (tester) async {
      await pump(tester, withPsk);
      expect(find.text('Wyślij raport'), findsOneWidget);
      expect(find.text('E-mail do stanowiska kierowania'), findsOneWidget);
      expect(
          find.text('Do: skkp@psp.gda.pl\nDW: gmina@kielno.pl, wojt@kielno.pl'),
          findsOneWidget);
      await tester.tap(find.text('E-mail do stanowiska kierowania'));
      await tester.pumpAndSettle();
      expect(emails, 1);
      expect(shares, 0);
    });

    testWidgets('„Udostępnij inaczej” — zwykłe udostępnianie',
        (tester) async {
      await pump(tester, withPsk);
      await tester.tap(find.text('Udostępnij inaczej'));
      await tester.pumpAndSettle();
      expect(shares, 1);
      expect(emails, 0);
    });

    testWidgets('bez programu pocztowego — komunikat i udostępnianie',
        (tester) async {
      emailOpens = false;
      await pump(tester, withPsk);
      await tester.tap(find.text('E-mail do stanowiska kierowania'));
      await tester.pumpAndSettle();
      expect(find.textContaining('nie ma programu pocztowego'), findsOneWidget);
      expect(shares, 1);
    });

    testWidgets('tylko dodatkowi odbiorcy — e-mail do nich', (tester) async {
      await pump(tester, UnitConfig(extraEmails: 'gmina@kielno.pl'));
      expect(find.text('E-mail do odbiorców jednostki'), findsOneWidget);
      expect(find.text('Do: gmina@kielno.pl'), findsOneWidget);
    });
  });

  group('Ustawienia → Jednostka: adresy do wysyłki', () {
    late Directory tempDir;

    setUp(() async => tempDir = await setUpTestHive());
    tearDown(() => disposeTestHive(tempDir));

    Future<ProviderContainerHolder> pumpUnit(
        WidgetTester tester, SyncState state, UnitConfig config) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        const UnitSettingsScreen(),
        overrides: [
          unitConfigProvider.overrideWith((ref) => _MemoryConfig(config)),
          syncStateProvider.overrideWith((ref) =>
              FixedSyncState(ref.watch(syncServiceProvider), state)),
        ],
      ));
      await tester.pumpAndSettle();
      return ProviderContainerHolder(tester);
    }

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Zapisz ustawienia'));
      await tester.tap(find.text('Zapisz ustawienia'));
      await tester.pumpAndSettle();
    }

    testWidgets('administrator wpisuje adresy; zapis bez powtórzeń',
        (tester) async {
      final holder = await pumpUnit(
          tester, const SyncState(), UnitConfig(unitFullName: 'OSP Kielno'));
      await tester.enterText(
          field('E-mail stanowiska kierowania (opcjonalnie)'),
          ' skkp@psp.gda.pl ');
      await tester.enterText(field('Dodatkowi odbiorcy (opcjonalnie)'),
          'gmina@kielno.pl;wojt@kielno.pl, gmina@kielno.pl');
      await save(tester);

      final config = holder.config;
      expect(config.pskEmail, 'skkp@psp.gda.pl');
      expect(config.extraEmails, 'gmina@kielno.pl, wojt@kielno.pl');
      expect(find.text('Ustawienia zapisane'), findsOneWidget);
    });

    testWidgets('błędny adres i szósty odbiorca — bez zapisu', (tester) async {
      final holder = await pumpUnit(
          tester, const SyncState(), UnitConfig(unitFullName: 'OSP Kielno'));
      await tester.enterText(
          field('E-mail stanowiska kierowania (opcjonalnie)'), 'skkp');
      await save(tester);
      expect(find.text('To nie wygląda na adres e-mail'), findsOneWidget);
      expect(holder.config.pskEmail, '');

      await tester.enterText(
          field('E-mail stanowiska kierowania (opcjonalnie)'), '');
      await tester.enterText(field('Dodatkowi odbiorcy (opcjonalnie)'),
          List.generate(6, (i) => 'o$i@kielno.pl').join(', '));
      await save(tester);
      expect(find.text('Najwyżej 5 adresów'), findsOneWidget);
      expect(holder.config.extraEmails, '');
    });

    testWidgets('członek widzi adresy, ale ich nie zmienia', (tester) async {
      await pumpUnit(
          tester,
          const SyncState(
            status: SyncStatus.idle,
            userEmail: 'jan@gmail.com',
            unitId: 'u1',
            unitInviteCode: 'ABC234',
            founderEmail: 'dawid@gmail.com',
          ),
          UnitConfig(
              unitFullName: 'OSP Kielno',
              pskEmail: 'skkp@psp.gda.pl',
              extraEmails: 'gmina@kielno.pl'));
      expect(find.text('Raport e-mailem: skkp@psp.gda.pl, gmina@kielno.pl'),
          findsOneWidget);
      expect(field('E-mail stanowiska kierowania (opcjonalnie)'),
          findsNothing);
    });
  });
}

/// Odczyt bieżącej konfiguracji z drzewa testu.
class ProviderContainerHolder {
  final WidgetTester tester;
  ProviderContainerHolder(this.tester);

  UnitConfig get config =>
      ProviderScope.containerOf(tester.element(find.byType(UnitSettingsScreen)))
          .read(unitConfigProvider);
}
