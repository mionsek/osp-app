import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/support_links.dart';
import '../core/theme/osp_theme.dart';
import '../providers/providers.dart';

/// Wersja aplikacji starsza niż najniższa, z którą serwer synchronizuje
/// (`config/app.minVersion`): synchronizacja stoi, wpisy zostają na
/// telefonie. Na ekranie głównym i w Ustawieniach, z przyciskiem do Sklepu.
///
/// Reszta aplikacji działa — raport z akcji trzeba móc wypełnić także
/// wtedy, gdy nie ma czasu na aktualizację.
class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final required =
        ref.watch(syncStateProvider.select((s) => s.requiredVersion));
    if (required == null) return const SizedBox.shrink();
    return Card(
      color: OspTheme.attentionSurface,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.system_update, color: OspTheme.attention),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Zaktualizuj aplikację — ta wersja nie synchronizuje '
                    'już danych (potrzebna co najmniej $required). Wpisy '
                    'zostają na telefonie i wyślą się po aktualizacji.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(kPlayStoreUrl),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Zaktualizuj'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
