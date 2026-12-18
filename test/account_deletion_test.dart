import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:osp_app/services/sync_service.dart';

import 'helpers/server_phones.dart';

/// RODO (docs/085): umowa powierzenia przy zakładaniu jednostki i usuwanie
/// konta z aplikacji (wymóg Google Play, art. 17 RODO).
void main() {
  late Directory root;
  late ServerPhones phones;
  final db = DatabaseService();

  setUpAll(DatabaseService.registerAdapters);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('osp_rodo');
    phones = ServerPhones(root);
    SyncService.appVersion = '2.0.1';
  });

  tearDown(() async {
    await Hive.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  Report report(String id, String by) => Report(
        id: id,
        reportNumber: '0001/2026',
        year: 2026,
        date: DateTime(2026, 12, 1),
        departureTime: DateTime(2026, 12, 1, 10),
        addressLocality: 'Kielno',
        addressStreet: '',
        addressDescription: '',
        threatCategory: 'Pożar',
        createdBy: by,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );

  Future<List<Map<String, dynamic>>> consents(String code) async => [
        for (final d in (await phones.docs(code, 'consents')).values) d,
      ];

  group('umowa powierzenia', () {
    test('akceptacja trafia na serwer razem z jednostką', () async {
      final a = await phones.phone('a');
      final code = await phones.create(a, 'OSP Kielno');

      final list = await consents(code);
      expect(list, hasLength(1));
      final c = list.single;
      expect(c['type'], 'dpa');
      expect(c['version'], DpaConsent.version);
      expect(c['unitName'], 'OSP Kielno');
      expect(c['address'], 'Przykładowo, Remizowa 1');
      expect(c['krs'], '0000123456');
      expect(c['personName'], 'Jan Prezes');
      expect(c.containsKey('personFunction'), isFalse,
          reason: 'bez funkcji w jednostce (fix/096)');
      expect(c['uid'], 'a');
      expect(c['email'], 'a@gmail.com');
      expect(c['acceptedAt'], isA<Timestamp>());
      expect(c['appVersion'], '2.0.1');
    });

    test('bez KRS: na serwer idzie sam adres siedziby, bez pola KRS '
        '(fix/088, fix/096)', () async {
      final a = await phones.phone('a');
      await phones.db.saveConfig(
          phones.db.getConfig().copyWith(unitFullName: 'OSP Kielno'));
      final code = await a.createUnit('OSP Kielno',
          consent: const DpaConsent(
            unitName: 'OSP Kielno',
            address: 'ul. Szkolna 1, 84-208 Kielno',
            personName: 'Jan Prezes',
          ));

      final c = (await consents(code)).single;
      expect(c['address'], 'ul. Szkolna 1, 84-208 Kielno');
      expect(c.containsKey('krs'), isFalse,
          reason: 'pusty KRS nie udaje numeru');
    });

    test('numer KRS: same cyfry, uzupełnione zerami do 10', () {
      expect(DpaConsent.normalizeKrs('123456'), '0000123456');
      expect(DpaConsent.normalizeKrs(' 0000 123-456 '), '0000123456');
      expect(DpaConsent.normalizeKrs('0000123456'), '0000123456');
      expect(DpaConsent.normalizeKrs(''), isNull);
      expect(DpaConsent.normalizeKrs('0'), isNull);
      expect(DpaConsent.normalizeKrs('12345678901'), isNull);
      expect(DpaConsent.normalizeKrs('KRS 123'), isNull);
    });
  });

  group('usunięcie konta', () {
    test('członek: znika jego rekord i konto, wpisy zostają w jednostce, '
        'telefon wyczyszczony', () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      var b = await phones.phone('b');
      await db.addReport(report('r-b', 'b@gmail.com'));
      await b.syncAll();
      final auth = phones.auth;

      expect(b.isUnitOwner, isFalse);
      await b.deleteAccount();

      expect(auth.deletedAccounts, 1);
      expect(await phones.doc('units/$unitId/members/b'), isNull);
      expect(await phones.doc('units/$unitId/members/a'), isNotNull);
      expect(await phones.doc('units/$unitId/reports/r-b'), isNotNull,
          reason: 'wpis należy do jednostki');
      expect(b.state, isA<SyncState>());
      expect(b.state.unitId, isNull);
      expect(db.getReport('r-b'), isNull, reason: 'telefon wyczyszczony');

      // Po ponownym uruchomieniu telefon nie wraca do jednostki.
      b = await phones.phone('b');
      expect(b.state.unitId, isNull);
    });

    test('założyciel przy innych członkach: jednostka przechodzi na następcę '
        'i zostaje, z wpisami (feature/092)', () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      var b = await phones.phone('b');
      await db.addReport(report('r-b', 'b@gmail.com'));
      await b.syncAll();
      final a = await phones.phone('a');
      await a.syncAll();

      expect((await a.accountDeletionHeir())?.email, 'b@gmail.com');
      await a.deleteAccount();

      expect(phones.auth.deletedAccounts, 1);
      expect((await phones.doc('units/$unitId'))?['ownerEmail'], 'b@gmail.com');
      expect(await phones.doc('units/$unitId/members/a'), isNull);
      expect((await phones.doc('units/$unitId/members/b'))?['role'], 'owner');
      expect(await phones.doc('units/$unitId/reports/r-b'), isNotNull);
      expect(a.state.unitId, isNull);

      b = await phones.phone('b');
      await b.syncAll();
      expect(b.state.status, SyncStatus.idle);
      expect(b.isUnitOwner, isTrue);
    });

    test('założyciel sam w jednostce: z kontem znika cała jednostka; zostaje '
        'tylko rejestr akceptacji umowy', () async {
      var a = await phones.phone('a');
      final code = await phones.create(a);
      final unitId = await phones.unitIdOf(code);
      await db.addFirefighter(Firefighter(
          id: 'f1', firstName: 'Jan', lastName: 'Kowalski', rank: ''));
      await db.addReport(report('r-a', 'a@gmail.com'));
      await a.syncAll();
      // Zaproszony, który nie dołączył, nie jest następcą.
      await a.inviteMember('c@gmail.com');

      expect(a.isUnitOwner, isTrue);
      expect(await a.accountDeletionHeir(), isNull);
      await a.deleteAccount();

      expect(phones.auth.deletedAccounts, 1);
      expect(await phones.doc('units/$unitId'), isNull);
      expect(await phones.doc('inviteCodes/$code'), isNull);
      for (final c in [
        'members', 'invites', 'reports', 'handovers', 'trips',
        'equipmentWork', 'firefighters', 'vehicles', 'equipment',
        'threatTypes',
      ]) {
        expect(
            (await phones.fs.collection('units/$unitId/$c').get()).docs,
            isEmpty,
            reason: c);
      }
      // Rejestru akceptacji umowy aplikacja nie usuwa — prawdziwy serwer
      // zostawia podkolekcję po usunięciu jednostki, a zasady i tak nie
      // pozwalają jej usunąć (firebase/test). Atrapa usuwa podkolekcje razem
      // z dokumentem, więc tu tego nie sprawdzimy.
      expect(phones.mentions('Kowalski'), isFalse);
      expect(a.state.unitId, isNull);

      a = await phones.phone('a');
      expect(a.state.unitId, isNull);
    });

    // Dawid, 29.11.2026: „co, jak założyciel nie ma już uprawnień
    // administratora, bo jest kontem wspólnym?". Tablet trzyma każdy, a kod
    // jednostki widać w jego Ustawieniach.
    test('wspólne konto założyciela (tablet) nie usunie konta ani '
        'jednostki', () async {
      final code = await phones.unitWith('ospkielno', 'dawid');
      final unitId = await phones.unitIdOf(code);
      final tablet = await phones.phone('ospkielno');
      await tablet.syncAll();
      await tablet.grantAdmin('dawid@gmail.com');
      await tablet.setSharedFounder(true);
      expect(tablet.state.isSharedAccount, isTrue);
      expect(tablet.isUnitOwner, isTrue);

      await expectLater(tablet.deleteAccount(),
          throwsA(isA<SharedDeviceDeletionException>()));
      expect(phones.auth.deletedAccounts, 0);
      expect(await phones.doc('units/$unitId'), isNotNull);
      expect(tablet.state.unitId, unitId);
    });

    test('wspólne urządzenie spoza założycieli też nie — dostęp odbiera '
        'administrator', () async {
      final code = await phones.unitWith('a', 'tablet');
      final unitId = await phones.unitIdOf(code);
      final a = await phones.phone('a');
      await a.listMembers();
      await a.setSharedDevice('tablet@gmail.com', true);
      final t = await phones.phone('tablet');
      await t.syncAll();
      expect(t.state.isSharedAccount, isTrue);

      await expectLater(
          t.deleteAccount(), throwsA(isA<SharedDeviceDeletionException>()));
      expect(await phones.doc('units/$unitId/members/tablet'), isNotNull);
    });

    test('po wyłączeniu wspólnego urządzenia założyciel usuwa konto — '
        'jednostka przechodzi na administratora (feature/092)', () async {
      final code = await phones.unitWith('ospkielno', 'dawid');
      final unitId = await phones.unitIdOf(code);
      var tablet = await phones.phone('ospkielno');
      await tablet.syncAll();
      await tablet.grantAdmin('dawid@gmail.com');
      await tablet.setSharedFounder(true);
      final d = await phones.phone('dawid');
      await d.syncAll();
      await d.setSharedFounder(false);

      tablet = await phones.phone('ospkielno');
      await tablet.syncAll();
      expect(tablet.state.isSharedAccount, isFalse);
      await tablet.deleteAccount();
      expect((await phones.doc('units/$unitId'))?['ownerEmail'],
          'dawid@gmail.com');
      expect(await phones.doc('units/$unitId/members/ospkielno'), isNull);
    });

    // Serwer 12.12.2026: „Testy” założone kontem Dawida w nowej aplikacji,
    // a to samo konto usunięte z OSP TEST połączonego z „OSP w Kielnie” —
    // „Testy” zostały bez nikogo (BACKLOG, chore/100).
    test('konto założyło drugą jednostkę na innym urządzeniu: usunięcie konta '
        'usuwa też tamtą', () async {
      final kielno = await phones.unitWith('ospkielno', 'dawid',
          unitName: 'OSP Druga');
      final kielnoId = await phones.unitIdOf(kielno);
      // Drugie urządzenie, to samo konto (uid „dawid”) — zakłada „Testy”.
      final nowa = await phones.phone('nowa', account: 'dawid@gmail.com');
      final testy = await phones.create(nowa, 'Testy');
      final testyId = await phones.unitIdOf(testy);

      // Telefon połączony z „OSP Druga” usuwa konto.
      final telefon = await phones.phone('dawid');
      expect(telefon.state.unitId, kielnoId);
      await telefon.deleteAccount();

      expect(phones.auth.deletedAccounts, 1);
      expect(await phones.doc('units/$kielnoId/members/dawid'), isNull);
      expect(await phones.doc('units/$kielnoId'), isNotNull);
      expect(await phones.doc('units/$testyId'), isNull,
          reason: 'jednostka założona tym samym kontem nie może zostać bez '
              'nikogo');
      expect(await phones.doc('inviteCodes/$testy'), isNull);
    });

    // fix/106 — pozostałe przypadki jednostek spoza telefonu.
    test('założyciel innej jednostki z członkami: tamta przechodzi na '
        'następcę', () async {
      final druga = await phones.unitWith('dawid', 'jan',
          unitName: 'OSP Druga');
      final drugaId = await phones.unitIdOf(druga);
      // Telefon „dawid-tel”: to samo konto, połączone z inną jednostką.
      final kielno = await phones.unitWith('ospkielno', 'x');
      final k = await phones.phone('ospkielno');
      await k.inviteMember('dawid@gmail.com');
      final tel = await phones.phone('dawid-tel',
          account: 'dawid@gmail.com', uid: 'dawid');
      expect(await tel.joinUnit(kielno), isTrue);
      expect(await tel.accountDeletionOtherUnits(), ['OSP Druga'],
          reason: 'okno „Usuń konto” wymienia pozostałe jednostki');

      await tel.deleteAccount();

      expect(phones.auth.deletedAccounts, 1);
      expect((await phones.doc('units/$drugaId'))?['ownerEmail'],
          'jan@gmail.com');
      expect((await phones.doc('units/$drugaId/members/jan'))?['role'],
          'owner');
      expect(await phones.doc('units/$drugaId/members/dawid'), isNull);
      final kielnoId = await phones.unitIdOf(kielno);
      expect(await phones.doc('units/$kielnoId/members/dawid'), isNull);
      expect(await phones.doc('units/$kielnoId'), isNotNull);
    });

    test('członek innej jednostki: tam też znika jego rekord', () async {
      final druga = await phones.unitWith('jan', 'dawid',
          unitName: 'OSP Druga');
      final drugaId = await phones.unitIdOf(druga);
      // Ten sam człowiek, nowy telefon niepołączony z żadną jednostką.
      final nowy = await phones.phone('dawid-nowy',
          account: 'dawid@gmail.com', uid: 'dawid');
      expect(nowy.state.unitId, isNull);

      await nowy.deleteAccount();

      expect(phones.auth.deletedAccounts, 1);
      expect(await phones.doc('units/$drugaId/members/dawid'), isNull);
      expect(await phones.doc('units/$drugaId/members/jan'), isNotNull);
    });

    test('wspólne urządzenie innej jednostki: nic nie znika, komunikat '
        'z nazwą tamtej jednostki', () async {
      final druga = await phones.unitWith('jan', 'ospkielno',
          unitName: 'OSP Druga');
      final drugaId = await phones.unitIdOf(druga);
      final jan = await phones.phone('jan');
      await jan.listMembers();
      await jan.setSharedDevice('ospkielno@gmail.com', true);
      // To samo konto zakłada drugą jednostkę na telefonie.
      final tel = await phones.phone('tel',
          account: 'ospkielno@gmail.com', uid: 'ospkielno');
      final testy = await phones.create(tel, 'Testy');
      final testyId = await phones.unitIdOf(testy);

      await expectLater(tel.accountDeletionOtherUnits(),
          throwsA(isA<SharedDeviceDeletionException>()),
          reason: 'jeszcze przed oknem potwierdzenia');
      await expectLater(
          tel.deleteAccount(),
          throwsA(isA<SharedDeviceDeletionException>()
              .having((e) => e.unitName, 'unitName', 'OSP Druga')
              .having((e) => '$e', 'komunikat', contains('„OSP Druga”'))));
      expect(phones.auth.deletedAccounts, 0);
      expect(await phones.doc('units/$testyId'), isNotNull);
      expect(await phones.doc('units/$drugaId/members/ospkielno'), isNotNull);
      expect(tel.state.unitId, testyId);
    });

    test('bez jednostki — samo konto', () async {
      final solo = await phones.phone('solo');
      await db.addReport(report('r1', ''));
      await solo.deleteAccount();
      expect(phones.auth.deletedAccounts, 1);
      expect(solo.state.userEmail, isNull);
    });
  });
}
