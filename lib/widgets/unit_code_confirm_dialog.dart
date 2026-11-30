import 'package:flutter/material.dart';

import '../core/theme/osp_theme.dart';

/// Potwierdzenie przepisaniem kodu jednostki — przy decyzjach, których
/// jednym stuknięciem robić nie wolno: przekazanie jednostki i zlecenie jej
/// usunięcia (feature/092). `true` — potwierdzono.
Future<bool> confirmWithUnitCode(
  BuildContext context, {
  required String title,
  required String text,
  required String code,
  required String actionLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _UnitCodeConfirmDialog(
        title: title,
        text: text,
        code: code,
        actionLabel: actionLabel,
      ),
    ) ??
    false;

class _UnitCodeConfirmDialog extends StatefulWidget {
  final String title;
  final String text;
  final String code;
  final String actionLabel;

  const _UnitCodeConfirmDialog({
    required this.title,
    required this.text,
    required this.code,
    required this.actionLabel,
  });

  @override
  State<_UnitCodeConfirmDialog> createState() => _UnitCodeConfirmDialogState();
}

class _UnitCodeConfirmDialogState extends State<_UnitCodeConfirmDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  bool get _codeOk =>
      _code.text.trim().toUpperCase() == widget.code.trim().toUpperCase();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${widget.text}\n\nŻeby potwierdzić, wpisz kod jednostki: '
                '${widget.code}'),
            const SizedBox(height: 8),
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
          onPressed: _codeOk ? () => Navigator.of(context).pop(true) : null,
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}
