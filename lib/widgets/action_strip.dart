import 'package:flutter/material.dart';

import '../core/theme/osp_theme.dart';

/// Przycisk paska akcji: ikona z podpisem.
class StripAction {
  final IconData icon;

  /// Mały znaczek w rogu ikony — czym się drukuje.
  final IconData? badge;

  /// Podpis; „\n" dzieli go na dwie linie.
  final String label;

  /// Dłuższy opis po przytrzymaniu, np. „Drukuj (1 egzemplarz)".
  final String? tooltip;

  /// `null` — przycisk wyszarzony (np. statystyki pustego roku).
  final VoidCallback? onPressed;

  /// Przytrzymanie — „Drukuj Bluetooth" otwiera wtedy wybór drukarki. Bez tego
  /// przytrzymanie pokazuje [tooltip].
  final VoidCallback? onLongPress;

  /// Usuwanie — czerwony, zawsze ostatni.
  final bool danger;

  const StripAction({
    required this.icon,
    required this.label,
    this.tooltip,
    required this.onPressed,
    this.onLongPress,
    this.danger = false,
  }) : badge = null;

  /// Okno druku Androida. „Wi-Fi", bo tak łączą się domowe drukarki —
  /// Android pokaże też inne, np. na kablu.
  const StripAction.print({this.tooltip, required this.onPressed})
      : icon = Icons.print,
        badge = Icons.wifi,
        label = 'Drukuj\nWi-Fi',
        onLongPress = null,
        danger = false;

  /// Przenośna drukarka Bluetooth. Sam napis „Bluetooth" nie mówił, że to
  /// też drukowanie (Dawid, 22.12.2026).
  const StripAction.printBluetooth({
    this.tooltip,
    required this.onPressed,
    required this.onLongPress,
  })  : icon = Icons.print,
        badge = Icons.bluetooth,
        label = 'Drukuj\nBluetooth',
        danger = false;
}

/// Jasny pasek akcji pod czerwonym paskiem tytułu — `AppBar.bottom`.
///
/// Uwaga Dawida z 6.11.2026: ikony obok tytułu ucinały go („Ewidencj…",
/// „Przekazanie …"), a druk był raz w ikonach na górze, raz w przyciskach
/// na samym dole przewijanej treści. Teraz na czerwonym pasku są tylko
/// strzałka wstecz, tytuł i domek, a wszystko, co się robi z dokumentem —
/// tutaj, w tym samym miejscu na każdym ekranie, z podpisem pod ikoną
/// i bez przewijania.
///
/// Kolejność stała: Drukuj Wi-Fi, Drukuj Bluetooth, Wyślij (na kartach: Wyślij PDF
/// i Wyślij Excel — Dawid, 18.11.2026: ma być jednolicie), potem Edytuj i Usuń.
class ActionStrip extends StatelessWidget implements PreferredSizeWidget {
  final List<StripAction> actions;
  const ActionStrip(this.actions, {super.key});

  /// Wyższy, gdy któryś podpis ma dwie linie.
  double get height => actions.any((a) => a.label.contains('\n')) ? 72 : 58;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: OspTheme.surface,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Limit szerokości tylko przy kilku przyciskach — samotny
            // „Rozruch kontrolny" ucinał się do „Rozruch kontr…".
            for (final a in actions)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: actions.length == 1 ? double.infinity : 104),
                  child: _StripButton(a),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// „Usuń" pod przyciskiem zapisu formularza — w formularzach nie ma paska
/// akcji, a na czerwonym pasku zostają tylko tytuł i nawigacja.
class DeleteEntryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const DeleteEntryButton({
    super.key,
    this.label = 'Usuń',
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.delete),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: OspTheme.danger,
            side: const BorderSide(color: OspTheme.danger),
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      );
}

class _StripButton extends StatelessWidget {
  final StripAction action;
  const _StripButton(this.action);

  @override
  Widget build(BuildContext context) {
    final enabled = action.onPressed != null;
    final color = !enabled
        ? Colors.grey[400]!
        : action.danger
            ? OspTheme.danger
            : Colors.grey[850]!;
    final button = InkWell(
      onTap: action.onPressed,
      onLongPress: action.onLongPress,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(action.icon, size: 24, color: color),
                  if (action.badge != null)
                    Positioned(
                      right: -9,
                      bottom: -5,
                      child: _Badge(action.badge!,
                          color: enabled ? OspTheme.info : color),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              // Przy powiększonej czcionce telefonu podpis się zmniejsza,
              // zamiast ucinać.
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  widthFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      action.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Tooltip(
      message: action.tooltip ?? action.label,
      // Przytrzymanie ma własne działanie — dymek by je zasłaniał.
      triggerMode: action.onLongPress != null
          ? TooltipTriggerMode.manual
          : null,
      child: button,
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Badge(this.icon, {required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 17,
        height: 17,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: OspTheme.surface, width: 1.5),
        ),
        child: Icon(icon, size: 11, color: Colors.white),
      );
}
