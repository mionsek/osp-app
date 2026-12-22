import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../core/utils/file_names.dart';
import '../models/models.dart';
import 'a5_forms.dart';
import 'crew_times.dart';
import 'pdf_output.dart';
import '../core/utils/time_format.dart';

/// „Potwierdzenie udziału sił i środków podmiotu ratowniczego w działaniu
/// ratowniczym" — formularz KP PSP w formacie A5.
///
/// Domyślnie wszystkie wozy na jednej karcie, a po zmianie w Ustawieniach
/// osobna karta na każdy ([UnitConfig.separateCrewCards], Dawid 22.12.2026).
/// Godziny wozów różnią się w kolumnie „Czas udziału"; nagłówek to czas od
/// pierwszego wyjazdu do ostatniego powrotu z tej karty.
///
/// Litery mają zawsze tę samą wielkość: przy większej obsadzie wiersze są
/// niższe ([_rowSizes]), a gdy i to nie wystarcza, kolejne wozy przechodzą
/// w całości na następną kartę. Suma kart zgadza się z całą akcją, bo każda
/// liczy swoje pojazdy i ratowników.
class ReportPdf {
  ReportPdf._();

  /// Wysokość wiersza osoby i odstęp nad i pod tekstem — od zwykłych do
  /// najniższych. Mieści się przy nich 18, 22, 26 i 30 osób.
  static const List<_RowSize> _rowSizes = [
    (height: 18, pad: 5),
    (height: 16, pad: 3),
    (height: 14, pad: 2),
    (height: 12, pad: 1),
  ];

  static Future<void> generateAndPrint(
    Report report,
    UnitConfig config,
    List<Firefighter> allFirefighters,
    List<Vehicle> vehicles,
  ) async {
    final pdf = await _build(
        report, config, allFirefighters, vehicles, FormTarget.print);
    await PdfOutput.layoutPdf(pdf, fileName(report), format: PdfPageFormat.a4.landscape);
  }

  static Future<void> generateAndShare(
    Report report,
    UnitConfig config,
    List<Firefighter> allFirefighters,
    List<Vehicle> vehicles,
  ) async {
    final pdf = await _build(
        report, config, allFirefighters, vehicles, FormTarget.file);
    await PdfOutput.sharePdf(pdf, fileName(report));
  }

  /// Surowe bajty PDF: załącznik e-maila ([FormTarget.file]) albo druk przez
  /// Bluetooth, gdzie stronę renderujemy do bitmapy zamiast oddawać ją
  /// systemowemu oknu drukowania.
  static Future<Uint8List> bytes(
    Report report,
    UnitConfig config,
    List<Firefighter> allFirefighters,
    List<Vehicle> vehicles, {
    FormTarget target = FormTarget.file,
  }) async {
    final pdf =
        await _build(report, config, allFirefighters, vehicles, target);
    return Uint8List.fromList(await pdf.save());
  }

  static String fileName(Report report) {
    final dateStr = DateFormat('yyyy-MM-dd').format(report.date);
    final depStr =
        '${report.departureTime.hour.toString().padLeft(2, '0')}${report.departureTime.minute.toString().padLeft(2, '0')}';
    final num = FileNames.sanitize(report.reportNumber.replaceAll('/', '_'));
    final locality = FileNames.sanitize(report.addressLocality);
    return '${num}_${dateStr}_${depStr}_$locality.pdf';
  }

  static Firefighter? _findFF(String? id, List<Firefighter> all) {
    if (id == null || id.isEmpty) return null;
    return all.where((f) => f.id == id).firstOrNull;
  }

  /// Podmiot na karcie wozu: nazwa z wyjazdu, a pod nią kryptonim — „Numer
  /// operacyjny" z listy pojazdów (Dawid, 22.12.2026). Pojazd bez numeru albo
  /// usunięty z listy — sama nazwa.
  static String subject(CrewAssignment crew, List<Vehicle> vehicles) {
    final number = vehicles
        .where((v) => v.id == crew.vehicleId)
        .map((v) => v.operationalNumber.trim())
        .firstOrNull;
    return [
      crew.vehicleName,
      if (number != null && number.isNotEmpty) number,
    ].join('\n');
  }

