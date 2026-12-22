import '../../core/utils/bottom_inset.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/a5_forms.dart';
import '../../services/report_numbers.dart';
import '../../services/report_mail.dart';
import '../../services/report_pdf.dart';
import '../../widgets/action_strip.dart';
import '../../widgets/bluetooth_printer_picker.dart';
import '../../widgets/copies_setting.dart';
import '../../widgets/report_send.dart';
import '../../widgets/upload_status.dart';
import '../../core/theme/osp_theme.dart';
import '../../core/utils/time_format.dart';
import '../../widgets/navigation.dart';

class ReportDetailScreen extends ConsumerWidget {
  final String reportId;
  const ReportDetailScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseServiceProvider);
    // Po zmianie numeru albo po pobraniu nowszej wersji z serwera.
    ref.watch(reportsProvider);
    final report = db.getReport(reportId);
    final firefighters = ref.watch(firefightersProvider);
    final vehicles = ref.watch(vehiclesProvider);
    final config = ref.watch(unitConfigProvider);

    if (report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Raport')),
        body: const Center(child: Text('Nie znaleziono raportu')),
      );
    }

    Firefighter? findFF(String? id) {
      if (id == null || id.isEmpty) return null;
      return firefighters.where((f) => f.id == id).firstOrNull;
    }


    // Cudze raporty poprawia i usuwa tylko administrator — autor zawsze może
    // zmienić swój własny.
    final canEdit =
        ref.watch(syncStateProvider).canEditDocument(report.createdBy);

    Future<Uint8List> bluetoothPdf() => ReportPdf.bytes(
        report, config, firefighters, vehicles,
        target: FormTarget.bluetooth);

    return Scaffold(
      appBar: AppBar(
        title: Text('Wyjazd ${report.reportNumber}'),
        actions: const [HomeButton()],
        bottom: ActionStrip([
          StripAction(
            icon: Icons.print,
            label: 'Drukuj',
            tooltip: printTooltip(config.reportCopies),
            onPressed: () =>
                ReportPdf.generateAndPrint(
                    report, config, firefighters, vehicles),
          ),
          StripAction(
            icon: Icons.bluetooth,
            label: 'Bluetooth',
            tooltip: bluetoothTooltip(config),
            onPressed: () => printOnBluetoothPrinter(context, ref, bluetoothPdf),
            onLongPress: () => printOnBluetoothPrinter(
                context, ref, bluetoothPdf,
                choosePrinter: true),
          ),
          StripAction(
            icon: Icons.share,
            label: 'Wyślij',
            tooltip: 'Udostępnij / wyślij (PDF)',
            onPressed: () => sendReport(
              context,
              config: config,
              email: () =>
                  ReportMail.send(report, config, firefighters, vehicles),
              share: () => ReportPdf.generateAndShare(
                  report, config, firefighters, vehicles),
            ),
          ),
          if (canEdit) ...[
            StripAction(
              icon: Icons.edit,
              label: 'Edytuj',
              onPressed: () => context.push('/reports/edit/${report.id}'),
            ),
            StripAction(
              icon: Icons.delete,
              label: 'Usuń',
              danger: true,
              onPressed: () => _confirmDelete(context, ref, report),
            ),
          ],
        ]),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + context.bottomInset()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UploadStatusBanner(
              subject: 'Wyjazd',
              pending: ref.watch(reportsAwaitingUploadProvider).contains(report.id),
            ),
            _DuplicateNumberNotice(report: report),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Row('Nr ewidencyjny', report.reportNumber),
                    _Row('Data',
                        TimeFormat.date(report.date)),
                    _Row(
                      'Godziny',
                      TimeFormat.span(report.departureTime, report.returnTime),
                    ),
                    _Row(
                      'Adres',
                      [report.addressLocality, report.addressStreet]
                          .where((s) => s.isNotEmpty)
                          .join(', '),
                    ),
                    _Row(
                      'Zagrożenie',
                      [report.threatCategory, report.threatSubtype]
                          .where((s) => s != null && s.isNotEmpty)
                          .join(' → '),
                    ),
                    _Row('Pojazdy', '${report.vehicleCount}'),
                    _Row('Ratownicy', '${report.totalFirefighters}'),
                    // Konto, z którego wyjazd zapisano — tylko na ekranie,
                    // nie na wydruku. Bez logowania autora nie ma. Na
                    // wspólnym koncie jednostki adres nie mówi, kto to był.
                    if (report.enteredById != null) ...[
                      _Row('Wpisał',
                          findFF(report.enteredById)?.lastNameFirst ?? '—'),
                      if (report.createdBy.isNotEmpty)
                        _Row('Konto', report.createdBy),
                    ] else if (report.createdBy.isNotEmpty)
                      _Row('Dodał', report.createdBy),
                    if (report.notes != null && report.notes!.isNotEmpty)
                      _Row('Uwagi', report.notes!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            ...report.crewAssignments.map((crew) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.fire_truck,
                                color: OspTheme.sectionVehicles),
                            const SizedBox(width: 8),
                            Text(crew.vehicleName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                        ),
                        // Własne godziny zastępu (feature/090).
                        if (crew.hasOwnTimes)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                                'Godziny: ${TimeFormat.span(report.departureOf(crew), report.returnOf(crew))}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                        const Divider(),
                        if (crew.driverId != null)
                          _Row('🚗 Kierowca',
                              findFF(crew.driverId)?.lastNameFirst ?? '—'),
                        if (crew.commanderId != null)
                          _Row('🎖️ Dowódca',
                              findFF(crew.commanderId)?.lastNameFirst ?? '—'),
                        ...crew.crewMemberIds
                            .where((id) => id.isNotEmpty)
                            .map((id) => _Row(
                                '   Ratownik', findFF(id)?.lastNameFirst ?? '—')),
                      ],
                    ),
                  ),
                )),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.go('/reports'),
              icon: const Icon(Icons.list),
              label: const Text('Lista wyjazdów'),
            ),
            TextButton.icon(
              onPressed: () => goHome(context),
              icon: const Icon(Icons.home),
              label: const Text('Wróć do menu głównego'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Report report) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń raport'),
        content: Text(
            'Czy na pewno chcesz usunąć raport ${report.reportNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: OspTheme.danger),
            onPressed: () {
              ref.read(reportsProvider.notifier).delete(report.id);
              Navigator.pop(ctx);
              context.go('/reports');
            },
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: TextStyle(
                    color: Colors.grey[600], fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// Ten sam numer ma inny wyjazd — zwykle dwa telefony nadały go w tych
/// samych minutach, zanim któryś wysłał swój wyjazd na serwer.
///
/// Wcześniej było o tym tylko 6 sekund paska na ekranie głównym.
class _DuplicateNumberNotice extends ConsumerWidget {
  final Report report;
  const _DuplicateNumberNotice({required this.report});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reportsProvider);
    final db = ref.watch(databaseServiceProvider);
    final others = db.reportsWithNumber(report.reportNumber, exceptId: report.id);
    if (others.isEmpty) return const SizedBox.shrink();

    final canEdit =
        ref.watch(syncStateProvider).canEditDocument(report.createdBy);
    final next = db.nextReportNumberFor(report.reportNumber,
        fallbackYear: report.year);

    // Dwa raporty z tej samej akcji — tu automat numeru nie zmienia.
    final sameIncident =
        others.any((o) => ReportNumbers.looksLikeSameIncident(o, report));

    String describe(Report r) => [
          '${TimeFormat.date(r.date)} ${TimeFormat.hhmm(r.departureTime)}',
          [r.addressLocality, r.threatCategory]
              .where((s) => s.isNotEmpty)
              .join(' — '),
          if (r.createdBy.isNotEmpty) 'z konta ${r.createdBy}',
        ].join(', ');

    return Card(
      color: OspTheme.attentionSurface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber, color: OspTheme.attention),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sameIncident
                        ? 'Ten sam wyjazd zapisany dwa razy?'
                        : 'Numer ${report.reportNumber} ma też inny wyjazd',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: OspTheme.attention,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (sameIncident)
              Text('Numer ${report.reportNumber} ma też wyjazd z tego samego '
                  'dnia i podobnej godziny:'),
            for (final r in others) Text('• ${describe(r)}'),
            const SizedBox(height: 8),
            Text(
              [
                sameIncident
                    ? 'Jeśli to ta sama akcja, usuń jeden z wyjazdów '
                        '(„Usuń" pod tytułem ekranu). Jeśli to różne '
                        'wyjazdy, nadaj temu nowy numer.'
                    : 'Późniejszy z wyjazdów dostanie nowy numer sam, przy '
                        'synchronizacji telefonu, z którego go dodano.',
                if (!canEdit)
                  'Numer tego wyjazdu może zmienić jego autor albo '
                      'administrator.',
              ].join(' '),
            ),
            if (canEdit) ...[
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => _renumber(context, ref, next),
                child: Text('Nadaj temu wyjazdowi numer $next'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _renumber(
      BuildContext context, WidgetRef ref, String next) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Zmienić numer na $next?'),
        content: Text(
          'Wyjazd ${report.reportNumber} dostanie numer $next — także na '
          'serwerze jednostki i u pozostałych członków. Jeśli był już '
          'wydrukowany, popraw numer na wydruku.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Zmień numer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final number =
        await ref.read(reportsProvider.notifier).assignNextNumber(report);
    messenger.showSnackBar(SnackBar(
      content: Text('Wyjazd ma teraz numer $number.'),
      backgroundColor: OspTheme.success,
    ));
  }
}
