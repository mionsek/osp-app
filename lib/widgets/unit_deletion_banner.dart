import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/osp_theme.dart';
import '../core/utils/time_format.dart';
import '../providers/providers.dart';
import '../services/sync_service.dart' show describeSyncError;

/// Zlecone usunięcie jednostki (feature/092): data na każdym urządzeniu
/// jednostki, a u administratora — „Anuluj usunięcie”. Dawid, 30.11.2026:
/// jednostkę usuwa tylko założyciel, z 7 dniami, w których każdy
/// administrator może to cofnąć — przed pomyłką i przed złą wolą.
class UnitDeletionBanner extends ConsumerStatefulWidget {
  const UnitDeletionBanner({super.key});

  @override
  ConsumerState<UnitDeletionBanner> createState() =>
      _UnitDeletionBannerState();
}

class _UnitDeletionBannerState extends ConsumerState<UnitDeletionBanner> {
  bool _busy = false;

  Future<void> _cancel() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(syncServiceProvider).cancelUnitDeletion();
      messenger.showSnackBar(const SnackBar(
          content: Text('Usunięcie jednostki anulowane.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text('Nie udało się anulować: ${describeSyncError(e)}')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(syncStateProvider);
    final at = state.unitDeleteAt;
    if (at == null) return const SizedBox.shrink();
    final by = state.unitDeleteRequestedBy ?? '';
    return Card(
      color: OspTheme.danger.withValues(alpha: 0.08),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.delete_forever_outlined,
                    color: OspTheme.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Jednostka zostanie usunięta ${TimeFormat.date(at)}'
                    '${by.isEmpty ? '' : ' — zlecił $by'}. Do tego czasu '
                    'każdy administrator może to anulować.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            if (state.isCurrentUserAdmin)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : _cancel,
                  child: const Text('Anuluj usunięcie'),
                ),
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
