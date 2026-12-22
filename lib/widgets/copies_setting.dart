import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/polish_text.dart';
import '../models/models.dart';
import '../providers/providers.dart';

/// Opis przycisku „Drukuj Wi-Fi" po przytrzymaniu — z liczbą egzemplarzy.
String printTooltip(int copies) => 'Drukuj ($copies '
    '${PolishText.plural(copies, one: 'egzemplarz', few: 'egzemplarze', many: 'egzemplarzy')})';

/// Ustawienia → Drukowanie: wozy na jednej karcie wyjazdu albo na osobnych
/// oraz ile egzemplarzy wychodzi na papier, osobno dla wyjazdu i przekazania
/// mienia (Dawid, 22.12.2026). Ustawienia telefonu — nie idą na serwer.
class CopiesSetting extends ConsumerWidget {
  const CopiesSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(unitConfigProvider);
    Future<void> save(UnitConfig changed) =>
        ref.read(unitConfigProvider.notifier).save(changed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Kilka wozów na wyjeździe',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          config.separateCrewCards
              ? 'Każdy wóz ma swoją kartę potwierdzenia, z własnymi godzinami '
                  'i obsadą.'
              : 'Wszystkie wozy na jednej karcie potwierdzenia, przy każdej '
                  'osobie godziny jej wozu. Gdy się nie zmieszczą, powstanie '
                  'druga karta.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Jedna karta')),
            ButtonSegment(value: true, label: Text('Osobne karty')),
          ],
          selected: {config.separateCrewCards},
          onSelectionChanged: (s) =>
              save(config.copyWith(separateCrewCards: s.single)),
        ),
        const SizedBox(height: 8),
        Text(
          'Wozy są w kolejności wyjazdu. Dotyczy druku, e-maila i „Wyślij".',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const Divider(height: 40),
        Text('Liczba egzemplarzy',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Dotyczy druku. Plik wysyłany e-mailem albo przez „Wyślij" ma '
          'zawsze jeden egzemplarz.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        _CopiesRow(
          title: 'Potwierdzenie udziału (wyjazd)',
          value: config.reportCopies,
          onChanged: (n) => save(config.copyWith(reportCopies: n)),
        ),
        const SizedBox(height: 12),
        _CopiesRow(
          title: 'Przekazanie mienia',
          subtitle: 'Dla odbiorcy i dla straży',
          value: config.handoverCopies,
          onChanged: (n) => save(config.copyWith(handoverCopies: n)),
        ),
      ],
    );
  }
}

class _CopiesRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final int value;
  final ValueChanged<int> onChanged;

  const _CopiesRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                if (subtitle case final subtitle?)
                  Text(subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 1, label: Text('1')),
              ButtonSegment(value: 2, label: Text('2')),
            ],
            selected: {value},
            onSelectionChanged: (s) => onChanged(s.single),
          ),
        ],
      );
}
