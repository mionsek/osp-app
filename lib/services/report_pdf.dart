import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../core/utils/file_names.dart';
import '../models/models.dart';
import 'a5_forms.dart';
import 'pdf_output.dart';
import '../core/utils/time_format.dart';

/// „Potwierdzenie udziału sił i środków podmiotu ratowniczego w działaniu
/// ratowniczym" — formularz KP PSP w formacie A5.
///
/// Osobna karta dla każdego wozu (Dawid, 22.12.2026): z godzinami i obsadą
/// tylko tego zastępu, więc zawsze mieści się na stronie, a wóz zwolniony
/// wcześniej może mieć ją podpisaną przed końcem akcji. Suma kart zgadza się
/// z całą akcją, bo każda liczy jeden pojazd i swoich ratowników.
class ReportPdf {
  ReportPdf._();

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

  /// Wiersze tabeli osób na karcie zastępu [crew]: Lp., osoba z funkcją, czas
  /// udziału, uwagi.
  ///
  /// Czas udziału każdej osoby to godziny jej zastępu (feature/090) — z niego
  /// liczy się ekwiwalent.
  static List<List<String>> participantRows(
      Report report, CrewAssignment crew, List<Firefighter> allFirefighters) {
    final time =
        TimeFormat.range(report.departureOf(crew), report.returnOf(crew));
    final rows = <List<String>>[];
    for (final id in crew.allAssignedIds) {
      final ff = _findFF(id, allFirefighters);
      if (ff == null) continue;

      String role = '';
      if (id == crew.driverId) role = 'Kierowca';
      if (id == crew.commanderId) role = 'Dowódca';

      rows.add([
        '${rows.length + 1}',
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

    // Karta jednego zastępu; [crew] null — wyjazd bez pojazdów, karta
    // z pustą tabelą i godzinami całej akcji.
    A5Form card(CrewAssignment? crew, int number, int count) {
      // Data wyjazdu wozu: zastęp zadysponowany po północy — następny dzień.
      final departure = crew == null
          ? report.departureTime
          : report.departureOf(crew);
      final returned =
          crew == null ? report.returnTime : report.returnOf(crew);
      final dateStr = TimeFormat.date(
          crew?.departureTime == null ? report.date : departure);
      final depTime = TimeFormat.hhmm(departure);
      final retTime = returned == null ? '—' : TimeFormat.hhmm(returned);
      final people = crew?.allAssignedIds.toSet().length ?? 0;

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
                    // Żeby karta drugiego wozu nie wyglądała na drugi
                    // egzemplarz tej samej (Dawid, 22.12.2026).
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
            _table(
              crew == null ? '' : subject(crew, vehicles),
              crew == null
                  ? const []
                  : participantRows(report, crew, allFirefighters),
            ),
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
                    '${crew == null ? 0 : 1}',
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

    final crews = report.crewAssignments;
    A5Forms.addPages(
      pdf,
      pageTheme,
      crews.isEmpty
          ? [card(null, 1, 1)]
          : [
              for (var i = 0; i < crews.length; i++)
                card(crews[i], i + 1, crews.length),
            ],
      target: target,
      copies: config.reportCopies,
    );

    return pdf;
  }

  /// Tabela osób. „Podmiot" to jedna komórka na całą wysokość tabeli — na
  /// karcie jest tylko jeden wóz, więc jego nazwa nie powtarza się przy
  /// każdej osobie.
  static pw.Widget _table(String subject, List<List<String>> people) {
    pw.Widget cell(String text,
            {pw.Alignment align = pw.Alignment.centerLeft,
            bool head = false}) =>
        pw.Container(
          constraints: const pw.BoxConstraints(minHeight: 18),
          alignment: align,
          // „Lp." z odstępami z boku łamało się na dwie linie.
          padding: text == 'Lp.' ? null : const pw.EdgeInsets.all(5),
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
    return pw.Table(
      border: _MergedSubjectBorder(pw.Text(
        subject,
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 8),
      )),
      columnWidths: const {
        0: pw.FixedColumnWidth(18),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(3),
        3: pw.FlexColumnWidth(2),
        4: pw.FlexColumnWidth(1.5),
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
        for (final row in [
          ...people,
          // Puste wiersze dopełniające tabelę — jak na papierowym formularzu.
          for (var i = people.length; i < 10; i++) const ['', '', '', ''],
        ])
          pw.TableRow(children: [
            cell(row[0], align: center),
            pw.SizedBox(),
            cell(row[1]),
            cell(row[2], align: center),
            cell(row[3]),
          ]),
      ],
    );
  }
}

/// Linie tabeli osób z jedną komórką „Podmiot" na wszystkie wiersze.
///
/// Biblioteka `pdf` nie scala komórek w pionie: linie między osobami omijają
/// drugą kolumnę, a [subject] rysujemy na jej środku.
class _MergedSubjectBorder extends pw.TableBorder {
  final pw.Widget subject;

  const _MergedSubjectBorder(this.subject)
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
    final underHeader = box.top - heights!.first;
    final canvas = context.canvas
      ..moveTo(box.left, underHeader)
      ..lineTo(box.right, underHeader);
    var y = underHeader;
    for (final height in heights.sublist(1, heights.length - 1)) {
      y -= height;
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
      subject,
      context: context,
      constraints: pw.BoxConstraints(maxWidth: right - left - 6),
      offset: PdfPoint((left + right) / 2, (underHeader + box.bottom) / 2),
      alignment: pw.Alignment.center,
    );
  }
}
