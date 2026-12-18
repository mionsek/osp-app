import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Okna z polem tekstowym muszą się przewijać (fix/104).
///
/// Pole tekstowe otwiera klawiaturę; na telefonie 360×740 okno „Zaproś do
/// jednostki” przestawało się mieścić, dół treści był ucięty i pola
/// „Wspólne urządzenie jednostki” nie dało się zaznaczyć (Dawid
/// 18.12.2026). `AlertDialog` sam niczego nie przewija — potrzebne jest
/// `scrollable: true` albo własny `SingleChildScrollView` w treści.
void main() {
  test('każde okno z polem tekstowym ma przewijanie', () {
    final missing = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final source = file.readAsStringSync();
      for (final match in RegExp(r'AlertDialog\(').allMatches(source)) {
        // Treść okna: od `AlertDialog(` do przycisków.
        final rest = source.substring(match.start);
        final actions = rest.indexOf('actions:');
        final body = rest.substring(0, actions > 0 ? actions : rest.length);
        final hasField = body.contains('TextField(') ||
            body.contains('TextFormField(');
        final scrolls = body.contains('scrollable: true') ||
            body.contains('SingleChildScrollView(');
        if (hasField && !scrolls) {
          final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
          missing.add('${file.path}:$line');
        }
      }
    }
    expect(missing, isEmpty);
  });
}
