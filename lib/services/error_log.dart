import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// Dziennik błędów na telefonie — do zgłoszenia problemu (fix/087).
///
/// Wcześniej błędy szły tylko do `debugPrint`, więc przy zgłoszeniu
/// z prawdziwego telefonu nie było czego obejrzeć. Teraz ostatnie
/// [kept] błędów zostaje w pamięci aplikacji. Nic nie wychodzi z telefonu
/// samo — dziennik trafia tylko do treści e-maila „Zgłoś problem", który
/// użytkownik sam wysyła i może przed wysłaniem poprawić.
///
/// Usuwa go „Wyloguj i usuń dane" razem z danymi jednostki (komunikaty
/// błędów synchronizacji zawierają adres konta).
class ErrorLog {
  ErrorLog._();

  static const String key = 'errorLog';

  /// Ile ostatnich wpisów pamiętamy.
  static const int kept = 30;

  /// Najdłuższy zapisany komunikat — dziennik ma się zmieścić w e-mailu.
  static const int _maxMessage = 400;

  static Box? _box() {
    try {
      return Hive.isBoxOpen('settings') ? Hive.box('settings') : null;
    } catch (_) {
      return null;
    }
  }

  /// Zapisuje błąd. Nie rzuca — dziennik nie może sam stać się błędem.
  static Future<void> record(String source, Object error,
      [StackTrace? stack]) async {
    debugPrint('$source: $error');
    final box = _box();
    if (box == null) return;
    try {
      var message = '$error'.replaceAll('\n', ' ');
      if (message.length > _maxMessage) {
        message = '${message.substring(0, _maxMessage)}…';
      }
      final where = stack == null
          ? ''
          : stack.toString().split('\n').firstWhere(
                (l) => l.contains('package:osp_app'),
                orElse: () => '',
              ).trim();
      final entry = [
        DateTime.now().toIso8601String().substring(0, 19),
        source,
        message,
        if (where.isNotEmpty) where,
      ].join(' | ');
      final list = entries();
      await box.put(key, [...list.skip(list.length >= kept ? list.length - kept + 1 : 0), entry]);
    } catch (_) {}
  }

  /// Wpisy od najstarszego.
  static List<String> entries() {
    final raw = _box()?.get(key);
    if (raw is! List) return const [];
    return [for (final e in raw) '$e'];
  }

  /// Ostatnie [count] wpisów do treści e-maila — najnowsze pierwsze.
  static String forReport({int count = 10}) {
    final list = entries();
    if (list.isEmpty) return '';
    return list.reversed.take(count).join('\n');
  }
}
