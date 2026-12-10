/// Porównywanie wersji aplikacji, np. „1.10.0” z „1.9.19” — liczbowo
/// po kolejnych częściach, a nie jak tekst (tekstowo „1.10” < „1.9”).
///
/// Dopiski po numerze nie mają znaczenia: „1.10.0+45”, „1.10.0 (test)”.
class AppVersion {
  AppVersion._();

  /// Części numeru; `null`, gdy tekst nie zaczyna się od numeru wersji.
  static List<int>? _parts(String version) {
    final match = RegExp(r'^\s*(\d+(?:\.\d+)*)').firstMatch(version);
    if (match == null) return null;
    return match.group(1)!.split('.').map(int.parse).toList();
  }

  /// Czy [current] jest starsza niż [minimum]. Nieczytelna któraś z nich —
  /// `false`: pomyłka w konsoli nie może zablokować wszystkich telefonów.
  static bool isOlder(String current, String minimum) {
    final a = _parts(current);
    final b = _parts(minimum);
    if (a == null || b == null) return false;
    for (var i = 0; i < a.length || i < b.length; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x < y;
    }
    return false;
  }
}
