import 'package:flutter/material.dart';

import '../core/theme/osp_theme.dart';

/// „Usuń konto" na wspólnym urządzeniu jednostki (np. tablecie w wozie) —
/// zamiast usuwania wyjaśnienie, kto i jak może to zrobić.
///
/// Tablet trzyma każdy, kto jedzie wozem, a kod jednostki widać w jego
/// Ustawieniach. Na koncie założyciela usunięcie konta usunęłoby całą
/// jednostkę (Dawid, 29.11.2026: „co, jak założyciel nie ma już uprawnień
/// administratora, bo jest kontem wspólnym?").
Future<void> showSharedDeviceDeletionInfo(
  BuildContext context, {
  required bool founder,
}) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: const Text('Wspólne urządzenie'),
    content: Text(
      'To wspólne urządzenie jednostki — konta nie usuwa się z niego, '
      'bo korzysta z niego każdy, kto jedzie wozem.\n\n'
      '${founder ? 'To konto założyło jednostkę: jego usunięcie usunęłoby '
                'całą jednostkę. ' : ''}'
      'Administrator na własnym koncie może w Ustawieniach → Członkowie '
      'jednostki, w menu przy tym koncie, '
      '${founder ? 'wyłączyć „Wspólne urządzenie" — dopiero wtedy konto da '
                'się usunąć.' : 'odebrać mu dostęp albo wyłączyć „Wspólne '
                'urządzenie".'}',
    ),
    actions: [
      ElevatedButton(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('Rozumiem'),
      ),
    ],
  ),
);

/// Potwierdzenie usunięcia konta (Google Play, art. 17 RODO, docs/085).
///
/// Założyciel usuwa razem z kontem całą jednostkę — u wszystkich jej
/// członków — więc musi przepisać kod jednostki, żeby nie zrobić tego
/// jednym stuknięciem.
Future<bool> confirmDeleteAccount(
  BuildContext context, {
  required String email,
  String? unitName,
  String? unitCode,
  required bool isOwner,
  bool lastPersonalAdmin = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteAccountDialog(
        email: email,
        unitName: unitName,
        unitCode: unitCode,
        isOwner: isOwner,
        lastPersonalAdmin: lastPersonalAdmin,
      ),
    ) ??
    false;

class _DeleteAccountDialog extends StatefulWidget {
  final String email;
  final String? unitName;
  final String? unitCode;
  final bool isOwner;

  /// Jedyny administrator na własnym koncie przy wspólnym koncie
  /// założyciela ([SyncState.isLastPersonalAdmin], fix/091).
  final bool lastPersonalAdmin;

  const _DeleteAccountDialog({
    required this.email,
    required this.unitName,
    required this.unitCode,
    required this.isOwner,
    this.lastPersonalAdmin = false,
  });

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  bool get _codeOk =>
      _code.text.trim().toUpperCase() ==
      (widget.unitCode ?? '').trim().toUpperCase();

  @override
  Widget build(BuildContext context) {
    final unit = widget.unitName == null || widget.unitName!.trim().isEmpty
        ? 'jednostki'
        : 'jednostki „${widget.unitName}"';
    final ownerDeletesUnit = widget.isOwner && widget.unitCode != null;

    final String text;
    if (ownerDeletesUnit) {
      text =
          'Założyłeś $unit. Usunięcie konta usunie z serwera całą '
          'jednostkę — wyjazdy, przekazania mienia, ewidencję, listy '
          'i członków — u wszystkich jej członków. Tego nie da się cofnąć.\n\n'
          'Jeśli jednostka ma działać dalej, nie usuwaj konta — napisz na '
          'raporty.osp@gmail.com.\n\n'
          'Żeby potwierdzić, wpisz kod jednostki: ${widget.unitCode}';
    } else if (widget.unitCode != null) {
      text =
          'Konto ${widget.email} zostanie usunięte z serwera aplikacji, '
          'a telefon odłączony od $unit i wyczyszczony z jej danych.\n\n'
          'Wyjazdy, przekazania i przejazdy, które dodałeś, zostają '
          'w jednostce — należą do niej. Tego nie da się cofnąć.'
          '${widget.lastPersonalAdmin ? '\n\nJesteś jedynym administratorem '
              'na własnym koncie — po usunięciu uprawnienia administratora '
              'wrócą na wspólne konto jednostki (tablet). Najpierw nadaj je '
              'komuś innemu w Ustawieniach → Członkowie jednostki.' : ''}';
    } else {
      text =
          'Konto ${widget.email} zostanie usunięte z serwera aplikacji. '
          'Tego nie da się cofnąć.';
    }

    return AlertDialog(
      title: Text(
        ownerDeletesUnit ? 'Usunąć konto i jednostkę?' : 'Usunąć konto?',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: const TextStyle(fontSize: 14)),
            if (ownerDeletesUnit)
              TextField(
                controller: _code,
                decoration: const InputDecoration(labelText: 'Kod jednostki'),
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) => setState(() {}),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Anuluj'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: OspTheme.danger,
            foregroundColor: Colors.white,
          ),
          onPressed: ownerDeletesUnit && !_codeOk
              ? null
              : () => Navigator.of(context).pop(true),
          child: Text(
            ownerDeletesUnit ? 'Usuń konto i jednostkę' : 'Usuń konto',
          ),
        ),
      ],
    );
  }
}