  /// Wiersze osób z zastępu [crew]: Lp. (od [from]), osoba z funkcją, czas
  /// udziału, uwagi. Najpierw dowódca, potem kierowca i ratownicy (Dawid,
  /// 22.12.2026).
  ///
  /// Czas udziału każdej osoby to godziny jej zastępu (feature/090) — z niego
  /// liczy się ekwiwalent.
  static List<List<String>> participantRows(
      Report report, CrewAssignment crew, List<Firefighter> allFirefighters,
      {int from = 1}) {
    final time =
        TimeFormat.range(report.departureOf(crew), report.returnOf(crew));
    final rows = <List<String>>[];
    for (final id in {
      crew.commanderId,
      crew.driverId,
      ...crew.crewMemberIds,
    }) {
      final ff = _findFF(id, allFirefighters);
      if (ff == null) continue;

      String role = '';
      if (id == crew.driverId) role = 'Kierowca';
      if (id == crew.commanderId) role = 'Dowódca';

      rows.add([
        '${from + rows.length}',
        '${ff.lastNameFirst}${role.isNotEmpty ? " ($role)" : ""}',
        time,
        '',
      ]);
    }
    return rows;
  }

  static Future<pw.Document> _build(
    Report report,
    UnitConfig config,
    List<Firefighter> allFirefighters,
    List<Vehicle> vehicles,
    FormTarget target,
  ) async {
    // Fonts with full Polish character support
    final pageTheme = await PdfOutput.theme();

    final pdf = pw.Document(
      title: 'Potwierdzenie udziału ${report.reportNumber}',
      author: config.fullName,
    );

    // Address + threat on one line: "Miejscowość, ul. X; Kategoria: rodzaj"
    final addressParts = <String>[
      report.addressLocality,
      if (report.addressStreet.isNotEmpty) report.addressStreet,
      if (report.addressDescription.isNotEmpty) report.addressDescription,
    ];
    final threatParts = <String>[
      report.threatCategory,
      if (report.threatSubtype != null && report.threatSubtype!.isNotEmpty)
        report.threatSubtype!,
    ];
    final addressLine = [
      addressParts.join(', '),
      if (threatParts.isNotEmpty) threatParts.join(': '),
    ].join(';  ');

    // Local helper — text over a dotted line (jak wykropkowane pole formularza)
    pw.Widget underlined(String text, {bool bold = false, double size = 8}) {
      return pw.Container(
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(width: 0.7, style: pw.BorderStyle.dotted),
          ),
        ),
        padding: const pw.EdgeInsets.only(bottom: 1),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: size,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );
    }

    // Kratki na pojedyncze znaki numeru ewidencyjnego (jak na formularzu)
    pw.Widget charBoxes(String text) {
      return pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          for (final ch in text.split(''))
            pw.Container(
              width: 11,
              height: 14,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
              child: pw.Text(
                ch,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
        ],
      );
    }

    // Numer ewidencyjny "NNNN/RRRR" → kratki, myślnik, kratki
    final numberParts = report.reportNumber.split('/');
    final numberBoxes = pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        charBoxes(numberParts.first),
        if (numberParts.length > 1) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 2),
            child: pw.Text('-', style: const pw.TextStyle(fontSize: 8)),
          ),
          charBoxes(numberParts.sublist(1).join('/')),
        ],
      ],
    );

    // Karta z zastępami [crews]; bez żadnego — wyjazd bez pojazdów, karta
    // z pustą tabelą i godzinami całej akcji.
    A5Form card(
        List<CrewAssignment> crews, int number, int count, _RowSize rows) {
      final (departure: departure, returnTime: returned) = crews.isEmpty
          ? (departure: report.departureTime, returnTime: report.returnTime)
          : CrewTimes.span([
              for (final c in crews)
                (
                  departure: report.departureOf(c),
                  returnTime: report.returnOf(c)
                ),
            ]);
      // Sam zastęp zadysponowany po północy — data następnego dnia.
      final dateStr = TimeFormat.date(
          departure == report.departureTime ? report.date : departure);
      final depTime = TimeFormat.hhmm(departure);
      final retTime = returned == null ? '—' : TimeFormat.hhmm(returned);
      final people = {for (final c in crews) ...c.allAssignedIds}.length;

      pw.Widget body() => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // ---- HEADER (jak na szkicu: kratki numeru u góry po prawej,
            // nazwa podmiotu nad wykropkowaną linią po lewej) ----
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(height: 8),
                      underlined(config.fullName, size: 7),
                      pw.Text(
                        '(podmiot ksrg)',
                        style: pw.TextStyle(
                          fontSize: 6,
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 24),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    numberBoxes,
                    pw.SizedBox(height: 1),
                    pw.Text(
                      'nr ewidencyjny zdarzenia *',
                      style: pw.TextStyle(
                        fontSize: 6,
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                    // Żeby druga karta nie wyglądała na drugi egzemplarz
                    // tej samej (Dawid, 22.12.2026).
                    if (count > 1)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 3),
                        child: pw.Text(
                          'karta $number z $count',
                          style: const pw.TextStyle(fontSize: 7),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: count > 1 ? 5 : 14),

            // ---- TITLE ----
            pw.Center(
              child: pw.Text(
                'POTWIERDZENIE',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            // "udziału w działaniu ratowniczym w dniu... w godzinach**..."
            pw.Row(
              children: [
                pw.Text(
                  'udziału w działaniu ratowniczym w dniu ',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                underlined(' $dateStr ', bold: true),
                pw.Text(
                  ' w godzinach** ',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Expanded(
                  child: underlined(' $depTime – $retTime', bold: true),
                ),
              ],
            ),
            pw.SizedBox(height: 8),

            // ---- ADDRESS LINE ----
            pw.Container(
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                    width: 0.7,
                    style: pw.BorderStyle.dotted,
                  ),
                ),
              ),
              padding: const pw.EdgeInsets.only(bottom: 2),
              child: pw.Text(
                addressLine,
                style: const pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Center(
              child: pw.Text(
                '(adres miejsca zdarzenia)',
                style: pw.TextStyle(
                  fontSize: 6,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ),
            pw.SizedBox(height: 8),

            // ---- TABLE ----
            _table(_groups(report, crews, allFirefighters, vehicles), rows),
            pw.SizedBox(height: 8),

            // ---- FOOTER COUNTS ----
            pw.Row(
              children: [
                pw.Text(
                  'Liczba pojazdów ratowniczych  ',
                  style: const pw.TextStyle(fontSize: 7),
                ),
                pw.Container(
                  width: 28,
                  height: 14,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 0.5),
                  ),
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    '${crews.length}',
                    style: pw.TextStyle(
                      fontSize: 7,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(width: 48),
                pw.Text(
                  'liczba ratowników  ',
                  style: const pw.TextStyle(fontSize: 7),
                ),
                pw.Container(
                  width: 28,
                  height: 14,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 0.5),
                  ),
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    '$people',
                    style: pw.TextStyle(
                      fontSize: 7,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      pw.Widget footer() => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // ---- SIGNATURE ----
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Container(
                    width: 190,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          width: 0.7,
                          style: pw.BorderStyle.dotted,
                        ),
                      ),
                    ),
                    padding: const pw.EdgeInsets.only(bottom: 1),
                    // Linia zostaje pusta do wpisania odręcznie: PSP
                    // uzupełnia kierującego działaniem po swojemu, a przy
                    // raporcie na własny użytek to pole i tak nie jest
                    // potrzebne. Dlatego usunęliśmy je z kreatora.
                    child: pw.Text(
                      '',
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 7),
                    ),
                  ),
                  pw.SizedBox(
                    width: 190,
                    child: pw.Text(
                      '(imię, nazwisko i stopień kierującego'
                      ' działaniem ratowniczym)',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 6,
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 6),

            // ---- FOOTNOTES (wysunięte gwiazdki jak na formularzu) ----
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 22,
                  child: pw.Text('*', style: const pw.TextStyle(fontSize: 6)),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'wpisać numer ewidencyjny zdarzenia z ewidencji zdarzeń',
                    style: const pw.TextStyle(fontSize: 6),
                  ),
                ),
              ],
            ),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 22,
                  child: pw.Text('**', style: const pw.TextStyle(fontSize: 6)),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'czas interwencji (dla społecznych organizacji'
                    ' ratowniczych można uwzględnić również czas'
                    ' podwyższonej gotowości operacyjnej)',
                    style: const pw.TextStyle(fontSize: 6),
                  ),
                ),
              ],
            ),
          ],
        );

      return A5Form(body: body, footer: footer);
    }

    final forms = await A5Forms.arrange(pageTheme, (fits) {
      final cards = <List<CrewAssignment>>[];
      for (final crew in CrewTimes.byDeparture(report)) {
        // Liczba kart nie jest jeszcze znana — sprawdzamy z dopiskiem
        // „karta 1 z 2", bo zajmuje miejsce.
        if (cards.isNotEmpty &&
            !config.separateCrewCards &&
            fits(card([...cards.last, crew], 1, 2, _rowSizes.last))) {
          cards.last.add(crew);
        } else {
          cards.add([crew]);
        }
      }
      if (cards.isEmpty) cards.add([]);
      return [
        for (final (i, crews) in cards.indexed)
          _rowSizes
              .map((rows) => card(crews, i + 1, cards.length, rows))
              .firstWhere(fits,
                  orElse: () =>
                      card(crews, i + 1, cards.length, _rowSizes.last)),
      ];
    });
    A5Forms.addPages(pdf, pageTheme, forms,
        target: target, copies: config.reportCopies);

    return pdf;
  }

  /// Zastępy karty z wierszami tabeli. Kartę dopełniają puste wiersze do
  /// dziesięciu, jak na papierowym formularzu: przy jednym wozie należą do
  /// niego, przy kilku każdy ma własną pustą kratkę „Podmiot".
  static List<_CrewRows> _groups(Report report, List<CrewAssignment> crews,
      List<Firefighter> allFirefighters, List<Vehicle> vehicles) {
    const blank = ['', '', '', ''];
    final groups = <_CrewRows>[];
    var count = 0;
    for (final crew in crews) {
      final people =
          participantRows(report, crew, allFirefighters, from: count + 1);
      count += people.length;
      groups.add((
        subject: subject(crew, vehicles),
        // Wóz bez wpisanej obsady też ma być widoczny.
        rows: people.isEmpty ? [blank] : people,
      ));
    }
    final used = groups.fold(0, (sum, g) => sum + g.rows.length);
    final filler = [for (var i = used; i < 10; i++) blank];
    return switch (groups) {
      [] => [(subject: '', rows: filler)],
      [final only] => [
          (subject: only.subject, rows: [...only.rows, ...filler])
        ],
      _ => [
          ...groups,
          for (final row in filler) (subject: '', rows: [row]),
        ],
    };
  }

  /// Tabela osób. „Podmiot" to jedna komórka na wszystkie wiersze zastępu —
  /// nazwa wozu nie powtarza się przy każdej osobie.
  static pw.Widget _table(List<_CrewRows> groups, _RowSize size) {
    pw.Widget cell(String text,
            {pw.Alignment align = pw.Alignment.centerLeft,
            double? minHeight,
            bool head = false}) =>
        pw.Container(
          constraints: pw.BoxConstraints(minHeight: minHeight ?? size.height),
          alignment: align,
          // „Lp." z odstępami z boku łamało się na dwie linie.
          padding: text == 'Lp.'
              ? null
              : pw.EdgeInsets.symmetric(horizontal: 5, vertical: size.pad),
          child: pw.Text(
            text,
            textAlign: head ? pw.TextAlign.center : null,
            style: pw.TextStyle(
              fontSize: 7,
              fontWeight: head ? pw.FontWeight.bold : null,
            ),
          ),
        );
    const center = pw.Alignment.center;
    const numberWidth = 18.0;
    const flex = [2.0, 3.0, 2.0, 1.5];
    pw.Widget subjectText(String subject) => pw.Text(
          subject,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 8),
        );

    return pw.LayoutBuilder(builder: (context, constraints) {
      final subjectWidth = (constraints!.maxWidth - numberWidth) *
          flex.first /
          flex.reduce((a, b) => a + b);
      // Nazwa z numerem operacyjnym to dwie linie albo więcej — przy jednej
      // czy dwóch osobach wiersze muszą być wyższe, żeby się zmieściła.
      double rowHeight(_CrewRows group) {
        if (group.subject.isEmpty) return size.height;
        final text = pw.Widget.measure(subjectText(group.subject),
            context: context,
            constraints: pw.BoxConstraints(
                maxWidth: subjectWidth - _MergedSubjectBorder.gap));
        return math.max(size.height, (text.y + 4) / group.rows.length);
      }

      return pw.Table(
        border: _MergedSubjectBorder([
          for (final g in groups)
            (subject: subjectText(g.subject), rows: g.rows.length),
        ]),
        columnWidths: {
          0: const pw.FixedColumnWidth(numberWidth),
          for (final (i, f) in flex.indexed) i + 1: pw.FlexColumnWidth(f),
        },
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        children: [
          pw.TableRow(children: [
            for (final title in [
              'Lp.',
              'Podmiot',
              'Osoby uczestniczące',
              'Czas udziału\nw działaniach\nratowniczych**',
              'Uwagi',
            ])
              cell(title, align: center, head: true),
          ]),
          for (final group in groups)
            for (final row in group.rows)
              pw.TableRow(children: [
                cell(row[0], align: center, minHeight: rowHeight(group)),
                pw.SizedBox(),
                cell(row[1]),
                cell(row[2], align: center),
                cell(row[3]),
              ]),
        ],
      );
    });
  }
}

