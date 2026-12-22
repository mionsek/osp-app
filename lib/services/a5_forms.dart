import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Dokąd idzie dokument z formularzami A5.
enum FormTarget {
  /// Drukarka w systemie: po dwa formularze na kartce A4 poziomo, rozcinane
  /// wzdłuż przerywanej linii; ostatni bez pary na lewej połowie kartki.
  print,

  /// Drukarka Bluetooth: pary jak wyżej, a ostatni bez pary na stronie A5 —
  /// o połowę krótszy wydruk.
  bluetooth,

  /// Plik do wysłania (e-mail, „Wyślij"): jeden egzemplarz, każdy formularz
  /// na osobnej stronie A5 (Dawid, 22.12.2026).
  file,
}

/// Jeden formularz: treść od góry i stopka przy dolnej krawędzi strony.
///
/// Funkcje, a nie gotowe widżety, bo biblioteka `pdf` trzyma w widżecie
/// jego położenie — każdy egzemplarz musi dostać własne.
class A5Form {
  final pw.Widget Function() body;
  final pw.Widget Function()? footer;

  const A5Form({required this.body, this.footer});
}

/// Układ potwierdzenia udziału i przekazania mienia na stronach PDF.
class A5Forms {
  A5Forms._();

  /// Połowa kartki A4 poziomo — ten sam rozmiar formularza na każdym wyjściu.
  static final PdfPageFormat pageFormat = PdfPageFormat(
      PdfPageFormat.a4.landscape.width / 2, PdfPageFormat.a4.landscape.height);

  /// [copies] — ile razy każdy formularz; egzemplarze tego samego formularza
  /// są obok siebie. Plik do wysłania ma zawsze jeden.
  static void addPages(
    pw.Document pdf,
    pw.ThemeData theme,
    List<A5Form> forms, {
    required FormTarget target,
    int copies = 1,
  }) {
    if (target == FormTarget.file) {
      for (final form in forms) {
        _single(pdf, theme, form);
      }
      return;
    }
    final slots = [
      for (final form in forms)
        for (var i = 0; i < copies; i++) form,
    ];
    for (var i = 0; i < slots.length; i += 2) {
      final right = i + 1 < slots.length ? slots[i + 1] : null;
      if (right == null && target == FormTarget.bluetooth) {
        _single(pdf, theme, slots[i]);
      } else {
        _pair(pdf, theme, slots[i], right);
      }
    }
  }

  static void _single(pw.Document pdf, pw.ThemeData theme, A5Form form) {
    pdf.addPage(pw.Page(
      pageFormat: pageFormat,
      theme: theme,
      margin: pw.EdgeInsets.zero,
      build: (_) => _fitted(form),
    ));
  }

  static void _pair(
      pw.Document pdf, pw.ThemeData theme, A5Form left, A5Form? right) {
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      theme: theme,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Expanded(child: _fitted(left)),
          pw.Container(
            width: 0,
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                left: pw.BorderSide(width: 0.5, style: pw.BorderStyle.dashed),
              ),
            ),
          ),
          pw.Expanded(child: right == null ? pw.SizedBox() : _fitted(right)),
        ],
      ),
    ));
  }

  static const _margin = pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14);

  static pw.Widget _column(A5Form form, {required bool fill}) => pw.Column(
        mainAxisSize: fill ? pw.MainAxisSize.max : pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          form.body(),
          if (fill) pw.Spacer(),
          if (form.footer != null) form.footer!(),
        ],
      );

  static double _naturalHeight(
          A5Form form, pw.Context context, double width) =>
      pw.Widget.measure(_column(form, fill: false),
              context: context,
              constraints: pw.BoxConstraints.tightFor(width: width))
          .y;

  /// Układa formularze, sprawdzając, co zmieści się na stronie bez
  /// pomniejszania. Wysokość zna dopiero biblioteka przy składaniu strony,
  /// więc [choose] działa na stronie próbnej, której nikt nie drukuje.
  static Future<T> arrange<T>(
    pw.ThemeData theme,
    T Function(bool Function(A5Form form) fits) choose,
  ) async {
    late T result;
    final trial = pw.Document()
      ..addPage(pw.Page(
        pageFormat: pageFormat,
        theme: theme,
        margin: pw.EdgeInsets.zero,
        build: (context) {
          final width = pageFormat.width - _margin.horizontal;
          final height = pageFormat.height - _margin.vertical;
          result = choose(
              (form) => _naturalHeight(form, context, width) <= height);
          return pw.SizedBox();
        },
      ));
    await trial.save();
    return result;
  }

  /// Formularz na całej wysokości strony, a gdy się nie mieści — pomniejszony.
  ///
  /// Bez tego biblioteka `pdf` po cichu opuszcza to, co wystaje poza stronę:
  /// do 1.10.1 przy 22 osobach z potwierdzenia znikała cała tabela nazwisk.
  static pw.Widget _fitted(A5Form form) => pw.Padding(
        padding: _margin,
        child: pw.LayoutBuilder(builder: (context, constraints) {
          final width = constraints!.maxWidth, height = constraints.maxHeight;
          final natural = _naturalHeight(form, context, width);
          if (natural <= height) return _column(form, fill: true);
          // Szerszy układ pomniejszony do strony: przy tej skali każda linia
          // mieści więcej tekstu, więc wysokość na pewno wystarczy.
          return pw.FittedBox(
            alignment: pw.Alignment.topCenter,
            child: pw.SizedBox(
                width: width * natural / height, child: _column(form, fill: false)),
          );
        }),
      );
}
