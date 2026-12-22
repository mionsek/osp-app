import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../providers/providers.dart';
import '../../models/sync_state.dart';
import '../../models/unit_member.dart';
import '../../core/utils/time_format.dart';
import '../../services/bluetooth_print_service.dart';
import '../../services/report_mail.dart' show ReportRecipients;
import '../../services/sync_service.dart'
    show SharedDeviceDeletionException, describeSyncError;
import '../../widgets/app_update_banner.dart';
import '../../widgets/admin_only_notice.dart';
import '../../widgets/bluetooth_printer_picker.dart';
import '../../widgets/copies_setting.dart';
import '../../widgets/delete_account_dialog.dart';
import '../../widgets/dpa_dialog.dart';
import '../../widgets/shared_account_guide.dart';
import '../../widgets/sync_feedback.dart';
import '../../widgets/terms_notice.dart';
import '../../widgets/unit_account_dialogs.dart';
import '../../widgets/unit_code_confirm_dialog.dart';
import '../../widgets/unit_deletion_banner.dart';
import 'unit_members_section.dart';
import '../../core/utils/polish_text.dart';
import '../../core/theme/osp_theme.dart';
import '../../widgets/navigation.dart';

/// Ustawienia: lista kategorii, każda na osobnej stronie (feature/107).
/// Wcześniej wszystko stało na jednym długim ekranie — Dawid 18.12.2026:
/// „ustawienia zrobiły się nieczytelne”.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);
    final s = ref.watch(syncStateProvider);
    final config = ref.watch(unitConfigProvider);
    final email = s.userEmail ?? '';
    final name = config.fullName.trim();
    final printer = (config.btPrinterMac ?? '').isEmpty
        ? 'nie wybrano'
        : (config.btPrinterName ?? '').isEmpty
            ? 'wybrana'
            : config.btPrinterName!;
    // Z uprawnień jednostki, a nie z pola zapisanego przy pierwszym
    // uruchomieniu — inaczej osoba, której administrator nadał uprawnienia,
    // widziała tu „Użytkownik".
    final role = isAdmin
        ? 'Administrator'
        : s.isSharedAccount
            ? 'Wspólne konto jednostki'
            : 'Użytkownik';
    final syncError = email.isNotEmpty && s.status == SyncStatus.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ustawienia'),
        actions: const [HomeButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [UnitDeletionBanner(), AppUpdateBanner()],
              ),
            ),
            _CategoryTile(
              icon: Icons.local_fire_department_outlined,
              title: 'Jednostka',
              subtitle: [
                name.isEmpty ? 'Nazwa nie jest wpisana' : name,
                if (s.unitInviteCode != null) 'kod ${s.unitInviteCode}',
              ].join(' · '),
              location: '/settings/unit',
            ),
            // Zarządzanie dostępem ma sens tylko przy podłączonej
            // jednostce i tylko dla administratora.
            if (isAdmin && s.isConnected)
              const _CategoryTile(
                icon: Icons.group_outlined,
                title: 'Członkowie jednostki',
                subtitle: 'Zaproszenia, uprawnienia, odbieranie dostępu',
                location: '/settings/members',
              ),
            _CategoryTile(
              icon: Icons.cloud_sync_outlined,
              title: 'Konto Google i synchronizacja',
              subtitle: email.isEmpty
                  ? 'Nie zalogowano'
                  : syncError
                      ? '$email\nBłąd synchronizacji'
                      : s.lastSyncTime == null
                          ? email
                          : '$email\nOstatnia synchronizacja: '
                              '${_syncAgo(s.lastSyncTime!).toLowerCase()}',
              warning: syncError,
              location: '/settings/account',
            ),
            _CategoryTile(
              icon: Icons.print_outlined,
              title: 'Drukowanie',
              subtitle: 'Liczba egzemplarzy, drukarka Bluetooth: $printer',
              location: '/settings/printer',
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) => _CategoryTile(
                icon: Icons.info_outline,
                title: 'O aplikacji',
                subtitle: 'Wersja ${snapshot.data?.version ?? '…'} · $role',
                location: '/info',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String location;
  final bool warning;

  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.location,
    this.warning = false,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: OspTheme.primaryRed),
        title: Text(title),
        subtitle: Text(subtitle,
            style: warning ? const TextStyle(color: Colors.red) : null),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(location),
      );
}

