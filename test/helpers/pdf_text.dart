import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Teksty z kolejnych stron pliku PDF z biblioteki `pdf` — słowa rozdzielone
/// spacjami, w kolejności rysowania.
///
/// Biblioteka po cichu opuszcza to, co nie mieści się na stronie, więc liczba
/// stron nic nie mówi o tym, czy wydrukowało się wszystko.
List<String> pdfPageTexts(List<int> bytes) =>
    [for (final page in pdfPages(bytes)) page.text];

/// Strony pliku: rozmiar w punktach i tekst.
List<({double width, double height, String text})> pdfPages(List<int> bytes) {
  final raw = latin1.decode(bytes);
  final heads = <int, String>{};
  final streams = <int, Uint8List>{};
  for (final m in RegExp(r'(\d+) 0 obj').allMatches(raw)) {
    final id = int.parse(m[1]!);
    final end = raw.indexOf('endobj', m.end);
    final start = raw.indexOf('stream', m.end);
    if (start < 0 || start > end) {
      heads[id] = raw.substring(m.end, end);
      continue;
    }
    final head = heads[id] = raw.substring(m.end, start);
    final from = start + 'stream'.length + (raw[start + 6] == '\r' ? 2 : 1);
    final length = int.parse(RegExp(r'/Length (\d+)').firstMatch(head)![1]!);
    final data = Uint8List.fromList(bytes.sublist(from, from + length));
    streams[id] = head.contains('/FlateDecode')
        ? Uint8List.fromList(zlib.decode(data))
        : data;
  }

  int? ref(String head, String key) {
    final m = RegExp('$key\\s*\\[?\\s*(\\d+) 0 R').firstMatch(head);
    return m == null ? null : int.parse(m[1]!);
  }

  // Czcionka → znaki jej kodów.
  final fonts = <int, Map<int, int>>{};
  for (final MapEntry(key: id, value: head) in heads.entries) {
    final cmap = ref(head, '/ToUnicode');
    if (cmap == null) continue;
    fonts[id] = {
      for (final m in RegExp(r'<([0-9A-F]{4})> <([0-9A-F]{4,6})>\n')
          .allMatches(latin1.decode(streams[cmap]!)))
        int.parse(m[1]!, radix: 16): int.parse(m[2]!, radix: 16),
    };
  }

  return [
    for (final head in heads.values)
      if (RegExp(r'/Type\s*/Page(?!s)').hasMatch(head))
        () {
          final box = RegExp(r'/MediaBox\s*\[([^\]]+)\]')
              .firstMatch(head)![1]!
              .trim()
              .split(RegExp(r'\s+'))
              .map(double.parse)
              .toList();
          final words = <String>[];
          var font = const <int, int>{};
          final content = ref(head, '/Contents');
          for (final m in RegExp(r'/F(\d+) [\d.]+ Tf|<([0-9a-f]+)>').allMatches(
              content == null ? '' : latin1.decode(streams[content]!))) {
            if (m[1] != null) {
              font = fonts[int.parse(m[1]!)] ?? const {};
              continue;
            }
            final hex = m[2]!;
            words.add(String.fromCharCodes([
              for (var i = 0; i + 4 <= hex.length; i += 4)
                font[int.parse(hex.substring(i, i + 4), radix: 16)] ?? 0xFFFD,
            ]));
          }
          return (
            width: box[2] - box[0],
            height: box[3] - box[1],
            text: words.join(' '),
          );
        }(),
  ];
}