typedef _RowSize = ({double height, double pad});

/// Wóz w tabeli: treść komórki „Podmiot" i wiersze, które obejmuje.
typedef _CrewRows = ({String subject, List<List<String>> rows});

/// Linie tabeli osób z jedną komórką „Podmiot" na wszystkie wiersze zastępu.
///
/// Biblioteka `pdf` nie scala komórek w pionie: linie między osobami tego
/// samego wozu omijają drugą kolumnę, a nazwę rysujemy na jej środku.
class _MergedSubjectBorder extends pw.TableBorder {
  final List<({pw.Widget subject, int rows})> groups;

  /// Miejsce na linie po bokach nazwy.
  static const gap = 6.0;

  const _MergedSubjectBorder(this.groups)
      : super(
          left: const pw.BorderSide(),
          top: const pw.BorderSide(),
          right: const pw.BorderSide(),
          bottom: const pw.BorderSide(),
          verticalInside: const pw.BorderSide(),
        );

  @override
  void paintTable(
    pw.Context context,
    PdfRect box, [
    List<double?>? widths,
    List<double>? heights,
  ]) {
    super.paintTable(context, box, widths, heights);
    final left = box.left + widths![0]!;
    final right = left + widths[1]!;
    final canvas = context.canvas;
    var y = box.top - heights!.first;
    var row = 1;
    for (final group in groups) {
      // Nad wozem linia przez całą tabelę, między jego osobami — z przerwą.
      canvas
        ..moveTo(box.left, y)
        ..lineTo(box.right, y);
      final top = y;
      for (var i = 0; i < group.rows; i++) {
        y -= heights[row++];
        if (i == group.rows - 1) break;
        canvas
          ..moveTo(box.left, y)
          ..lineTo(left, y)
          ..moveTo(right, y)
          ..lineTo(box.right, y);
      }
      canvas
        ..setStrokeColor(PdfColors.black)
        ..setLineWidth(1)
        ..strokePath();
      pw.Widget.draw(
        group.subject,
        context: context,
        constraints: pw.BoxConstraints(maxWidth: right - left - gap),
        offset: PdfPoint((left + right) / 2, (top + y) / 2),
        alignment: pw.Alignment.center,
      );
    }
  }
}
