import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/services/card_sheet.dart';
import 'package:osp_app/services/equipment_card.dart';
import 'package:osp_app/services/equipment_card_sheet.dart';
import 'package:osp_app/services/trip_card.dart';
import 'package:osp_app/services/xlsx_writer.dart';

/// Karty drogowe i karty pracy jak papierowe karty OSP Kielno.
///
/// Dawid, 9.11.2026 (pięć zdjęć kart): wydruk i plik mają być „DOKŁADNIE
/// TAKIE SAME jak ta karta — cały układ tabeli, komórki, scalone komórki,
/// pogrubiony tekst, szerokość tabel", także po wydruku z Excela. PDF
/// i Excel rysują się z tego samego opisu strony ([CardPage]), więc test
/// sprawdza opis, a potem, że Excel ma z niego to samo.
void main() {
  final config = UnitConfig(
    unitFullName: 'Ochotnicza Straż Pożarna w Kielnie',
    locality: 'Kielno',
    unitStreet: 'Oliwska 12',
  );
  final man = Vehicle(
    id: 'v1',
    name: 'GBA 3/30',
    seats: 6,
    make: 'MAN',
    model: 'TGM 320',
    kind: 'GBA 3/30',
    plate: 'GWE 8998T',
    fuelPer100Km: 26,
    pumpFuelPerHour: 15.6, // 0,26 l/min — tak jest na karcie
    idleFuelPerMinute: 0.13,
    startupFuelPerMonth: 2.5,
  );
  final pump = Equipment(
      id: 'pump', name: 'Autopompa', vehicleId: 'v1', poweredByVehicle: true);
  final at = DateTime(2026, 11, 4, 20, 17);
  VehicleTrip trip(String id, int start, int end, {int day = 4}) => VehicleTrip(
        id: id,
        vehicleId: 'v1',
        date: DateTime(2026, 11, day),
        routeFrom: 'Kielno, Oliwska 12',
        routeTo: 'Szemud',
        purpose: TripPurposes.training,
        driverName: 'Mielewczyk M.',
        departureTime: at,
        returnTime: at.add(const Duration(hours: 1)),
        odometerStart: start,
        odometerEnd: end,
        idleMinutes: 20,
        equipmentUse: [
          TripEquipmentUse(name: 'Autopompa', minutes: 30, equipmentId: 'pump'),
        ],
        createdAt: at,
        updatedAt: at,
      );

  List<CardPage> card({List<VehicleTrip>? trips, Vehicle? v}) => TripCard.pages(
        trips: trips ?? [trip('t1', 4310, 4330), trip('t2', 4330, 4340, day: 8)],
        vehicle: v ?? man,
        config: config,
        year: 2026,
        month: 11,
        equipment: [pump],
      );

  String part(Uint8List bytes, String name) => utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile(name)!.readBytes()!);

  Iterable<String> texts(CardPage p) =>
      p.boxes.map((b) => b.text).where((t) => t.isNotEmpty);
  CardBox box(CardPage p, String text) =>
      p.boxes.firstWhere((b) => b.text == text);

  /// Ramka z tekstem na prawo od [label], w tym samym wierszu.
  String rightOf(CardPage p, String label) {
    final l = box(p, label);
    final row = p.boxes.where((b) =>
        b.text.isNotEmpty && b.y == l.y && b.x >= l.x + l.w - 0.01).toList()
      ..sort((a, b) => a.x.compareTo(b.x));
    return row.first.text;
  }

  group('karta drogowa — strona zewnętrzna', () {
    test('okładka: napisy jak na papierze, Typ to model, Rodzaj — GBA', () {
      final p = card().first;
      for (final t in [
        'OSP KIELNO',
        'Jednostka m..p.',
        'NUMER EWIDENCYJNY KARTY PRACY',
        'MIESIĘCZNA KARTA DROGOWA',
        'POŻARNICZEGO POJAZDU SAMOCHODOWEGO',
        'Numer operacyjny',
        'Rodzaj paliwa',
        'ON/ET',
        'Norma zużycia paliwa autopompy',
        'Zużycie -praca na postoju silnika l/min',
        'Rozruch silnika l/m - c',
        'Stan licznika autopompy',
        'ZAPISY DOTYCZĄCE OBSŁUG TECHNICZNYCH I TP.\n'
            'Remontu , zakupu, wymiany podzespołów',
        '(miejscowość, data i podpis osoby wydającej kartę)',
      ]) {
        expect(texts(p), contains(t), reason: t);
      }
      expect(rightOf(p, 'Marka'), 'MAN');
      expect(rightOf(p, 'Typ'), 'TGM 320');
      expect(rightOf(p, 'Rodzaj'), 'GBA 3/30');
      expect(rightOf(p, 'Nr rej.'), 'GWE 8998T');
      expect(box(p, 'MAN').style.bold, isTrue);
      expect(box(p, 'Listopad 2026 r.'), isNotNull);
    });

    test('normy w zapisie z karty: 26L, 0,26L/MIN, 0,13L/MIN, 2,5/M-C', () {
      final p = card().first;
      expect(texts(p), containsAll(['26L', '0,26L/MIN', '0,13L/MIN', '2,5/M-C']));
    });

    test('normy na minutę zawsze z dwoma miejscami — „0,30L/MIN" (12.2026)', () {
      final v = Vehicle(
          id: 'v', name: 'M', seats: 6, pumpFuelPerHour: 18, idleFuelPerMinute: 0.1);
      expect(texts(card(v: v).first), containsAll(['0,30L/MIN', '0,10L/MIN']));
    });

    test('„Ogółem", „razem" i „Zużyto paliwa" bez rubryk, których nie ma na '
        'papierze (12.2026)', () {
      final p = card().first;
      final ogolem = box(p, 'Ogółem');
      final row = p.boxes
          .where((b) => b.hasBorder && b.y == ogolem.y && b.x < CardPage.width / 2);
      expect(row, hasLength(3), reason: 'Ogółem, ON, ET — bez podpisów');
      expect(ogolem.y, closeTo(21 + 6 + 6 * 5.5, 0.01),
          reason: 'zaraz pod ostatnim wierszem');

      final wide = box(p, 'razem').w;
      expect(wide, box(p, 'Zużyto paliwa w ciągu miesiąca razem:').w);
      expect(wide,
          closeTo(box(p, 'Pozostało z ubiegłego miesiąca').w + 23, 0.01),
          reason: 'razem z kolumną „Litry"');
    });

    test('rozliczenie: 12 pozycji, km, godziny, minuty i litry z norm', () {
      final p = card().first;
      for (final t in [
        'ROZLICZENIE MATERIAŁÓW PĘDNYCH',
        'Pobrano (w litrach)',
        'Ogółem',
        'Pozostało z ubiegłego miesiąca',
        'Przepracowano\ngodz.',
        'Zużyto paliwa w ciągu miesiąca razem:',
        'Oszczędzono- przechowano',
        'Obliczył',
        '(imię i nazwisko, podpis, data)',
      ]) {
        expect(texts(p), contains(t), reason: t);
      }
      for (var n = 1; n <= 12; n++) {
        expect(texts(p), contains('$n'), reason: 'pozycja $n');
      }
      // 30 km × 26 l / 100 = 7,8; 1 godz. autopompy × 15,6; 40 min × 0,13.
      expect(rightOf(p, 'Przebyto km'), '30');
      expect(texts(p), containsAll(['7,8', '15,6', '5,2', '2,5']));
      // Razem: 7,8 + 15,6 + 5,2 + 2,5 = 31,1 — w kolumnie ON.
      expect(texts(p), contains('31,1'));
    });

    test('„Pobrano (w litrach)" scalone nad czterema kolumnami', () {
      final p = card().first;
      final pobrano = box(p, 'Pobrano (w litrach)');
      expect(pobrano.w, closeTo(14 + 27 + 21 + 21, 0.01));
      expect(box(p, 'Podpis\nmagazyniera').h, closeTo(6 + 5.5, 0.01),
          reason: 'na dwa wiersze nagłówka');
    });
  });

  group('karta drogowa — strona wewnętrzna', () {
    test('kolumny jak na papierze, bez „Lp.", krój jak Times', () {
      final p = card()[1];
      expect(texts(p), isNot(contains('Lp.')));
      for (final t in [
        'Data',
        'Nazwisko\ndysponenta',
        'Trasy jazdy Skąd-dokąd',
        'Cel jazdy',
        'Odjazdy',
        'Przyjazdy',
        'Godz.Min.',
        'Stan licznika',
        'Minuty pracy\nurządzeń\nspecjalistycznych',
        'Dodatki*',
        'Praca silnika\nna postoju\nmin.',
        'Podpis\ndysponenta',
        '* np.. P-30 (praca silnika na postoju - 30 min)',
      ]) {
        expect(texts(p), contains(t), reason: t);
      }
      expect(box(p, 'Cel jazdy').style.font, CardFont.serif);
    });

    test('miesiąc bez przejazdów: stan licznika pod „Odjazdy", jak wpisany '
        'długopisem na karcie z 12.2026', () {
      List<CardPage> empty(int? odometer) => TripCard.pages(
          trips: const [],
          vehicle: man,
          config: config,
          year: 2026,
          month: 12,
          openingOdometer: odometer);
      final p = empty(15755)[1];
      final reading = box(p, '15755');
      final columns =
          p.boxes.where((b) => b.text == 'Stan licznika').map((b) => b.x);
      expect(reading.x, columns.first, reason: 'odjazdy, nie przyjazdy');
      expect(reading.y, closeTo(14 + 13, 0.01), reason: 'pierwszy wiersz');
      expect(texts(p), hasLength(texts(empty(null)[1]).length + 1),
          reason: 'poza stanem licznika nic nie dopisujemy');

      // Z przejazdami stan ma już pierwszy z nich.
      final trips = TripCard.pages(
          trips: [trip('t1', 4310, 4330)],
          vehicle: man,
          config: config,
          year: 2026,
          month: 11,
          openingOdometer: 1);
      expect(texts(trips[1]), isNot(contains('1')));
    });

    test('24 wiersze, dwa na przejazd; cel „Ćwiczenia" na środku', () {
      final p = card()[1];
      final dates = p.boxes
          .where((b) => b.hasBorder && b.x == 12 && b.y >= 14 + 13)
          .toList();
      expect(dates, hasLength(TripCard.rowsPerPage));
      expect(dates.first.text, '04.11');
      final cel = p.boxes.firstWhere((b) => b.text == 'Ćwiczenia');
      expect(cel.style.align, CardAlign.center);
      expect(texts(p), containsAll(['OSP – Szemud', 'Szemud – OSP', 'Powrót', '4310']));
    });
  });

  group('karta pracy sprzętu', () {
    final niagara = Equipment(
      id: 'e1',
      name: 'MOTOPOMPA PŁYWAJĄCA',
      brand: 'NIAGARA',
      model: 'GKV160KN/5',
      fuelType: EquipmentFuel.petrol,
      fuelPerHour: 2,
    );
    final honda = Equipment(
        id: 'e2', name: 'AGREGAT PRĄDOTWÓRCZY', brand: 'HONDA', model: 'GX160');
    final rows = [
      EquipmentCardRow(
          date: DateTime(2026, 11, 4),
          operatorName: 'Nowak J.',
          minutes: 90,
          purpose: 'MZ, Kielno'),
      EquipmentCardRow(
          date: DateTime(2026, 11, 7),
          operatorName: 'Kowalski A.',
          minutes: 30,
          purpose: 'Rozruch kontrolny',
          isStartup: true),
    ];
    List<CardPage> sheets() => EquipmentCardSheet.pages(
        cards: [(niagara, rows), (honda, const [])],
        config: config,
        year: 2026,
        month: 11);

    test('dwie karty A5 obok siebie, napisy z papieru', () {
      final front = sheets().first;
      for (final t in [
        'Jednostka',
        'OSP Kielno',
        'MIESIĘCZNA KARTA PRACY',
        'SPRZĘTU SILNIKOWEGO',
        'Na miesiąc',
        'Listopad 2026',
        'Norma eksploatacyjna na 1 godz. Pracy',
        'litrów',
        'Nazwisko i imię\nobsługującego',
        'Minut\npracy',
        'Cel użycia',
      ]) {
        expect(texts(front).where((x) => x == t), hasLength(2), reason: t);
      }
      expect(rightOf(front, 'Typ'), 'GKV160KN/5');
      expect(box(front, 'NIAGARA').x, lessThan(CardPage.width / 2));
      expect(box(front, 'HONDA').x, greaterThan(CardPage.width / 2));
      expect(texts(front), containsAll(['04.11', 'Nowak J.', '90', 'MZ, Kielno']));
    });

    test('„Rodzaj" z własnej rubryki, bez niej nazwa z listy (12.2026)', () {
      final front = EquipmentCardSheet.pages(cards: [
        (
          Equipment(id: 'a', name: 'Pilarka 1', kind: 'PIŁA ŁAŃCUCHOWA'),
          const []
        ),
        (honda, const []),
      ], config: config, year: 2026, month: 12)
          .first;
      expect(texts(front), contains('PIŁA ŁAŃCUCHOWA'));
      expect(texts(front), isNot(contains('Pilarka 1')));
      expect(texts(front), contains('AGREGAT PRĄDOTWÓRCZY'));
    });

    test('linia rozcięcia między kartami, „Jednostka" niepogrubiona', () {
      final front = sheets().first;
      final line = front.boxes.singleWhere((b) => b.x == CardPage.width / 2);
      expect(line.left, greaterThan(0));
      expect([line.top, line.right, line.bottom], [0, 0, 0]);
      expect(line.h, greaterThan(150));
      expect(box(front, 'Jednostka').style.bold, isFalse);
      expect(box(front, 'OSP Kielno').style.bold, isTrue);
    });

    test('tył: karty w odwrotnej kolejności, rozliczenie z litrami w ET', () {
      final back = sheets()[1];
      // Druga karta z przodu (Honda) jest z tyłu po lewej.
      final rozliczenia = back.boxes
          .where((b) => b.text == 'ROZLICZANIE MATERIAŁÓW PĘDNYCH')
          .toList();
      expect(rozliczenia, hasLength(2));
      expect(texts(back), containsAll(['1:30', '3', '1', '4']));
      // Litry tylko po stronie Niagary (prawa połowa).
      expect(box(back, '3').x, greaterThan(CardPage.width / 2));
    });

    test('tył jak na zdjęciu karty z 5.11 (fix/065)', () {
      final back = sheets()[1];
      final niagara =
          back.boxes.where((b) => b.x >= CardPage.width / 2).toList();
      Iterable<String> right() =>
          niagara.map((b) => b.text).where((t) => t.isNotEmpty);
      CardBox at(String t) => niagara.firstWhere((b) => b.text == t);

      // Ciąg dalszy tabeli pracy i tabela licznika na wspólnych kolumnach.
      for (final t in [
        'Nazwisko i imię\nobsługującego',
        'Z przeniesienia',
        'xxxxxx',
        'Stan Licznika',
        'Minuty\npracy',
        'Zużycie\npaliwa',
        'POBRANO W LITRACH',
        'Podpis\nmechanika',
        'LITRÓW :',
        '5.  zużyto',
        '8 POZOSTAŁO NA MIESIĄC NASTĘPNY',
      ]) {
        expect(right(), contains(t), reason: t);
      }
      expect(at('Z przeniesienia').w, closeTo(16 + 33.5, 0.01));
      expect(at('POBRANO W LITRACH').w, closeTo(124.5 * 4 / 6, 0.01));
      expect(at('Podpis\nmechanika').h, closeTo(9.5, 0.01));

      // „Razem" tylko pod czterema kolumnami litrów, a ostatni wiersz tabeli
      // licznika — pod trzema pierwszymi kolumnami.
      final razem = at('Razem');
      final rowRight = niagara
          .where((b) => b.y == razem.y)
          .map((b) => b.x + b.w)
          .reduce((a, b) => a > b ? a : b);
      expect(rowRight - razem.x, closeTo(124.5 * 4 / 6, 0.01));
      final licznikTail = niagara.where((b) => b.y == 53.75 && b.h == 5);
      expect(licznikTail, hasLength(2));

      // Pozycje 4 i 5 w jednym wierszu: czas pracy w okienku, litry obok.
      final four = at('4. Przepracowano godz. i min.');
      expect(at('5.  zużyto').y, four.y);
      expect(at('1:30').y, four.y);
      expect(at('3').y, four.y);
      // Czasu rozruchów papier nie ma — tylko litry w pozycji 6.
      expect(right(), isNot(contains('30 min')));
      expect(at('1').y, at('6. zużyto na rozruchy i kontrole').y);
      // Wszystko zwykłym krojem 9 pt, jak na papierze.
      for (final t in [four, at('7. zużyto w ciągu mies. Razem'),
          at('8 POZOSTAŁO NA MIESIĄC NASTĘPNY'), at('4')]) {
        expect(t.style.bold, isFalse, reason: t.text);
        expect(t.style.size, 9, reason: t.text);
      }

      // Nagłówek „LITRÓW :" bez pionowych linii między rubrykami.
      final head = niagara.where((b) => b.y == at('LITRÓW :').y).toList()
        ..sort((a, b) => a.x.compareTo(b.x));
      expect(head.map((b) => b.text), ['LITRÓW :', 'ET', 'ON']);
      expect([head[0].right, head[1].left, head[1].right, head[2].left],
          everyElement(0));

      // Podpisy na linii, bez dopisków pod spodem.
      expect(right(), containsAll(['Obliczył', 'Sprawdził']));
      expect(right(), isNot(contains('(imię i nazwisko)')));
    });
  });

  group('układ, który drukuje się tak samo wszędzie', () {
    List<CardPage> all() => [
          ...card(),
          ...card(trips: [for (var i = 0; i < 14; i++) trip('t$i', 10, 20)]),
          ...EquipmentCardSheet.pages(
              cards: [(Equipment(id: 'e', name: 'Pilarka'), const [])],
              config: config,
              year: 2026,
              month: 11),
        ];

    test('wszystko na kartce A4, z marginesem na niedrukowalny brzeg', () {
      for (final p in all()) {
        for (final b in p.boxes) {
          expect(b.x, greaterThanOrEqualTo(8), reason: '${p.title}: ${b.text}');
          expect(b.y, greaterThanOrEqualTo(8), reason: '${p.title}: ${b.text}');
          expect(b.x + b.w, lessThanOrEqualTo(CardPage.width - 8),
              reason: '${p.title}: ${b.text}');
          expect(b.y + b.h, lessThanOrEqualTo(CardPage.height - 8),
              reason: '${p.title}: ${b.text}');
        }
      }
    });

    test('napisy nie nachodzą na siebie — w Excelu każdy to osobny scalony '
        'zakres', () {
      for (final p in all()) {
        final t = p.boxes.where((b) => b.text.isNotEmpty).toList();
        for (var i = 0; i < t.length; i++) {
          for (var j = i + 1; j < t.length; j++) {
            final a = t[i], b = t[j];
            final overlap = a.x < b.x + b.w - 0.01 &&
                b.x < a.x + a.w - 0.01 &&
                a.y < b.y + b.h - 0.01 &&
                b.y < a.y + a.h - 0.01;
            expect(overlap, isFalse,
                reason: '${p.title}: „${a.text}" i „${b.text}"');
          }
        }
      }
    });

    test('14 przejazdów — druga strona przejazdów', () {
      final pages = card(trips: [for (var i = 0; i < 14; i++) trip('t$i', 10, 20)]);
      expect(pages.map((p) => p.title),
          ['Okładka GBA 3/30', 'Przejazdy GBA 3/30', 'Przejazdy GBA 3/30 2']);
    });
  });

  group('Excel z tego samego opisu', () {
    Map<String, ({String value, String? style})> cells(Uint8List bytes,
        {int sheet = 1}) {
      final zip = ZipDecoder().decodeBytes(bytes);
      String part(String name) => utf8.decode(zip.findFile(name)!.readBytes()!);
      final strings = [
        for (final m in RegExp(r'<si><t[^>]*>(.*?)</t></si>', dotAll: true)
            .allMatches(part('xl/sharedStrings.xml')))
          m
              .group(1)!
              .replaceAll('&lt;', '<')
              .replaceAll('&gt;', '>')
              .replaceAll('&quot;', '"')
              .replaceAll('&amp;', '&'),
      ];
      return {
        for (final m in RegExp(
                r'<c r="([A-Z]+\d+)" s="(\d+)"( t="s")?(?:/>|><v>(.*?)</v></c>)')
            .allMatches(part('xl/worksheets/sheet$sheet.xml')))
          m.group(1)!: (
            value: m.group(3) != null
                ? strings[int.parse(m.group(4)!)]
                : (m.group(4) ?? ''),
            style: m.group(2),
          ),
      };
    }

    test('każda strona to arkusz z tymi samymi napisami co PDF', () {
      final pages = card();
      final bytes = CardSheet.xlsx(pages);
      expect(part(bytes, 'xl/workbook.xml'),
          allOf(contains('name="1 Okładka GBA 3-30"'),
              contains('name="2 Przejazdy GBA 3-30"')));
      for (var i = 0; i < pages.length; i++) {
        final values = cells(bytes, sheet: i + 1).values.map((c) => c.value);
        for (final t in texts(pages[i])) {
          final asNumber = RegExp(r'^-?\d+(,\d+)?$').hasMatch(t)
              ? t.replaceAll(',', '.')
              : t;
          expect(values, contains(asNumber), reason: '${pages[i].title}: $t');
        }
      }
    });

    test('scalone komórki, grube obwódki, A4 poziomo na jednej kartce', () {
      final bytes = CardSheet.xlsx(card());
      final sheet = part(bytes, 'xl/worksheets/sheet1.xml');
      expect(RegExp('<mergeCell ').allMatches(sheet).length, greaterThan(20));
      expect(sheet, contains('<pageSetUpPr fitToPage="1"/>'));
      expect(sheet, contains('orientation="landscape"'));
      expect(sheet, contains('fitToWidth="1" fitToHeight="1"'));
      final styles = part(bytes, 'xl/styles.xml');
      expect(styles, contains('style="medium"'));
      expect(styles, contains('<name val="Arial"/>'));
      final inner = part(bytes, 'xl/styles.xml');
      expect(inner, contains('<name val="Times New Roman"/>'));
    });

    test('Excel ma te same szerokości co PDF (fix/065)', () {
      // Szerokość kolumny w pliku zawiera już 5 px marginesu komórki —
      // Excel zamienia ją na Truncate(((256·w + 18) / 256) · 7) pikseli
      // przy 96 dpi (ECMA-376, 18.3.1.13). Dawniej każda kolumna wychodziła
      // o 5 px węższa i okładka karty drogowej miała 236 mm zamiast 273 mm.
      final pages = [
        ...card(),
        ...EquipmentCardSheet.pages(
            cards: [(Equipment(id: 'e', name: 'Pilarka'), const []),
                (Equipment(id: 'f', name: 'Agregat'), const [])],
            config: config,
            year: 2026,
            month: 11),
      ];
      final bytes = CardSheet.xlsx(pages);
      for (var i = 0; i < pages.length; i++) {
        double r(double v) => (v * 10).roundToDouble() / 10;
        final edges = <double>{
          for (final b in pages[i].boxes) ...[r(b.x), r(b.x + b.w)],
        }.toList()
          ..sort();
        final sheet = part(bytes, 'xl/worksheets/sheet${i + 1}.xml');
        final px = [
          for (final m in RegExp(r'<col min="\d+" max="\d+" width="([\d.]+)"')
              .allMatches(sheet))
            ((256 * double.parse(m.group(1)!) + 18) / 256 * 7).floor(),
        ];
        expect(px, hasLength(edges.length - 1), reason: pages[i].title);
        expect(px, everyElement(greaterThan(0)), reason: pages[i].title);
        // Każda krawędź ramki w Excelu najwyżej pół piksela od PDF.
        var at = 0;
        for (var c = 0; c < px.length; c++) {
          at += px[c];
          final mm = edges.first + at / 96 * 25.4;
          expect(mm, closeTo(edges[c + 1], 0.2),
              reason: '${pages[i].title}: kolumna $c');
        }
      }
    });

    test('„Miejscowe Zagrożenie" w dwóch liniach — w PDF i w Excelu '
        '(Dawid, 18.11.2026)', () {
      final mz = trip('t1', 4310, 4330)..purpose = TripPurposes.localThreat;
      final pages = card(trips: [mz]);
      final cel = box(pages[1], 'Miejscowe\nZagrożenie');
      expect(cel.style.size, 7.5,
          reason: 'dwie linie po 7,5 pt mieszczą się w 7 mm także w Excelu');
      expect(cel.h, 7);
      expect(box(pages[1], 'Mielewczyk M.').style.size, 9.5,
          reason: 'reszta wiersza bez zmian');

      final bytes = CardSheet.xlsx(pages);
      // Pierwszy styl (domyślny) jest pusty: `<xf …/>`.
      final xfs = RegExp(r'<xf [^>]*?(?:/>|>(.*?)</xf>)', dotAll: true)
          .allMatches(RegExp(r'<cellXfs[^>]*>(.*?)</cellXfs>', dotAll: true)
              .firstMatch(part(bytes, 'xl/styles.xml'))!
              .group(1)!)
          .map((m) => m.group(1) ?? '')
          .toList();
      String alignment(String text) => xfs[int.parse(cells(bytes, sheet: 2)
          .values
          .firstWhere((c) => c.value == text)
          .style!)];
      expect(alignment('Miejscowe\nZagrożenie'),
          allOf(contains('wrapText="1"'), isNot(contains('shrinkToFit'))),
          reason: 'bez zawijania Excel skleja linie w jedną');
      expect(alignment('Mielewczyk M.'),
          allOf(contains('shrinkToFit="1"'), isNot(contains('wrapText'))));
    });

    test('„Inspekcja gotowości operacyjnej" w dwóch liniach, mniejszym '
        'krojem — Excel nie zawinie jej w trzecią (feature/084)', () {
      final igo = trip('t1', 4310, 4330)..purpose = TripPurposes.inspection;
      final cel = box(card(trips: [igo])[1], 'Inspekcja gotowości\noperacyjnej');
      expect(cel.style.size, 7,
          reason: '„Inspekcja gotowości" przy 7,5 pt ma 82 px — tyle, ile '
              'mieści kolumna w Excelu');
      expect(cel.w, 23);
      expect(box(card(trips: [trip('t1', 4310, 4330)..purpose =
                  TripPurposes.localThreat])[1], 'Miejscowe\nZagrożenie')
              .style
              .size,
          7.5,
          reason: 'krótkie linie bez zmian');
    });

    test('liczniki jako liczby, daty i godziny jako tekst', () {
      final bytes = CardSheet.xlsx(card());
      final inner = part(bytes, 'xl/worksheets/sheet2.xml');
      expect(RegExp(r'<c r="[A-Z]+\d+" s="\d+"><v>4310</v></c>').hasMatch(inner),
          isTrue);
      expect(cells(bytes, sheet: 2).values.map((c) => c.value),
          containsAll(['04.11', '20:17']));
    });
  });

  group('zapis arkusza', () {
    test('litery kolumn jak w Excelu', () {
      expect(XlsxWorkbook.column(0), 'A');
      expect(XlsxWorkbook.column(25), 'Z');
      expect(XlsxWorkbook.column(26), 'AA');
      expect(XlsxWorkbook.column(701), 'ZZ');
      expect(XlsxWorkbook.ref(9, 27), 'AB10');
    });

    test('plik ma części, bez których Excel go nie otworzy', () {
      final book = XlsxWorkbook();
      book.addSheet('Arkusz').set(0, 0, 'x', const XlsxStyle());
      final zip = ZipDecoder().decodeBytes(book.save());
      expect(
        zip.files.map((f) => f.name),
        containsAll([
          '[Content_Types].xml',
          '_rels/.rels',
          'xl/workbook.xml',
          'xl/_rels/workbook.xml.rels',
          'xl/styles.xml',
          'xl/sharedStrings.xml',
          'xl/worksheets/sheet1.xml',
        ]),
      );
    });

    test('polskie znaki i znaki specjalne bez zmian; jeden styl dla wielu '
        'komórek', () {
      final book = XlsxWorkbook();
      const style = XlsxStyle(bold: true, left: 2);
      final sheet = book.addSheet('Arkusz')..set(0, 0, 'Żółć <gęś> & "łódź"', style);
      for (var r = 1; r < 50; r++) {
        sheet.set(r, 0, 'x', style);
      }
      final bytes = book.save();
      expect(part(bytes, 'xl/sharedStrings.xml'),
          contains('Żółć &lt;gęś&gt; &amp; &quot;łódź&quot;'));
      expect(part(bytes, 'xl/styles.xml'), contains('<cellXfs count="2">'));
    });
  });

  test('EquipmentCard.rows i totals bez zmian — tylko nowy wygląd', () {
    final t = EquipmentCard.totals(
        Equipment(id: 'e', name: 'P', fuelPerHour: 2),
        [
          EquipmentCardRow(
              date: DateTime(2026, 11, 1),
              operatorName: '',
              minutes: 90,
              purpose: ''),
        ]);
    expect(t.workFuel, 3);
  });
}
