import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/core/utils/app_version.dart';

/// Porównanie wersji do wymuszenia aktualizacji (feature/099).
void main() {
  test('liczbowo po częściach, nie jak tekst', () {
    expect(AppVersion.isOlder('1.9.19', '1.10.0'), isTrue);
    expect(AppVersion.isOlder('1.10.0', '1.9.19'), isFalse);
    expect(AppVersion.isOlder('1.10.0', '1.10.1'), isTrue);
    expect(AppVersion.isOlder('1.10.1', '1.10.0'), isFalse);
    expect(AppVersion.isOlder('2.0.0', '1.99.99'), isFalse);
  });

  test('ta sama wersja nie jest starsza; brakujące części to zera', () {
    expect(AppVersion.isOlder('1.10.0', '1.10.0'), isFalse);
    expect(AppVersion.isOlder('1.10', '1.10.0'), isFalse);
    expect(AppVersion.isOlder('1.10', '1.10.1'), isTrue);
  });

  test('dopiski po numerze bez znaczenia', () {
    expect(AppVersion.isOlder('1.10.0 (test)', '1.10.0'), isFalse);
    expect(AppVersion.isOlder('1.10.0 (test)', '1.11.0'), isTrue);
    expect(AppVersion.isOlder('1.10.0+45', '1.10.0'), isFalse);
    expect(AppVersion.isOlder('1.10.0', ' 1.11.0 '), isTrue);
  });

  test('nieczytelna wersja niczego nie blokuje', () {
    expect(AppVersion.isOlder('', '1.10.0'), isFalse,
        reason: 'wersja telefonu nieznana');
    expect(AppVersion.isOlder('1.10.0', ''), isFalse);
    expect(AppVersion.isOlder('1.10.0', 'nowa'), isFalse);
    expect(AppVersion.isOlder('1.10.0', 'v1.11'), isFalse);
  });
}