/// Podstrona Ustawień: tytuł, „Menu główne” i przewijana treść.
class _SettingsPage extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsPage({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: const [HomeButton()],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
        ),
      );
}

/// Ustawienia → Konto Google i synchronizacja.
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      _SettingsPage(title: 'Konto Google', child: _GoogleSyncSection());
}

/// Ustawienia → Członkowie jednostki (administrator w podłączonej jednostce).
class MembersSettingsScreen extends ConsumerWidget {
  const MembersSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed =
        ref.watch(isAdminProvider) && ref.watch(syncStateProvider).isConnected;
    return _SettingsPage(
      title: 'Członkowie jednostki',
      child: allowed
          ? const UnitMembersSection()
          : const Text('Członkami jednostki zarządza administrator na '
              'własnym koncie, gdy telefon jest połączony z jednostką.'),
    );
  }
}

/// Ustawienia → Drukowanie: liczba egzemplarzy i drukarka Bluetooth.
class PrinterSettingsScreen extends StatelessWidget {
  const PrinterSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => _SettingsPage(
        title: 'Drukowanie',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CopiesSetting(),
            const Divider(height: 40),
            _BluetoothPrinterSection(),
          ],
        ),
      );
}

/// Ustawienia → Jednostka: nazwa i adres na wydruki, kod zaproszenia
/// i usunięcie jednostki.
class UnitSettingsScreen extends ConsumerStatefulWidget {
  const UnitSettingsScreen({super.key});

  @override
  ConsumerState<UnitSettingsScreen> createState() => _UnitSettingsScreenState();
}

class _UnitSettingsScreenState extends ConsumerState<UnitSettingsScreen> {
  late TextEditingController _fullNameController;
  late TextEditingController _localityController;
  late TextEditingController _streetController;
  late TextEditingController _pskController;
  late TextEditingController _extraController;
  final _formKey = GlobalKey<FormState>();

