import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:osp_app/services/error_log.dart';

import 'helpers/server_phones.dart';
import 'helpers/test_app.dart';

/// Dziennik błędów do „Zgłoś problem" (fix/087).
void main() {
  group('zapis', () {
    late Directory dir;

    setUp(() async => dir = await setUpTestHive());
    tearDown(() => disposeTestHive(dir));

    test('wpis: czas, źródło, komunikat w jednej linii i miejsce w kodzie',
        () async {
      await ErrorLog.record(
          'Ekran',
          StateError('zły\nstan'),
          StackTrace.fromString('#0 Widget.build (package:flutter/x.dart:1:1)\n'
              '#1 _Form.save (package:osp_app/screens/form.dart:42:7)'));
      final e = ErrorLog.entries().single;
      expect(e, contains('Ekran'));
      expect(e, contains('Bad state: zły stan'));
      expect(e, contains('package:osp_app/screens/form.dart:42:7'),
          reason: 'pierwsza ramka z kodu aplikacji, nie z Fluttera');
      expect(e, isNot(contains('\n')));
    });

    test('pamięta ostatnie 30, długie komunikaty skraca', () async {
      for (var i = 0; i < 35; i++) {
        await ErrorLog.record('Test', 'błąd $i');
      }
      final list = ErrorLog.entries();
      expect(list, hasLength(ErrorLog.kept));
      expect(list.first, contains('błąd 5'));
      expect(list.last, contains('błąd 34'));

      await ErrorLog.record('Test', 'x' * 1000);
      expect(ErrorLog.entries().last.length, lessThan(500));
    });

    test('do e-maila: najnowsze pierwsze, najwyżej 10', () async {
      for (var i = 0; i < 12; i++) {
        await ErrorLog.record('Test', 'błąd $i');
      }
      final lines = ErrorLog.forReport().split('\n');
      expect(lines, hasLength(10));
      expect(lines.first, contains('błąd 11'));
    });

    test('pusty dziennik — pusty tekst; „usuń dane" czyści dziennik',
        () async {
      expect(ErrorLog.forReport(), isEmpty);
      await ErrorLog.record('Synchronizacja', 'Konto jan@gmail.com …');
      await DatabaseService().wipeUnitData();
      expect(ErrorLog.entries(), isEmpty,
          reason: 'komunikaty mogą zawierać adres konta');
    });
  });

  test('błąd synchronizacji trafia do dziennika', () async {
    final root = await Directory.systemTemp.createTemp('osp_error_log');
    addTearDown(() async {
      await Hive.close();
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    DatabaseService.registerAdapters();
    final phones = ServerPhones(root);
    final a = await phones.phone('a');
    await phones.create(a);
    phones.auth.failRefresh =
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

    await a.syncAll();

    expect(ErrorLog.entries().last,
        allOf(contains('Synchronizacja'), contains('unavailable')));
  });
}
