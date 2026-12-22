import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/services/a5_forms.dart';
import 'package:osp_app/services/handover_pdf.dart';
import 'package:osp_app/services/report_pdf.dart';

import 'helpers/pdf_text.dart';

/// Potwierdzenie udziału i przekazanie mienia: wozy na jednej karcie albo na
/// osobnych, liczba egzemplarzy i to, że na wydruku jest wszystko (Dawid,
/// 22.12.2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const signature = '(imię, nazwisko i stopień kierującego działaniem ratowniczym)';
  const footnote = 'podwyższonej gotowości operacyjnej)';

  final people = [
    for (var i = 0; i < 60; i++)
      Firefighter(
          id: 'f$i', firstName: 'Krzysztof', lastName: 'Kowalewski-$i', rank: 'dh'),
  ];
  final vehicles = [
    Vehicle(id: 'v0', name: 'Mercedes', seats: 6, operationalNumber: '559[G]46'),
    Vehicle(id: 'v1', name: 'MAN', seats: 6, operationalNumber: ' 559[G]47 '),
    Vehicle(id: 'v2', name: 'GBA', seats: 6),
  ];
  const names = ['Mercedes GCBA 5/42', 'MAN GCBA 5/42', 'MAN GBA 3/30', 'SLRt'];

  UnitConfig config(
          {int reportCopies = 1,
          int handoverCopies = 2,
          bool separate = false}) =>
      UnitConfig(
        unitFullName: 'Ochotnicza Straż Pożarna w Kielnie',
        reportCopies: reportCopies,
        handoverCopies: handoverCopies,
        separateCrewCards: separate,
      );

  CrewAssignment crew(int v, int from, int count,
          {DateTime? departure, DateTime? returned}) =>
      CrewAssignment(
        vehicleId: 'v$v',
        vehicleName: names[v],
        driverId: count > 0 ? 'f$from' : null,
        commanderId: count > 1 ? 'f${from + 1}' : null,
        crewMemberIds: [for (var i = 2; i < count; i++) 'f${from + i}'],
        departureTime: departure,
        returnTime: returned,
      );

  Report report(List<CrewAssignment> crews, {String description = ''}) => Report(
        id: 'r1',
        reportNumber: '0012/2026',
        year: 2026,
        date: DateTime(2026, 12, 20),
        departureTime: DateTime(2026, 12, 20, 22, 5),
        returnTime: DateTime(2026, 12, 21, 3, 0),
        addressLocality: 'Kielno',
        addressStreet: 'Różana 5',
        addressDescription: description,
        threatCategory: 'Pożar',
        crewAssignments: crews,
        createdAt: DateTime(2026, 12, 20),
        updatedAt: DateTime(2026, 12, 20),
      );

  Future<List<({double width, double height, String text})>> print(
    Report r, {
    FormTarget target = FormTarget.file,
    int copies = 1,
    bool separate = false,
  }) async =>
      pdfPages(await ReportPdf.bytes(
          r,
          config(reportCopies: copies, separate: separate),
          people,
          vehicles,
          target: target));

  int count(String text, String part) => part.allMatches(text).length;

  final threeCrews = [
    crew(0, 0, 6),
    // Zadysponowany po północy i zwolniony wcześniej — zaznaczony jako drugi,
    // na karcie ostatni.
    crew(1, 7, 4,
        departure: DateTime(2026, 12, 21, 0, 30),
        returned: DateTime(2026, 12, 21, 2, 15)),
    crew(2, 6, 1),
  ];

  test('domyślnie trzy wozy na jednej karcie, każda osoba z godzinami swojego',
      () async {
    final [page] = await print(report(threeCrews));
    final text = page.text;
    expect(text, isNot(contains('karta')));
    expect(text, contains('w dniu 20.12.2026 w godzinach** 22:05 – 03:00'),
        reason: 'od pierwszego wyjazdu do ostatniego powrotu');
    expect(text, contains('1 Kowalewski-1 Krzysztof (Dowódca) 22:05 – 03:00'));
    expect(text, contains('7 Kowalewski-6 Krzysztof (Kierowca) 22:05'),
        reason: 'Lp. ciągłe, wozy od najwcześniejszego wyjazdu');
    expect(text, contains('8 Kowalewski-8 Krzysztof (Dowódca) 00:30 – 02:15'));
    expect(text, contains('ratowniczych 3 liczba ratowników 11'));
    for (final name in names.take(3)) {
      expect(count(text, name), 1, reason: 'wóz raz, w scalonej komórce');
    }
    expect(text, contains('Mercedes GCBA 5/42 559[G]46'));
    expect(text, contains('MAN GCBA 5/42 559[G]47'));
  });

  test('w zastępie najpierw dowódca, potem kierowca i ratownicy', () {
    List<String> order(CrewAssignment c) => [
          for (final row in ReportPdf.participantRows(report([c]), c, people))
            '${row[0]} ${row[1].split('-').last}',
        ];
    expect(order(crew(0, 0, 4)), [
      '1 1 Krzysztof (Dowódca)',
      '2 0 Krzysztof (Kierowca)',
      '3 2 Krzysztof',
      '4 3 Krzysztof',
    ]);
    expect(order(crew(0, 0, 1)), ['1 0 Krzysztof (Kierowca)']);
  });

  test('pięć pełnych wozów na jednej karcie, tą samą czcionką; więcej — całe '
      'wozy na następnej', () async {
    List<CrewAssignment> full(int crews) => [
          for (var v = 0; v < crews; v++)
            crew(v % names.length, v * 6, 6)..vehicleId = 'x$v',
        ];
    final [one] = await print(report(full(5)));
    for (var i = 0; i < 30; i++) {
      expect(one.text, contains('Kowalewski-$i Krzysztof'));
    }
    expect(one.text, contains(signature));
    expect(one.text, contains(footnote));

    final pages = await print(report(full(7)));
    expect(pages, hasLength(2));
    final [first, second] = [for (final p in pages) p.text];
    expect(first, contains('karta 1 z 2'));
    expect(second, contains('karta 2 z 2'));
    expect(first, contains('ratowniczych 5 liczba ratowników 30'));
    expect(second, contains('ratowniczych 2 liczba ratowników 12'));
    for (var i = 0; i < 42; i++) {
      expect(i < 30 ? first : second, contains('Kowalewski-$i Krzysztof'));
    }
    for (final text in [first, second]) {
      expect(text, contains('POTWIERDZENIE'));
      expect(text, contains(signature));
      expect(text, contains(footnote));
    }
  });

  test('wóz bez wpisanej obsady jest na wspólnej karcie', () async {
    final [page] = await print(report([crew(0, 0, 2), crew(2, 2, 0)]));
    expect(page.text, contains('MAN GBA 3/30'));
    expect(page.text, contains('ratowniczych 2 liczba ratowników 2'));
  });

  test('osobne karty: trzy wozy — trzy karty, każda z własną obsadą, '
      'godzinami i kryptonimem', () async {
    final pages = await print(report(threeCrews), separate: true);
    expect(pages, hasLength(3));
    // Karty od najwcześniejszego wyjazdu, jak wozy na wspólnej.
    final names = ['Mercedes GCBA 5/42', 'MAN GBA 3/30', 'MAN GCBA 5/42'];
    for (final (i, page) in pages.indexed) {
      expect(page.text, contains('karta ${i + 1} z 3'));
      expect(page.text, contains('Kielno, Różana 5; Pożar'));
      expect(page.text, contains(signature));
      expect(page.text, contains(footnote));
      expect(count(page.text, names[i]), 1,
          reason: 'wóz raz, w scalonej komórce');
    }
    final [first, third, second] = [for (final p in pages) p.text];
    for (var i = 0; i < 6; i++) {
      expect(first, contains('Kowalewski-$i Krzysztof'));
    }
    expect(first, isNot(contains('Kowalewski-6 ')));
    expect(third, contains('1 Kowalewski-6 Krzysztof (Kierowca) 22:05'));
    expect(first, contains('Mercedes GCBA 5/42 559[G]46'));
    expect(first, contains('w dniu 20.12.2026 w godzinach** 22:05 – 03:00'));
    expect(first, contains('ratowniczych 1 liczba ratowników 6'));

    expect(second, contains('MAN GCBA 5/42 559[G]47'));
    expect(second, contains('w dniu 21.12.2026 w godzinach** 00:30 – 02:15'));
    expect(second, contains('ratowniczych 1 liczba ratowników 4'));
    expect(second, contains('1 Kowalewski-8 Krzysztof (Dowódca) 00:30 – 02:15'),
        reason: 'Lp. na każdej karcie od 1');

    expect(third, isNot(contains('[G]')), reason: 'pojazd bez numeru');
  });

  test('jeden wóz — jedna karta, bez dopisku „karta 1 z 1"', () async {
    final pages = await print(report([crew(0, 0, 6)]));
    expect(pages, hasLength(1));
    expect(pages.single.text, isNot(contains('karta')));
  });

  test('kryptonim: pojazd usunięty z listy i pojazd bez numeru — sama nazwa',
      () {
    expect(ReportPdf.subject(crew(0, 0, 1), vehicles),
        'Mercedes GCBA 5/42\n559[G]46');
    expect(ReportPdf.subject(crew(1, 0, 1), vehicles),
        'MAN GCBA 5/42\n559[G]47');
    expect(ReportPdf.subject(crew(2, 0, 1), vehicles), 'MAN GBA 3/30');
    expect(ReportPdf.subject(crew(3, 0, 1), vehicles), 'SLRt');
  });

  test('wyjazd bez pojazdów — karta z pustą tabelą', () async {
    final pages = await print(report([]));
    expect(pages, hasLength(1));
    expect(pages.single.text, contains('22:05 – 03:00'));
    expect(pages.single.text, contains('ratowniczych 0 liczba ratowników 0'));
  });

  test('na wydruku są wszyscy, podpis i przypisy — przy każdej obsadzie '
      'i długim opisie miejsca (do 1.10.1 tabela znikała od 22 osób)', () async {
    for (final description in ['', 'za kościołem przy drodze polnej ' * 25]) {
      for (final n in [1, 6, 9, 13, 19, 25, 40]) {
        final text =
            (await print(report([crew(0, 0, n)], description: description)))
                .single
                .text;
        for (var i = 0; i < n; i++) {
          expect(text, contains('Kowalewski-$i Krzysztof'), reason: '$n osób');
        }
        expect(text, contains('POTWIERDZENIE'));
        expect(text, contains('559[G]46'), reason: '$n osób');
        expect(text, contains(signature), reason: '$n osób');
        expect(text, contains(footnote), reason: '$n osób');
      }
    }
  });

  group('egzemplarze', () {
    final two = report([crew(0, 0, 3), crew(1, 3, 2)]);
    final a4 = closeTo(841.9, 0.5), a5 = closeTo(420.9, 0.5);

    test('plik do wysłania ma zawsze jeden, na stronach A5', () async {
      for (final copies in [1, 2]) {
        expect(await print(two, copies: copies), hasLength(1));
        final pages = await print(two, copies: copies, separate: true);
        expect(pages, hasLength(2));
        for (final p in pages) {
          expect(p.width, a5);
          expect(p.height, closeTo(595.3, 0.5));
          expect(count(p.text, 'POTWIERDZENIE'), 1);
        }
      }
    });

    test('druk, 1 egzemplarz: osobne karty obok siebie, jedna na połowie A4',
        () async {
      final [sheet] =
          await print(two, target: FormTarget.print, separate: true);
      expect(sheet.width, a4);
      expect(sheet.text, contains('karta 1 z 2'));
      expect(sheet.text, contains('karta 2 z 2'));

      final [half] = await print(two, target: FormTarget.print);
      expect(half.width, a4);
      expect(count(half.text, 'POTWIERDZENIE'), 1);
    });

    test('druk, 2 egzemplarze: na kartce dwa razy ta sama karta', () async {
      final [shared] = await print(two, target: FormTarget.print, copies: 2);
      expect(count(shared.text, 'POTWIERDZENIE'), 2);
      expect(count(shared.text, 'ratowniczych 2 liczba ratowników 5'), 2);

      final pages = await print(two,
          target: FormTarget.print, copies: 2, separate: true);
      expect(pages, hasLength(2));
      expect(count(pages[0].text, 'karta 1 z 2'), 2);
      expect(count(pages[1].text, 'karta 2 z 2'), 2);
    });

    test('Bluetooth: pary na A4, karta bez pary na A5 — krótszy wydruk',
        () async {
      final three = report([crew(0, 0, 3), crew(1, 3, 2), crew(2, 5, 2)]);
      final [short] = await print(three, target: FormTarget.bluetooth);
      expect(short.width, a5);

      final pages = await print(three,
          target: FormTarget.bluetooth, separate: true);
      expect(pages.map((p) => p.width), [a4, a5]);
      expect(pages[1].text, contains('karta 3 z 3'));

      final both = await print(three,
          target: FormTarget.bluetooth, copies: 2, separate: true);
      expect(both.map((p) => p.width), [a4, a4, a4]);
    });
  });

  group('przekazanie mienia', () {
    PropertyHandover handover({String property = 'Budynek', String? notes}) =>
        PropertyHandover(
          id: 'h1',
          eventLocation: 'Kielno, Różana 5',
          eventDate: DateTime(2026, 12, 20),
          eventTime: DateTime(2026, 12, 20, 16, 30),
          recipientName: 'Jan Kowalski',
          propertyDescription: property,
          notes: notes,
          signLocality: 'Kielno',
          signDate: DateTime(2026, 12, 20),
          createdAt: DateTime(2026, 12, 20),
          updatedAt: DateTime(2026, 12, 20),
        );
    Future<List<({double width, double height, String text})>> pages(
            PropertyHandover h, FormTarget target, {int copies = 2}) async =>
        pdfPages(await HandoverPdf.bytes(
            h, config(handoverCopies: copies), people.first,
            target: target));

    test('druk domyślnie w dwóch egzemplarzach, plik w jednym', () async {
      for (final target in [FormTarget.print, FormTarget.bluetooth]) {
        final [sheet] = await pages(handover(), target);
        expect(count(sheet.text, 'POTWIERDZENIE'), 2);
      }
      final [file] = await pages(handover(), FormTarget.file);
      expect(count(file.text, 'POTWIERDZENIE'), 1);
      final [short] =
          await pages(handover(), FormTarget.bluetooth, copies: 1);
      expect(short.width, closeTo(420.9, 0.5));
    });

    test('bardzo długi opis i uwagi — podpisy i stopka zostają na stronie',
        () async {
      final long = [for (var i = 0; i < 400; i++) 'słowo$i'].join(' ');
      final [file] =
          await pages(handover(property: long, notes: long), FormTarget.file);
      expect(count(file.text, 'słowo399'), 2);
      expect(file.text, contains('Przejmujący'));
      expect(file.text, contains('* Niepotrzebne skreślić'));
    });
  });
}