  /// Zmienione dane jednostki, jeszcze nie zapisane — wyjście pyta o zgodę.
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void initState() {
    super.initState();
    try {
      final config = ref.read(unitConfigProvider);
      // Dla starych konfiguracji `fullName` zwróci sklejony prefiks
      // z miejscowością — użytkownik może to od razu poprawić na
      // poprawną gramatycznie formę („... w Kielnie").
      _fullNameController = TextEditingController(text: config.fullName);
      _localityController = TextEditingController(text: config.locality);
      _streetController = TextEditingController(text: config.unitStreet);
      _pskController = TextEditingController(text: config.pskEmail);
      _extraController = TextEditingController(text: config.extraEmails);
    } catch (e) {
      debugPrint('Settings initState error: $e');
      _fullNameController = TextEditingController();
      _localityController = TextEditingController();
      _streetController = TextEditingController();
      _pskController = TextEditingController();
      _extraController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _localityController.dispose();
    _streetController.dispose();
    _pskController.dispose();
    _extraController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final currentConfig = ref.read(unitConfigProvider);
    // copyWith, a nie nowy obiekt — inaczej gubimy ustawienia, których ten
    // ekran nie edytuje (konto właściciela, zapamiętana drukarka).
    final newConfig = currentConfig.copyWith(
      unitFullName: _fullNameController.text.trim(),
      locality: _localityController.text.trim(),
      unitStreet: _streetController.text.trim(),
      pskEmail: _pskController.text.trim(),
      extraEmails: ReportRecipients.normalize(_extraController.text),
      onboardingCompleted: true,
    );
    await ref.read(unitConfigProvider.notifier).save(newConfig);
    if (mounted) setState(() => _dirty = false);

    // Adres remizy przepisuje się do przejazdu przy jego tworzeniu, więc
    // wpisanie go dopiero teraz zostawiłoby puste „skąd" we wszystkim, co
    // powstało wcześniej. Uzupełniamy tylko puste pola — i tylko gdy adres
    // się zmienił: zapis innego ustawienia nie może przywracać „Skąd"
    // wyczyszczonego celowo (fix/087).
    if (newConfig.stationAddress != currentConfig.stationAddress) {
      final filled = await ref
          .read(databaseServiceProvider)
          .fillMissingRouteFrom(newConfig.stationAddress);
      if (filled > 0) ref.read(vehicleTripsProvider.notifier).refresh();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ustawienia zapisane'),
          backgroundColor: OspTheme.success,
        ),
      );
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
    ));
  }

  /// Zlecenie usunięcia jednostki (feature/092) — tylko założyciel; dane
  /// znikają po 7 dniach, do tego czasu każdy administrator może anulować.
  Future<void> _requestUnitDeletion(SyncState s) async {
    final code = s.unitInviteCode;
    if (code == null) return;
    final at = DateTime.now().add(SyncState.deletionDelay);
    final confirmed = await confirmWithUnitCode(
      context,
      title: 'Usunąć jednostkę?',
      text: 'Jednostka „${ref.read(unitConfigProvider).fullName}” zostanie '
          'usunięta z serwera ${TimeFormat.date(at)} — razem z wyjazdami, '
          'przekazaniami mienia, ewidencją, listami i członkami, '
          'u wszystkich.\n\n'
          'Do tego czasu każdy administrator może to anulować, a wszyscy '
          'członkowie widzą datę usunięcia.',
      code: code,
      actionLabel: 'Zleć usunięcie',
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(syncServiceProvider).scheduleUnitDeletion();
      _snack('Jednostka zostanie usunięta ${TimeFormat.date(at)}.');
    } catch (e) {
      _snack('Nie udało się: ${describeSyncError(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);
    final syncState = ref.watch(syncStateProvider);
    final email = syncState.userEmail ?? '';
    final mail = ReportRecipients.of(ref.watch(unitConfigProvider));

    return LeaveGuard(dirty: _dirty, child: Scaffold(
      appBar: AppBar(
        title: const Text('Jednostka'),
        actions: [HomeButton(confirmLeave: _dirty)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            onChanged: _markDirty,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Nazwa jednostki',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (!isAdmin) ...[
                  // Nazwa trafia na wszystkie wydruki całej jednostki,
                  // więc zmienia ją tylko administrator.
                  Text(
                    ref.watch(unitConfigProvider).fullName,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  if (ref.watch(unitConfigProvider).stationAddress.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        ref.watch(unitConfigProvider).stationAddress,
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                    ),
                  if (mail.to.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Raport e-mailem: '
                        '${[...mail.to, ...mail.cc].join(', ')}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                    ),
                  AdminOnlyNotice(
                    what: 'Dane jednostki',
                    adminEmail: ref.watch(syncStateProvider).founderEmail,
                  ),
                ] else ...[
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Pełna nazwa jednostki',
                      hintText: 'np. Ochotnicza Straż Pożarna w Kielnie',
                      helperText: 'Tak, jak ma się pojawić na wydrukach',
                    ),
                    textCapitalization: TextCapitalization.words,
                    maxLength: 120,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Podaj nazwę jednostki'
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _localityController,
                    decoration: const InputDecoration(
                      labelText: 'Miejscowość',
                      hintText: 'np. Kielno',
                      helperText:
                          'Trafia do stopki „Miejscowość… dnia…” na drukach',
                      helperMaxLines: 2,
                    ),
                    textCapitalization: TextCapitalization.words,
                    maxLength: 50,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _streetController,
                    decoration: const InputDecoration(
                      labelText: 'Ulica i numer (opcjonalnie)',
                      hintText: 'np. Oliwska 12',
                      helperText:
                          'Adres remizy — podpowiadany jako „Skąd” w ewidencji przejazdów',
                      helperMaxLines: 2,
                    ),
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                  ),
                  // Raport z wyjazdu e-mailem (feature/108).
                  const SizedBox(height: 16),
                  Text('Raport e-mailem',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Przy „Wyślij” w raporcie aplikacja przygotuje e-mail '
                    'z PDF do tych adresów — przed wysłaniem zobaczysz go '
                    'w programie pocztowym.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _pskController,
                    decoration: const InputDecoration(
                      labelText: 'E-mail stanowiska kierowania (opcjonalnie)',
                      hintText: 'np. skkp@psp.gda.pl',
                      helperText: 'PSK albo MSK — główny odbiorca raportu',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    maxLength: 254,
                    validator: ReportRecipients.validatePsk,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _extraController,
                    decoration: const InputDecoration(
                      labelText: 'Dodatkowi odbiorcy (opcjonalnie)',
                      hintText: 'np. gmina@kielno.pl, wojt@kielno.pl',
                      helperText: 'Po przecinku, najwyżej '
                          '${ReportRecipients.maxExtra} — dostaną kopię',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    maxLength: 1300,
                    validator: ReportRecipients.validateExtra,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: const Text('Zapisz ustawienia'),
                  ),
                ],
                if (syncState.unitId != null) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  if (syncState.unitInviteCode != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text('Kod zaproszenia',
                              style: TextStyle(color: Colors.grey[600])),
                        ),
                        Text(
                          syncState.unitInviteCode!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text: syncState.unitInviteCode!));
                            _snack('Kod skopiowany do schowka');
                          },
                          tooltip: 'Kopiuj kod',
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  // Zlecone usunięcie jednostki — data i „Anuluj”
                  // (feature/092).
                  const UnitDeletionBanner(),
                  // Usunięcie jednostki zleca tylko założyciel na własnym
                  // koncie.
                  if (syncState.unitDeleteAt == null &&
                      syncState.isFounder(email) &&
                      !syncState.isSharedAccount)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _requestUnitDeletion(syncState),
                        style: TextButton.styleFrom(
                            foregroundColor: OspTheme.danger),
                        icon: const Icon(Icons.delete_forever_outlined,
                            size: 18),
                        label: const Text('Usuń jednostkę'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

/// Wylogowanie z zostawieniem danych jednostki na telefonie albo z ich
/// usunięciem.
enum _SignOutChoice { keep, wipe }

/// Konto Google i połączenie z jednostką.
///
/// Trzy stany: niezalogowany, zalogowany bez jednostki i w jednostce.
/// Wcześniej ekran rozróżniał tylko „w jednostce" i „poza nią", więc po
/// zalogowaniu z Ustawień nadal pokazywał „Zaloguj się" — bez adresu konta,
/// bez wylogowania i bez możliwości dołączenia do jednostki.
class _GoogleSyncSection extends ConsumerStatefulWidget {
  @override
  ConsumerState<_GoogleSyncSection> createState() => _GoogleSyncSectionState();
}

class _GoogleSyncSectionState extends ConsumerState<_GoogleSyncSection> {
  bool _busy = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
    ));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _snack('Błąd: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() => _run(() async {
        final ok = await ref.read(syncStateProvider.notifier).signIn();
        _snack(ok
            ? 'Zalogowano jako ${ref.read(syncStateProvider).userEmail}'
            : 'Logowanie nie powiodło się');
      });

  Future<void> _switchAccount(SyncState s) async {
    if (s.unitId != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Zmień konto'),
          content: const Text(
            'Wybierzesz inne konto Google. Jednostka zostaje ta sama, ale '
            'nowe konto musi mieć do niej dostęp — zaproszenie od '
            'administratora. Nowe wyjazdy podpiszą się nowym kontem.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Anuluj'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Wybierz konto'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }
    await _run(() async {
      final ok = await ref.read(syncStateProvider.notifier).switchAccount();
      final now = ref.read(syncStateProvider);
      if (!ok) {
        _snack('Nie wybrano konta — jesteś wylogowany.');
      } else if (now.status == SyncStatus.error) {
        _snack('Zalogowano jako ${now.userEmail}, ale to konto nie ma '
            'dostępu do jednostki.');
      } else {
        _snack('Zalogowano jako ${now.userEmail}');
      }
    });
  }

  Future<void> _signOut(SyncState s) async {
    final code = s.unitInviteCode;
    final hasUnit = s.unitId != null;
    final choice = await showDialog<_SignOutChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Wyloguj'),
        content: Text(hasUnit
            ? 'Wylogujesz się i odłączysz telefon od jednostki.\n\n'
                'Dane jednostki możesz zostawić na telefonie albo z niego '
                'usunąć — na serwerze jednostki zostaną w obu przypadkach. '
                'Usuń je, jeśli odchodzisz z jednostki albo oddajesz telefon.'
                '${code != null ? '\n\nŻeby wrócić, zaloguj się i dołącz kodem $code.' : ''}'
            : 'Wylogujesz się z konta Google. Dane na telefonie zostaną.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Anuluj'),
          ),
          if (hasUnit)
            TextButton(
              onPressed: () => Navigator.pop(ctx, _SignOutChoice.wipe),
              style: TextButton.styleFrom(foregroundColor: OspTheme.danger),
              child: const Text('Wyloguj i usuń dane'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, _SignOutChoice.keep),
            child: const Text('Wyloguj'),
          ),
        ],
      ),
    );
    switch (choice) {
      case null:
        return;
      case _SignOutChoice.keep:
        await _run(() => ref.read(syncStateProvider.notifier).signOut());
      case _SignOutChoice.wipe:
        await _signOutAndWipe();
    }
  }

  /// Usunięcie danych jednostki z telefonu — najpierw wysyłka zmian, bo po
  /// usunięciu nie będzie już skąd ich wysłać.
  Future<void> _signOutAndWipe() async {
    final notifier = ref.read(syncStateProvider.notifier);
    setState(() => _busy = true);
    try {
      final before = ref.read(syncStateProvider).lastSyncTime;
      await notifier.syncNow();
      final after = ref.read(syncStateProvider);
      final synced =
          after.status == SyncStatus.idle && after.lastSyncTime != before;
      if (!synced && mounted) {
        final force = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Nie wysłano zmian'),
            content: Text(
              'Nie udało się zsynchronizować tego telefonu'
              '${after.errorMessage != null ? ' (${after.errorMessage})' : ''}. '
              'Zmiany, które nie trafiły jeszcze na serwer, usunięcie skasuje '
              'bezpowrotnie.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Anuluj'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: OspTheme.danger),
                child: const Text('Usuń mimo to'),
              ),
            ],
          ),
        );
        if (force != true) return;
      }
      if (!mounted) return;

      final router = GoRouter.of(context);
      await notifier.signOutAndWipe();
      refreshLocalDataProviders(ref);
      router.go('/onboarding');
    } catch (e) {
      _snack('Błąd: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Tryb offline: dane są tylko na tym telefonie, więc nie ma czego
  /// wysyłać — po potwierdzeniu usunięcie i powrót do ekranu powitalnego.
  Future<void> _wipeOffline() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usunąć dane z telefonu?'),
        content: const Text(
          'Telefon nie jest połączony z jednostką, więc dane są tylko tutaj. '
          'Ratownicy, pojazdy, sprzęt, wyjazdy, przekazania i przejazdy '
          'zostaną usunięte bezpowrotnie, a aplikacja wróci do ekranu '
          'powitalnego — można wtedy założyć jednostkę albo do niej '
          'dołączyć.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: OspTheme.danger),
            child: const Text('Usuń dane'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(syncStateProvider.notifier).wipeLocalData();
      refreshLocalDataProviders(ref);
      router.go('/onboarding');
    } catch (e) {
      _snack('Błąd: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _heirLabel(SyncState s, UnitMember m) {
    final role = s.isSharedDevice(m.email)
        ? 'wspólne urządzenie jednostki'
        : s.isAdmin(m.email)
            ? 'administrator'
            : 'członek';
    return '${m.label} ($role)';
  }

  /// Usunięcie konta z aplikacji (Google Play, art. 17 RODO). Członek
  /// najpierw wysyła swoje zmiany — wpisy zostają w jednostce.
  Future<void> _deleteAccount(SyncState s) async {
    // Wspólne urządzenie (np. tablet w wozie) — wyjaśnienie zamiast usuwania.
    if (s.isSharedAccount) {
      await showSharedDeviceDeletionInfo(context,
          founder: s.isFounder(s.userEmail ?? ''));
      return;
    }
    final sync = ref.read(syncServiceProvider);
    final owner = sync.isUnitOwner;
    // Założyciel: jednostka przejdzie na następcę i zostanie (feature/092) —
    // okno mówi, na kogo.
    UnitMember? heir;
    if (owner) {
      try {
        heir = await sync.accountDeletionHeir();
      } catch (e) {
        _snack('Nie udało się sprawdzić członków jednostki: '
            '${describeSyncError(e)}');
        return;
      }
      if (!mounted) return;
    }
    // Pozostałe jednostki konta — usunięcie obejmie też je (fix/106).
    final List<String> otherUnits;
    try {
      otherUnits = await sync.accountDeletionOtherUnits();
    } on SharedDeviceDeletionException catch (e) {
      _snack('$e');
      return;
    } catch (e) {
      _snack('Nie udało się sprawdzić jednostek konta: '
          '${describeSyncError(e)}');
      return;
    }
    if (!mounted) return;
    final confirmed = await confirmDeleteAccount(
      context,
      email: s.userEmail ?? '',
      unitName: s.unitId == null ? null : ref.read(unitConfigProvider).fullName,
      unitCode: s.unitId == null ? null : s.unitInviteCode,
      isOwner: owner,
      lastPersonalAdmin: s.isLastPersonalAdmin,
      heir: heir == null ? null : _heirLabel(s, heir),
      otherUnits: otherUnits,
    );
    if (!confirmed || !mounted) return;
    final notifier = ref.read(syncStateProvider.notifier);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      // Zmiany z tego telefonu zostają w jednostce — najpierw na serwer.
      if (s.unitId != null && (!owner || heir != null)) {
        await notifier.syncNow();
      }
      await notifier.deleteAccount();
      refreshLocalDataProviders(ref);
      _snack('Konto usunięte.');
      router.go('/onboarding');
    } catch (e) {
      _snack('Nie udało się usunąć konta: ${describeSyncError(e)}. '
          'Spróbuj jeszcze raz.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    // Konto już w jednostce — bez kodu (fix/091).
    final joined = await offerOwnUnitToJoin(context, ref) ||
        (mounted && await showJoinUnitDialog(context));
    if (joined) {
      _snack('Dołączono do jednostki ${ref.read(unitConfigProvider).fullName}');
    }
  }

  Future<void> _createUnit(String email) async {
    final name = ref.read(unitConfigProvider).fullName.trim();
    if (name.isEmpty) {
      _snack('Najpierw wpisz nazwę jednostki: Ustawienia → Jednostka.');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Utwórz jednostkę'),
        content: Text(
          'Powstanie jednostka „$name" z Tobą ($email) jako '
          'administratorem, a dane z tego telefonu trafią na serwer '
          'jednostki. Potem zaprosisz pozostałych.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Utwórz'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await _run(() async {
      final choice = await confirmCreateOrJoinOwnUnit(context, ref);
      if (choice == CreateUnitChoice.joined) {
        _snack('Dołączono do jednostki '
            '${ref.read(unitConfigProvider).fullName}');
      }
      if (choice != CreateUnitChoice.create || !mounted) return;
      final consent = await showDpaDialog(context, name,
          initialAddress: ref.read(unitConfigProvider).stationAddress);
      if (consent == null || !mounted) return;
      final code = await ref
          .read(syncStateProvider.notifier)
          .createUnit(name, consent: consent);
      if (!mounted) return;
      await showInviteCodeDialog(context, code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final SyncState syncState;
    try {
      syncState = ref.watch(syncStateProvider);
    } catch (e) {
      debugPrint('syncStateProvider error: $e');
      return const Text('Nie udało się załadować danych synchronizacji.');
    }
    final email = syncState.userEmail ?? '';
    final signedIn = email.isNotEmpty;
    final hasUnit = syncState.unitId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!signedIn) ...[
          _Notice(
            icon: Icons.cloud_off,
            color: Colors.orange,
            background: Colors.orange[50]!,
            text: 'Nie zalogowano. Zaloguj się kontem Google, żeby '
                'współdzielić dane z jednostką.',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _signIn,
            icon: const Icon(Icons.login),
            label: const Text('Zaloguj się kontem Google'),
          ),
          const SizedBox(height: 4),
          const TermsNotice(),
          // Bez logowania i bez jednostki dane są tylko tutaj — np. jednostka
          // próbna z trybu offline (Dawid 18.12.2026: „nie ma opcji
          // wylogowania/usunięcia testowej jednostki”).
          if (!hasUnit)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _busy ? null : _wipeOffline,
                style: TextButton.styleFrom(foregroundColor: OspTheme.danger),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Usuń dane z telefonu'),
              ),
            ),
        ] else ...[
          _AccountCard(
            email: email,
            name: ref.read(syncStateProvider.notifier).displayName,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _switchAccount(syncState),
                  icon: const Icon(Icons.switch_account),
                  label: const Text('Zmień konto'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _signOut(syncState),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Wyloguj'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasUnit) ...[
            _Notice(
              icon: Icons.info_outline,
              color: OspTheme.info,
              background: OspTheme.infoSurface,
              text: 'Telefon nie jest połączony z jednostką — dane są tylko '
                  'tutaj. Dołącz kodem z zaproszenia albo załóż jednostkę.',
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _busy ? null : _join,
              icon: const Icon(Icons.group_add),
              label: const Text('Dołącz do jednostki kodem'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _createUnit(email),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('Utwórz jednostkę'),
            ),
          ] else ...[
            if (syncState.lastSyncTime != null)
              _InfoRow('Ostatnia synchronizacja',
                  _syncAgo(syncState.lastSyncTime!)),
            if (syncState.status == SyncStatus.error &&
                syncState.errorMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  syncErrorText(syncState),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            ],
            if (syncState.skippedFiles > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Pominięto ${syncState.skippedFiles} '
                '${PolishText.plural(syncState.skippedFiles, one: 'uszkodzony plik', few: 'uszkodzone pliki', many: 'uszkodzonych plików')} '
                'na serwerze — reszta danych zsynchronizowana.',
                style: TextStyle(fontSize: 12, color: Colors.orange[900]),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: syncState.isSyncing
                  ? null
                  // Błąd i tak stoi wyżej, w ramce — pasek tylko z sukcesem.
                  : () => runManualSync(context, ref, showErrors: false),
              icon: syncState.isSyncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              label: Text(syncState.isSyncing
                  ? 'Synchronizacja...'
                  : 'Synchronizuj teraz'),
            ),
            const SizedBox(height: 4),
            // Za stara wersja do synchronizacji — przycisk do Sklepu.
            const AppUpdateBanner(),
            // Wspólne urządzenie jednostki (np. tablet w wozie).
            if (syncState.isSharedAccount) ...[
              const SizedBox(height: 16),
              _Notice(
                icon: Icons.tablet_android,
                color: OspTheme.info,
                background: OspTheme.infoSurface,
                text: 'To wspólne konto jednostki. Działa jak konto zwykłego '
                    'członka, a przy wyjazdach i przekazaniach mienia pyta, '
                    'kto wpisuje. Zmienić to może administrator na własnym '
                    'koncie.',
              ),
              TextButton.icon(
                onPressed: () => showSharedAccountGuide(context),
                icon: const Icon(Icons.help_outline, size: 18),
                label: const Text('Jak to działa?'),
              ),
            ]
          ],
          // Na dole, z dala od codziennych przycisków (feature/107).
          const SizedBox(height: 24),
          const Divider(),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _busy ? null : () => _deleteAccount(syncState),
              style: TextButton.styleFrom(foregroundColor: OspTheme.danger),
              icon: const Icon(Icons.person_off_outlined, size: 18),
              label: const Text('Usuń konto'),
            ),
          ),
        ],
      ],
    );
  }
}

String _syncAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'Przed chwilą';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min temu';
  if (diff.inHours < 24) return '${diff.inHours} godz. temu';
  return '${time.day}.${time.month.toString().padLeft(2, '0')}.${time.year}';
}

/// Zalogowane konto Google — widoczne zawsze, a nie tylko w jednostce.
class _AccountCard extends StatelessWidget {
  final String email;
  final String? name;

  const _AccountCard({required this.email, this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_circle, size: 40, color: OspTheme.info),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Zalogowano jako',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(
                  email,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                if (name != null && name!.isNotEmpty)
                  Text(name!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  const _Notice({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _BluetoothPrinterSection extends ConsumerStatefulWidget {
  @override
  ConsumerState<_BluetoothPrinterSection> createState() =>
      _BluetoothPrinterSectionState();
}

class _BluetoothPrinterSectionState
    extends ConsumerState<_BluetoothPrinterSection> {
  bool _loading = false;
  bool _testing = false;
  String? _errorMessage;

  Future<void> _pickPrinter() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final result = await pickBluetoothPrinter(context, ref);
      if (!mounted) return;
      if (result.errorMessage != null) {
        setState(() => _errorMessage = result.errorMessage);
        return;
      }
      if (result.selected) {
        final name = ref.read(unitConfigProvider).btPrinterName ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wybrano drukarkę: $name')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Błąd: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forget() async {
    final config = ref.read(unitConfigProvider);
    await ref.read(unitConfigProvider.notifier).save(
        config.copyWith(btPrinterMac: '', btPrinterName: ''));
  }

  Future<void> _testPrint() async {
    final config = ref.read(unitConfigProvider);
    final mac = config.btPrinterMac;
    if (mac == null || mac.isEmpty) return;
    setState(() {
      _testing = true;
      _errorMessage = null;
    });
    try {
      final permitted = await BluetoothPrintService.ensurePermission();
      if (!permitted) {
        if (mounted) {
          setState(() => _errorMessage =
              'Brak zgody na dostęp do Bluetooth. Zezwól aplikacji na '
              'urządzenia w pobliżu w ustawieniach telefonu i spróbuj '
              'ponownie.');
        }
        return;
      }
      final connected = await BluetoothPrintService.connectIfNeeded(mac);
      if (!connected) {
        if (mounted) {
          setState(() => _errorMessage =
              'Nie udało się połączyć z drukarką. Upewnij się, że jest '
              'włączona i w zasięgu.');
        }
        return;
      }
      final ok = await BluetoothPrintService.printTestPage(config.fullName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? 'Wysłano wydruk testowy — sprawdź drukarkę.'
                : 'Drukarka odrzuciła wydruk testowy.'),
            backgroundColor: ok ? OspTheme.success : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Błąd: $e');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(unitConfigProvider);
    final hasPrinter =
        config.btPrinterMac != null && config.btPrinterMac!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Drukarka Bluetooth',
                style: Theme.of(context).textTheme.titleMedium),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('eksperymentalne',
                  style: TextStyle(fontSize: 10, color: Colors.brown)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Dla drukarek termicznych (np. NETUM), których Android nie widzi '
          'jako zwykłej drukarki. Nową drukarkę sparujesz tutaj: '
          '„Wybierz drukarkę" → „Wyszukaj i sparuj nową drukarkę". '
          'Przy samym druku przytrzymaj „Drukuj Bluetooth", żeby wybrać inną.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        if (hasPrinter) ...[
          _InfoRow('Wybrana drukarka', config.btPrinterName ?? '—'),
          const SizedBox(height: 8),
        ],
        if (_errorMessage != null) ...[
          Text(_errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: _loading ? null : _pickPrinter,
          icon: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.bluetooth_searching),
          label: Text(hasPrinter ? 'Zmień drukarkę' : 'Wybierz drukarkę'),
        ),
        if (hasPrinter) ...[
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _testing ? null : _testPrint,
            icon: _testing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.print),
            label: const Text('Testuj wydruk'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _forget,
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            label: const Text('Zapomnij drukarkę',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
