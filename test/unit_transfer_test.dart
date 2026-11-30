import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/models/sync_state.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:osp_app/services/sync_service.dart';

import 'helpers/server_phones.dart';

/// Przekazanie jednostki i jej usunięcie po 7 dniach (feature/092, Dawid
/// 30.11.2026). Zasady serwera dla tych zapisów sprawdza
/// `firebase/test/rules.test.mjs` — tu logika telefonu na atrapie serwera.
void main() {
  late Directory root;
  late ServerPhones phones;

  setUpAll(DatabaseService.registerAdapters);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('osp_transfer');
    phones = ServerPhones(root);
    SyncService.appVersion = '2.0.1';
  });

  tearDown(() async {
    await Hive.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Dołącza [name] do jednostki z kodem [code] (zaprasza założyciel `a`).
  Future<void> join(String code, String name) async {
    final a = await phones.phone('a');
    await a.syncAll();
    await a.inviteMember('$name@gmail.com');
    final p = await phones.phone(name);
    expect(await p.joinUnit(code), isTrue);
  }

  UnitMember member(String name) => UnitMember(
      email: '$name@gmail.com', uid: name, joinedAt: DateTime(2026, 11, 30));

  group('przekazanie jednostki', () {
    test('członek zostaje założycielem, dotychczasowy — administratorem; '
        'wpis w rejestrze', () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      final a = await phones.phone('a');
      await a.syncAll();

      await a.transferUnit(member('b'));

      final unit = await phones.doc('units/$unitId');
      expect(unit?['ownerUid'], 'b');
      expect(unit?['ownerEmail'], 'b@gmail.com');
      expect(unit?['sharedOwner'], isFalse);
      expect((await phones.doc('units/$unitId/members/a'))?['role'], 'admin');
      expect((await phones.doc('units/$unitId/members/b'))?['role'], 'owner');
      final events = (await phones.docs(code, 'consents')).values
          .where((c) => c['type'] == 'transfer')
          .toList();
      expect(events.single['toEmail'], 'b@gmail.com');
      expect(events.single['email'], 'a@gmail.com');

      expect(a.isUnitOwner, isFalse);
      expect(a.state.isCurrentUserAdmin, isTrue);
      final b = await phones.phone('b');
      await b.syncAll();
      expect(b.isUnitOwner, isTrue);
    });

    test('na tablet (wspólne urządzenie) — założyciel staje się wspólnym '
        'kontem, a dawny założyciel zarządza jako administrator', () async {
      final code = await phones.unitWith('a', 'tablet');
      final unitId = await phones.unitIdOf(code);
      final a = await phones.phone('a');
      await a.listMembers();
      await a.setSharedDevice('tablet@gmail.com', true);

      await a.transferUnit(member('tablet'));

      expect((await phones.doc('units/$unitId'))?['sharedOwner'], isTrue);
      expect(a.state.sharedFounder, isTrue);
      expect(a.state.isCurrentUserAdmin, isTrue);
      final t = await phones.phone('tablet');
      await t.syncAll();
      expect(t.isUnitOwner, isTrue);
      expect(t.state.isSharedAccount, isTrue);
    });

    test('przekazuje tylko założyciel — i tylko komuś, kto dołączył',
        () async {
      final code = await phones.unitWith('a', 'b');
      final b = await phones.phone('b');
      await b.syncAll();
      await expectLater(b.transferUnit(member('a')), throwsStateError);

      final a = await phones.phone('a');
      await a.syncAll();
      await a.inviteMember('c@gmail.com');
      await expectLater(a.transferUnit(member('c')), throwsStateError,
          reason: 'zaproszony jeszcze nie dołączył');
      expect((await phones.doc('units/${await phones.unitIdOf(code)}'))?[
          'ownerEmail'], 'a@gmail.com');
    });
  });

  group('następca założyciela, który usuwa konto', () {
    test('kolejność: administrator, potem tablet, potem najdłużej obecny '
        'członek', () async {
      final code = await phones.unitWith('a', 'b'); // b — pierwszy członek
      await join(code, 'tablet');
      await join(code, 'c');
      var a = await phones.phone('a');
      await a.listMembers();
      await a.setSharedDevice('tablet@gmail.com', true);
      await a.grantAdmin('c@gmail.com');

      expect((await a.accountDeletionHeir())?.email, 'c@gmail.com',
          reason: 'administrator, choć dołączył ostatni');

      await a.revokeAdmin('c@gmail.com');
      a = await phones.phone('a');
      await a.syncAll();
      expect((await a.accountDeletionHeir())?.email, 'tablet@gmail.com');

      await a.setSharedDevice('tablet@gmail.com', false);
      expect((await a.accountDeletionHeir())?.email, 'b@gmail.com',
          reason: 'najdłużej w jednostce');
    });
  });

  group('usunięcie jednostki po 7 dniach', () {
    Future<void> requestedDaysAgo(String unitId, int days) =>
        phones.fs.doc('units/$unitId').update({
          'deleteRequestedAt': Timestamp.fromDate(
              DateTime.now().subtract(Duration(days: days))),
        });

    test('zleca założyciel — członkowie widzą datę; administrator anuluje',
        () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      final a = await phones.phone('a');
      await a.syncAll();
      await a.grantAdmin('b@gmail.com');

      await a.scheduleUnitDeletion();
      expect((await phones.doc('units/$unitId'))?['deleteRequestedBy'],
          'a@gmail.com');
      expect(
          (await phones.docs(code, 'consents'))
              .values
              .any((c) => c['type'] == 'deletionRequested'),
          isTrue,
          reason: 'w rejestrze — kto zdecydował o usunięciu danych');

      var b = await phones.phone('b');
      await b.syncAll();
      final at = b.state.unitDeleteAt!;
      expect(at.difference(DateTime.now()).inDays, inInclusiveRange(6, 7));

      await b.cancelUnitDeletion();
      expect(b.state.unitDeleteAt, isNull);
      expect(
          (await phones.doc('units/$unitId'))?.containsKey('deleteRequestedAt'),
          isFalse);

      // Po ponownym uruchomieniu — bez paska.
      b = await phones.phone('b');
      expect(b.state.unitDeleteAt, isNull);
    });

    test('data zostaje na telefonie po ponownym uruchomieniu — pasek także '
        'bez zasięgu', () async {
      final code = await phones.unitWith('a', 'b');
      final a = await phones.phone('a');
      await a.syncAll();
      await a.scheduleUnitDeletion();
      var b = await phones.phone('b');
      await b.syncAll();
      b = await phones.phone('b');
      expect(b.state.unitDeleteAt, isNotNull);
      expect(code, isNotEmpty);
    });

    test('po terminie usuwa pierwszy telefon, który się połączy; wszyscy '
        'widzą „jednostka usunięta", dane zostają na telefonach', () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      var a = await phones.phone('a');
      await a.syncAll();
      await a.scheduleUnitDeletion();
      var b = await phones.phone('b');
      await phones.db.addReport(Report(
        id: 'r-b',
        reportNumber: '0001/2026',
        year: 2026,
        date: DateTime(2026, 12, 1),
        departureTime: DateTime(2026, 12, 1, 10),
        addressLocality: 'Kielno',
        addressStreet: '',
        addressDescription: '',
        threatCategory: 'Pożar',
        createdBy: 'b@gmail.com',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      ));
      await b.syncAll();

      await requestedDaysAgo(unitId, 8);
      b = await phones.phone('b');
      await b.syncAll();

      expect(await phones.doc('units/$unitId'), isNull);
      expect(await phones.doc('inviteCodes/$code'), isNull);
      expect(await phones.doc('units/$unitId/members/a'), isNull);
      expect(b.state.status, SyncStatus.error);
      expect(b.state.errorMessage, contains('Jednostka została usunięta'));
      expect(phones.db.getReport('r-b'), isNotNull,
          reason: 'kopia na telefonie zostaje u jego właściciela');

      a = await phones.phone('a');
      await a.syncAll();
      expect(a.state.errorMessage, contains('Jednostka została usunięta'),
          reason: 'nie „odebrano dostęp"');
    });

    test('6 dni po zleceniu — jednostka jeszcze jest', () async {
      final code = await phones.unitWith('a', 'b');
      final unitId = await phones.unitIdOf(code);
      final a = await phones.phone('a');
      await a.syncAll();
      await a.scheduleUnitDeletion();
      await requestedDaysAgo(unitId, 6);

      final b = await phones.phone('b');
      await b.syncAll();
      expect(await phones.doc('units/$unitId'), isNotNull);
      expect(b.state.status, SyncStatus.idle);
    });

    test('zleca tylko założyciel', () async {
      await phones.unitWith('a', 'b');
      final b = await phones.phone('b');
      await b.syncAll();
      await expectLater(b.scheduleUnitDeletion(), throwsStateError);
    });
  });
}
