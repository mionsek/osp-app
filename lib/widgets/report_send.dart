import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/report_mail.dart';

enum _SendChoice { email, share }

/// „Wyślij” przy raporcie z wyjazdu (feature/108). Gdy jednostka ma adresy
/// do wysyłki raportu (Ustawienia → Jednostka), najpierw wybór: e-mail do
/// nich albo zwykłe udostępnianie PDF. Bez adresów — od razu udostępnianie,
/// jak dotąd.
///
/// [email] zwraca `false`, gdy w telefonie nie ma programu pocztowego —
/// wtedy zostaje udostępnianie.
Future<void> sendReport(
  BuildContext context, {
  required UnitConfig config,
  required Future<bool> Function() email,
  required Future<void> Function() share,
}) async {
  final recipients = ReportRecipients.of(config);
  if (recipients.to.isEmpty) return share();

  final messenger = ScaffoldMessenger.of(context);
  final choice = await showModalBottomSheet<_SendChoice>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Wyślij raport',
                style: Theme.of(ctx).textTheme.titleMedium),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(config.pskEmail.trim().isEmpty
                ? 'E-mail do odbiorców jednostki'
                : 'E-mail do stanowiska kierowania'),
            subtitle: Text([
              'Do: ${recipients.to.join(', ')}',
              if (recipients.cc.isNotEmpty) 'DW: ${recipients.cc.join(', ')}',
            ].join('\n')),
            onTap: () => Navigator.pop(ctx, _SendChoice.email),
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Udostępnij inaczej'),
            subtitle: const Text('Komunikator, Dysk, inny adres…'),
            onTap: () => Navigator.pop(ctx, _SendChoice.share),
          ),
        ],
      ),
    ),
  );
  if (choice == null) return;
  if (choice == _SendChoice.share) return share();

  bool opened;
  try {
    opened = await email();
  } catch (e) {
    messenger.showSnackBar(
        SnackBar(content: Text('Nie udało się przygotować e-maila: $e')));
    return;
  }
  if (!opened) {
    messenger.showSnackBar(const SnackBar(
        content: Text('W telefonie nie ma programu pocztowego — wybierz, '
            'czym wysłać raport.')));
    await share();
  }
}
