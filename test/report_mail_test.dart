import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/services/database_service.dart';
import 'package:osp_app/services/report_mail.dart';

import 'helpers/pdf_text.dart';

/// Raport z wyjazdu e-mailem do stanowiska kierowania (feature/108).
///
/// Dawid 18.12.2026: „Stanowisko Kierowania (PSK) — albo jakkolwiek to się
/// nazywa, bo może też być MSK. Druga rubryka: dodatkowi odbiorcy maili (jak
/// np. gmina) i tam, żeby dodawać je po przecinku. Tylko też z limitem
/// (np. 5)”.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  UnitConfig config({String psk = '', String extra = ''}) => UnitConfig(
        unitFullName: 'OSP Kielno',
        locality: 'Kielno',
        pskEmail: psk,
        extraEmails: extra,
      );

  final report = Report(
    id: 'r1',
    reportNumber: '12/2026',
    year: 2026,
    date: DateTime(2026, 12, 18),
    departureTime: DateTime(2026, 12, 18, 14, 5),
    returnTime: DateTime(2026, 12, 18, 15, 40),
    addressLocality: 'Kielno',
    addressStreet: 'Oliwska 12',
    addressDescription: '',
    threatCategory: 'Pożar',
    threatSubtype: 'budynek mieszkalny',
    crewAssignments: [
      CrewAssignment(
        vehicleId: 'v1',
        vehicleName: 'GBA 2.5/16',
        driverId: 'f1',
        commanderId: 'f2',
        crewMemberIds: ['f3'],
      ),
    ],
    operationCommanderId: 'f2',
    createdAt: DateTime(2026, 12, 18),
    updatedAt: DateTime(2026, 12, 18),
  );

  final firefighters = [
    Firefighter(id: 'f1', firstName: 'Jan', lastName: 'Kowalski', rank: ''),
    Firefighter(id: 'f2', firstName: 'Adam', lastName: 'Nowak', rank: ''),
    Firefighter(id: 'f3', firstName: 'Piotr', lastName: 'Wiśniewski', rank: ''),
  ];

  group('adresy z pola „po przecinku”', () {
    test('przecinek, średnik i odstęp rozdzielają; powtórzenia znikają', () {
      expect(ReportRecipients.split(' a@x.pl,b@y.pl ; c@z.pl  d@w.pl,'),
          ['a@x.pl', 'b@y.pl', 'c@z.pl', 'd@w.pl']);
      expect(ReportRecipients.normalize('a@x.pl,A@X.pl;b@y.pl'),
          'a@x.pl, b@y.pl');
      expect(ReportRecipients.normalize('  '), '');
    });

    test('błędny adres i więcej niż pięć — komunikat', () {
      expect(ReportRecipients.validateExtra(''), isNull);
      expect(ReportRecipients.validateExtra('gmina@kielno.pl, wojt@kielno.pl'),
          isNull);
      expect(ReportRecipients.validateExtra('gmina@kielno.pl, gmina'),
          'Niepoprawny adres: gmina');
      expect(
          ReportRecipients.validateExtra(
              List.generate(6, (i) => 'o$i@kielno.pl').join(', ')),
          'Najwyżej 5 adresów');
      expect(
          ReportRecipients.validateExtra(
              List.generate(5, (i) => 'o$i@kielno.pl').join(', ')),
          isNull);
    });

    test('adres stanowiska: jeden, poprawny albo pusty', () {
      expect(ReportRecipients.validatePsk(''), isNull);
      expect(ReportRecipients.validatePsk('skkp@psp.gda.pl'), isNull);
      expect(ReportRecipients.validatePsk('skkp@psp.gda.pl, inny@psp.pl'),
          isNotNull);
      expect(ReportRecipients.validatePsk('skkp'), isNotNull);
    });
  });

  group('odbiorcy', () {
    test('stanowisko kierowania głównym odbiorcą, reszta do wiadomości', () {
      final r = ReportRecipients.of(config(
          psk: 'skkp@psp.gda.pl',
          extra: 'gmina@kielno.pl, SKKP@psp.gda.pl'));
      expect(r.to, ['skkp@psp.gda.pl']);
      expect(r.cc, ['gmina@kielno.pl'], reason: 'bez dublowania stanowiska');
    });

    test('bez stanowiska — dodatkowi jako główni', () {
      final r = ReportRecipients.of(
          config(extra: 'gmina@kielno.pl, wojt@kielno.pl'));
      expect(r.to, ['gmina@kielno.pl', 'wojt@kielno.pl']);
      expect(r.cc, isEmpty);
    });

    test('bez adresów — brak odbiorców (zwykłe udostępnianie)', () {
      expect(ReportRecipients.of(config()).to, isEmpty);
    });
  });

  test('temat: wyjazd – jednostka – data – zagrożenie', () {
    expect(ReportMail.subject(report, config()),
        'Wyjazd 12/2026 – OSP Kielno – 18.12.2026 – Pożar');
  });

  test('treść: najważniejsze dane wyjazdu, szczegóły w PDF', () {
    final body = ReportMail.body(report, config(), firefighters);
    expect(body, contains('Wyjazd: 12/2026'));
    expect(body, contains('Jednostka: OSP Kielno'));
    expect(body, contains('Data: 18.12.2026, 14:05 – 15:40'));
    expect(body, contains('Miejsce: Kielno, Oliwska 12'));
    expect(body, contains('Zagrożenie: Pożar: budynek mieszkalny'));
    expect(body, contains('Pojazdy: GBA 2.5/16 (3 os.)'));
    expect(body, contains('Kierujący działaniem: Adam Nowak'));
    expect(body, endsWith('Wysłano z aplikacji Raporty OSP'));
    // Nazwiska załogi są w PDF — w treści e-maila tylko liczba.
    expect(body, isNot(contains('Wiśniewski')));
  });

  test('bez godziny powrotu i bez kierującego — bez pustych wierszy', () {
    final open = Report(
      id: 'r2',
      reportNumber: '13/2026',
      year: 2026,
      date: DateTime(2026, 12, 18),
      departureTime: DateTime(2026, 12, 18, 9, 0),
      addressLocality: 'Kielno',
      addressStreet: '',
      addressDescription: '',
      threatCategory: 'Miejscowe zagrożenie',
      createdAt: DateTime(2026, 12, 18),
      updatedAt: DateTime(2026, 12, 18),
    );
    final body = ReportMail.body(open, config(), firefighters);
    expect(body, contains('Data: 18.12.2026, 09:00, powrót nieznany'));
    expect(body, isNot(contains('Kierujący')));
    expect(body, isNot(contains('Pojazdy')));
  });

  test('do Androida idą odbiorcy, temat, treść i PDF z nazwą pliku',
      () async {
    const channel = MethodChannel('pl.osp.osp_app/email');
    MethodCall? sent;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      sent = call;
      return true;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    final ok = await ReportMail.send(
        report,
        // Dwa egzemplarze dotyczą druku — w e-mailu zawsze jeden.
        config(psk: 'skkp@psp.gda.pl', extra: 'gmina@kielno.pl')
          ..reportCopies = 2,
        firefighters,
        const []);

    expect(ok, isTrue);
    expect(sent!.method, 'compose');
    final args = sent!.arguments as Map;
    expect(args['to'], ['skkp@psp.gda.pl']);
    expect(args['cc'], ['gmina@kielno.pl']);
    expect(args['subject'], startsWith('Wyjazd 12/2026'));
    expect(args['body'], contains('Kierujący działaniem: Adam Nowak'));
    expect(args['fileName'], '12_2026_2026-12-18_1405_Kielno.pdf');
    final pdf = args['pdf'] as Uint8List;
    expect(ascii.decode(pdf.sublist(0, 4)), '%PDF');
    expect('POTWIERDZENIE'.allMatches(pdfPageTexts(pdf).join(' ')), hasLength(1));
  });

  test('brak programu pocztowego — false, bez wyjątku', () async {
    const channel = MethodChannel('pl.osp.osp_app/email');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => false);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    expect(
        await ReportMail.send(
            report, config(psk: 'skkp@psp.gda.pl'), firefighters, const []),
        isFalse);
  });

  test('adresy zapisują się w bazie telefonu; stara konfiguracja bez nich '
      'czyta się jako pusta', () async {
    final dir = await Directory.systemTemp.createTemp('osp_mail_cfg');
    addTearDown(() async {
      await Hive.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    Hive.init(dir.path);
    DatabaseService.registerAdapters();
    await DatabaseService.openBoxes();
    final db = DatabaseService();

    await db.saveConfig(UnitConfig(unitFullName: 'OSP Kielno'));
    expect(db.getConfig().pskEmail, '');
    expect(db.getConfig().extraEmails, '');

    await db.saveConfig(db.getConfig().copyWith(
        pskEmail: 'skkp@psp.gda.pl', extraEmails: 'gmina@kielno.pl'));
    await Hive.close();
    await DatabaseService.openBoxes();
    expect(db.getConfig().pskEmail, 'skkp@psp.gda.pl');
    expect(db.getConfig().extraEmails, 'gmina@kielno.pl');
    expect(db.getConfig().fullName, 'OSP Kielno');
  });
}
