import 'package:flutter/services.dart';

import '../core/utils/time_format.dart';
import '../models/models.dart';
import 'report_pdf.dart';

/// Odbiorcy raportu z Ustawień → Jednostka (feature/108): stanowisko
/// kierowania (PSK/MSK) i dodatkowi odbiorcy, np. gmina.
class ReportRecipients {
  ReportRecipients._();

  /// Dawid 18.12.2026: „z limitem (np. 5, bo nikt raczej nie będzie
  /// potrzebował więcej)”.
  static const maxExtra = 5;

  static final _email = RegExp(r'^[^@\s,;]+@[^@\s,;]+\.[^@\s,;]+$');

  static bool isEmail(String s) => _email.hasMatch(s.trim());

  /// Adresy wpisane po przecinku — średnik i odstęp też rozdzielają.
  static List<String> split(String raw) => raw
      .split(RegExp(r'[,;\s]+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  /// Postać do zapisu: bez powtórzeń, oddzielone przecinkiem i odstępem.
  static String normalize(String raw) {
    final seen = <String>{};
    return split(raw).where((e) => seen.add(e.toLowerCase())).join(', ');
  }

  static String? validatePsk(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty || isEmail(v)) return null;
    return 'To nie wygląda na adres e-mail';
  }

  static String? validateExtra(String? value) {
    final list = split(normalize(value ?? ''));
    for (final e in list) {
      if (!isEmail(e)) return 'Niepoprawny adres: $e';
    }
    if (list.length > maxExtra) return 'Najwyżej $maxExtra adresów';
    return null;
  }

  /// Stanowisko kierowania jako główny odbiorca, pozostali „do wiadomości”.
  /// Bez adresu stanowiska — wszyscy dodatkowi jako główni.
  static ({List<String> to, List<String> cc}) of(UnitConfig config) {
    final psk = config.pskEmail.trim();
    final extra = split(config.extraEmails).where(isEmail).toList();
    if (psk.isEmpty) return (to: extra, cc: const <String>[]);
    return (
      to: [psk],
      cc: extra.where((e) => e.toLowerCase() != psk.toLowerCase()).toList(),
    );
  }
}

/// Raport z wyjazdu e-mailem: program pocztowy telefonu z gotowymi
/// odbiorcami, tematem, treścią i PDF w załączniku. Wysyła strażak — sam
/// przegląda wiadomość i naciska „Wyślij”.
class ReportMail {
  ReportMail._();

  static const _channel = MethodChannel('pl.osp.osp_app/email');

  /// „Wyjazd 12/2026 – OSP Kielno – 18.12.2026 – Pożar” (Dawid 18.12.2026:
  /// „taki temat, jak zaproponowałeś, jest ok”).
  static String subject(Report report, UnitConfig config) => [
        'Wyjazd ${report.reportNumber}',
        config.fullName.trim(),
        TimeFormat.date(report.date),
        report.threatCategory.trim(),
      ].where((part) => part.isNotEmpty).join(' – ');

  static String body(
      Report report, UnitConfig config, List<Firefighter> firefighters) {
    final place = [
      report.addressLocality,
      report.addressStreet,
      report.addressDescription,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(', ');
    final threat = [
      report.threatCategory,
      report.threatSubtype ?? '',
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(': ');
    final vehicles = report.crewAssignments
        .map((a) => '${a.vehicleName} (${a.allAssignedIds.length} os.)')
        .join(', ');
    final commanderId = report.operationCommanderId;
    final commander = commanderId == null
        ? null
        : firefighters.where((f) => f.id == commanderId).firstOrNull;

    return [
      'Potwierdzenie udziału w działaniu ratowniczym — w załączniku (PDF).',
      '',
      'Wyjazd: ${report.reportNumber}',
      'Jednostka: ${config.fullName.trim()}',
      'Data: ${TimeFormat.date(report.date)}, '
          '${TimeFormat.span(report.departureTime, report.returnTime)}',
      if (place.isNotEmpty) 'Miejsce: $place',
      if (threat.isNotEmpty) 'Zagrożenie: $threat',
      if (vehicles.isNotEmpty) 'Pojazdy: $vehicles',
      if (commander != null) 'Kierujący działaniem: ${commander.fullName}',
      '',
      'Wysłano z aplikacji Raporty OSP',
    ].join('\n');
  }

  /// `false` — w telefonie nie ma programu pocztowego.
  static Future<bool> send(Report report, UnitConfig config,
      List<Firefighter> firefighters, List<Vehicle> vehicles) async {
    final recipients = ReportRecipients.of(config);
    final ok = await _channel.invokeMethod<bool>('compose', {
      'to': recipients.to,
      'cc': recipients.cc,
      'subject': subject(report, config),
      'body': body(report, config, firefighters),
      'pdf': await ReportPdf.bytes(report, config, firefighters, vehicles),
      'fileName': ReportPdf.fileName(report),
    });
    return ok ?? false;
  }
}
