import '../../../core/utils/bottom_inset.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../core/theme/osp_theme.dart';
import '../../../core/utils/time_format.dart';
import '../../../widgets/entered_by_field.dart';

class StepSummary extends ConsumerWidget {
  final String reportNumber;
  final DateTime date;
  final TimeOfDay departureTime;
  final TimeOfDay? returnTime;
  final String addressLocality;
  final String addressStreet;
  final String addressDescription;
  final String threatCategory;
  final String? threatSubtype;
  final Map<String, CrewAssignment> crewAssignments;

  /// Godziny zastępów z własnymi godzinami (feature/090), np. „16:00 – 19:00".
  final Map<String, String> crewTimeLabels;
  final String notes;
  final VoidCallback onSave;
  final VoidCallback onBack;

  /// Zapis w toku (sprawdzanie numeru na serwerze) — przycisk nieaktywny, żeby
  /// drugie stuknięcie nie dodało drugiego wyjazdu.
  final bool saving;

  /// Wspólne konto jednostki — nad zapisem pole „Kto wpisuje?".
  final bool askEnteredBy;
  final String? enteredById;
  final bool enteredByMissing;
  final ValueChanged<String>? onEnteredByChanged;

  const StepSummary({
    super.key,
    required this.reportNumber,
    required this.date,
    required this.departureTime,
    this.returnTime,
    required this.addressLocality,
    required this.addressStreet,
    this.addressDescription = '',
    required this.threatCategory,
    this.threatSubtype,
    required this.crewAssignments,
    this.crewTimeLabels = const {},
    required this.notes,
    required this.onSave,
    required this.onBack,
    this.saving = false,
    this.askEnteredBy = false,
    this.enteredById,
    this.enteredByMissing = false,
    this.onEnteredByChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firefighters = ref.watch(firefightersProvider);

    final allAssignedIds = <String>{};
    for (final crew in crewAssignments.values) {
      allAssignedIds.addAll(crew.allAssignedIds);
    }
    final totalFirefighters = allAssignedIds.length;


    Firefighter? findFF(String? id) {
      if (id == null || id.isEmpty) return null;
      return firefighters.where((f) => f.id == id).firstOrNull;
    }

    return SingleChildScrollView(
      // Zapas na systemowy pasek nawigacji telefonu — pod spodem jest
      // przycisk zapisu raportu.
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + context.bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Krok 3 z 3 — Podsumowanie',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),

          // Summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SummaryRow('Nr ewidencyjny', reportNumber),
                  _SummaryRow(
                      'Data', TimeFormat.date(date)),
                  _SummaryRow(
                    'Godziny',
                    TimeFormat.rangeOf(departureTime, returnTime),
                  ),
                  _SummaryRow(
                    'Adres',
                    [addressLocality, addressStreet]
                        .where((s) => s.isNotEmpty)
                        .join(', '),
                  ),
                  if (addressDescription.isNotEmpty)
                    _SummaryRow('Opis miejsca', addressDescription),
                  _SummaryRow(
                    'Zagrożenie',
                    [threatCategory, threatSubtype]
                        .where((s) => s != null && s.isNotEmpty)
                        .join(' → '),
                  ),
                  _SummaryRow(
                      'Liczba pojazdów', '${crewAssignments.length}'),
                  _SummaryRow(
                      'Liczba ratowników', '$totalFirefighters'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Crew details per vehicle
          ...crewAssignments.values.map((crew) => Card(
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
                          Text(
                            crew.vehicleName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      if (crewTimeLabels[crew.vehicleId] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                              'Godziny zastępu: '
                              '${crewTimeLabels[crew.vehicleId]}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ),
                      const Divider(),
                      if (crew.driverId != null)
                        _CrewMemberRow(
                            '🚗 Kierowca', findFF(crew.driverId)),
                      if (crew.commanderId != null)
                        _CrewMemberRow(
                            '🎖️ Dowódca', findFF(crew.commanderId)),
                      ...crew.crewMemberIds
                          .where((id) => id.isNotEmpty)
                          .map((id) =>
                              _CrewMemberRow('     Ratownik', findFF(id))),
                    ],
                  ),
                ),
              )),

          // Uwagi — tylko do odczytu. Ten ekran jest wyłącznie
          // podsumowaniem; edycja odbywa się w kroku 1.
          if (notes.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Uwagi', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(notes.trim()),
              ),
            ),
          ],
          const SizedBox(height: 24),

          if (askEnteredBy && firefighters.isNotEmpty) ...[
            EnteredByField(
              firefighters: firefighters,
              selectedId: enteredById,
              missing: enteredByMissing,
              onChanged: (id) => onEnteredByChanged?.call(id),
            ),
            const SizedBox(height: 16),
          ],

          ElevatedButton.icon(
            onPressed: saving ? null : onSave,
            icon: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(saving ? 'Sprawdzam numer…' : 'Zapisz raport'),
            style: ElevatedButton.styleFrom(
              backgroundColor: OspTheme.success,
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Wróć do zastępów'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                  color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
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

class _CrewMemberRow extends StatelessWidget {
  final String role;
  final Firefighter? firefighter;
  const _CrewMemberRow(this.role, this.firefighter);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(role)),
          Expanded(
            child: Text(
              firefighter?.lastNameFirst ?? '—',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
