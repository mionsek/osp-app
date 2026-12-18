import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/osp_theme.dart';
import '../../core/utils/time_format.dart';
import '../../models/sync_state.dart';
import '../../models/unit_member.dart';
import '../../providers/providers.dart';
import '../../services/sync_service.dart'
    show LastPersonalAdminException, describeSyncError;
import '../../widgets/shared_account_guide.dart';
import '../../widgets/unit_code_confirm_dialog.dart';

/// Zarządzanie dostępem do jednostki: kto może z niej korzystać i kto ma
/// uprawnienia administratora.
///
/// Widoczne tylko dla administratora — zwykły użytkownik i tak nie mógłby
/// nic tu zmienić.
class UnitMembersSection extends ConsumerStatefulWidget {
  const UnitMembersSection({super.key});

  /// Systemowe okno „Udostępnij" z tekstem (SMS, WhatsApp, Messenger,
  /// poczta). Podmieniane w testach.
  @visibleForTesting
  static Future<void> Function(String text) shareText = (text) =>
      SharePlus.instance.share(ShareParams(
        text: text,
        subject: 'Zaproszenie do Raporty OSP',
      ));

  @override
  ConsumerState<UnitMembersSection> createState() =>
      _UnitMembersSectionState();
}

class _UnitMembersSectionState extends ConsumerState<UnitMembersSection> {
  List<UnitMember>? _members;
  bool _loading = false;
  String? _error;

  Future<void> _loadMembers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final members = await ref.read(syncServiceProvider).listMembers();
      if (mounted) setState(() => _members = members);
    } catch (e) {
      if (mounted) setState(() => _error = 'Nie udało się pobrać listy: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _invite() async {
    final invite = await showDialog<({String email, bool shared})>(
      context: context,
      builder: (_) => const _InviteDialog(),
    );
    final email = invite?.email ?? '';
    if (email.isEmpty || !mounted) return;

    if (!email.contains('@')) {
      setState(() => _error = 'To nie wygląda na adres e-mail.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final message = await ref
          .read(syncServiceProvider)
          .inviteMember(email, sharedDevice: invite!.shared);
      await _loadMembers();
      if (mounted) await _offerToSend(email, message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Nie udało się zaprosić: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Kod wysyła zapraszający — od razu propozycja wysłania treści
  /// zaproszenia SMS-em, komunikatorem albo e-mailem. (Na Dysku Google
  /// wysyłał powiadomienie, które zaproszony Dawid wziął 19.11.2026 za
  /// zwykłe udostępnienie folderu.)
  Future<void> _offerToSend(String email, String message) async {
    final code = ref.read(syncStateProvider).unitInviteCode ?? '';
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Zaproszenie wysłane'),
        content: Text(
          '$email jest na liście zaproszonych. Wyślij tej osobie kod $code '
          'SMS-em, komunikatorem albo e-mailem — po zalogowaniu tym adresem '
          'i wpisaniu kodu dołączy do jednostki.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Gotowe'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Udostępnij kod'),
          ),
        ],
      ),
    );
    if (send == true) await UnitMembersSection.shareText(message);
  }

  Future<void> _toggleAdmin(UnitMember member, bool makeAdmin) async {
    final sync = ref.read(syncServiceProvider);
    try {
      if (makeAdmin) {
        await sync.grantAdmin(member.email);
      } else {
        await sync.revokeAdmin(member.email);
      }
      if (mounted) setState(() {});
    } on LastPersonalAdminException catch (e) {
      if (mounted) setState(() => _error = '$e');
    } catch (e) {
      if (mounted) setState(() => _error = 'Nie udało się zmienić: $e');
    }
  }

  /// Wspólne urządzenie jednostki, np. tablet w wozie zalogowany kontem
  /// jednostki ([SyncState.isSharedDevice]) — dowolne konto, nie tylko
  /// założyciela (Dawid, 27.11.2026).
  Future<void> _toggleShared(UnitMember member, bool shared) async {
    final syncState = ref.read(syncStateProvider);
    final who = member.label;
    final founder = syncState.isFounder(member.email);
    final onThisAccount = (syncState.userEmail ?? '').trim().toLowerCase() ==
        member.email.trim().toLowerCase();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(shared
            ? 'Wspólne urządzenie jednostki?'
            : 'Wyłączyć wspólne urządzenie?'),
        content: Text(shared
            ? '$who będzie działać jak konto zwykłego członka: doda '
                'wyjazdy i przekazania mienia i poprawi tylko te dodane '
                'z niego, ale nie zmieni ustawień jednostki, list ani '
                'uprawnień. Przy każdym wpisie zapyta, kto wpisuje.\n\n'
                'Cofnąć to może tylko administrator na własnym koncie.'
                '${onThisAccount ? '\n\nTo konto, na którym jesteś — '
                    'od razu stracisz tu uprawnienia administratora.' : ''}'
            : founder
                ? '$who odzyska uprawnienia administratora na każdym '
                    'urządzeniu, na którym jest zalogowane, i przestanie '
                    'pytać, kto wpisuje.'
                : '$who stanie się zwykłym członkiem i przestanie pytać, '
                    'kto wpisuje.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(shared ? 'Włącz' : 'Wyłącz'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(syncServiceProvider).setSharedDevice(member.email, shared);
      if (mounted) setState(() => _error = null);
    } on LastPersonalAdminException {
      if (mounted) {
        setState(() => _error =
            'Najpierw nadaj uprawnienia administratora komuś na jego własnym '
            'koncie i poczekaj, aż dołączy — to on będzie zarządzał '
            'jednostką.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Nie udało się zmienić: $e');
    }
  }

  /// Przekazanie jednostki (feature/092) — tylko założyciel, potwierdzone
  /// kodem jednostki.
  Future<void> _transfer(UnitMember member) async {
    final syncState = ref.read(syncStateProvider);
    final code = syncState.unitInviteCode;
    if (code == null) return;
    final shared = syncState.isSharedDevice(member.email);
    final confirmed = await confirmWithUnitCode(
      context,
      title: 'Przekazać jednostkę?',
      text: '${member.label} zostanie założycielem: stałym administratorem, '
          'który jako jedyny może zlecić usunięcie jednostki. Ty zostaniesz '
          'administratorem — możesz potem odejść albo usunąć konto, a '
          'jednostka zostanie.'
          '${shared ? '\n\nTo wspólne urządzenie jednostki (tablet) — '
              'zostanie wspólnym kontem założyciela. Jednostką dalej '
              'zarządzają administratorzy na własnych kontach.' : ''}',
      code: code,
      actionLabel: 'Przekaż',
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(syncServiceProvider).transferUnit(member);
      await _loadMembers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Jednostka przekazana: ${member.label}')));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Nie udało się przekazać: '
            '${describeSyncError(e)}');
      }
    }
  }

  Future<void> _revoke(UnitMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Odbierz dostęp'),
        content: Text(
          '${member.label} straci dostęp do danych jednostki. '
          'Dane już pobrane na jego telefon pozostaną tam, ale nie będzie '
          'ich dalej synchronizować.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anuluj'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: OspTheme.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Odbierz'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(syncServiceProvider).revokeMember(member);
      await _loadMembers();
    } on LastPersonalAdminException catch (e) {
      if (mounted) setState(() => _error = '$e');
    } catch (e) {
      if (mounted) setState(() => _error = 'Nie udało się odebrać: $e');
    }
  }

  static bool _isMe(SyncState s, UnitMember m) =>
      (s.userEmail ?? '').trim().toLowerCase() == m.email.trim().toLowerCase();

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(syncStateProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Członkowie jednostki',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Zanim ktoś dołączy kodem, musi być na liście zaproszonych ze '
          'swoim adresem — samo podanie kodu nie wystarczy. Kod wysyłasz '
          'sam: SMS-em, komunikatorem albo e-mailem.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        if (_error != null) ...[
          Text(_error!,
              style: const TextStyle(color: Colors.red, fontSize: 12)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: _loading ? null : _invite,
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Zaproś do jednostki'),
        ),
        TextButton.icon(
          onPressed: () => showSharedAccountGuide(context),
          icon: const Icon(Icons.help_outline, size: 18),
          label: const Text('Tablet w samochodzie — krok po kroku'),
        ),
        const SizedBox(height: 8),
        if (_members == null)
          TextButton.icon(
            onPressed: _loading ? null : _loadMembers,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.group, size: 18),
            label: const Text('Pokaż członków'),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              membersSummary(_members!),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          for (final m in _members!)
            _MemberTile(
              member: m,
              isFounder: syncState.isFounder(m.email),
              sharedDevice: syncState.isSharedDevice(m.email),
              isAdmin: syncState.isAdmin(m.email),
              isMe: _isMe(syncState, m),
              // Przekazuje założyciel na własnym koncie — komuś, kto już
              // dołączył (feature/092).
              canTransfer: syncState.isFounder(syncState.userEmail ?? '') &&
                  !syncState.isSharedAccount &&
                  !_isMe(syncState, m) &&
                  !m.invited,
              onToggleAdmin: (v) => _toggleAdmin(m, v),
              onToggleShared: (v) => _toggleShared(m, v),
              onRevoke: () => _revoke(m),
              onTransfer: () => _transfer(m),
            ),
          TextButton.icon(
            onPressed: _loading ? null : _loadMembers,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Odśwież listę'),
          ),
        ],
      ],
    );
  }
}

/// Ile osób dołączyło i ile zaproszeń czeka — nad listą członków.
@visibleForTesting
String membersSummary(List<UnitMember> members) {
  final waiting = members.where((m) => m.invited).length;
  final joined = members.length - waiting;
  return 'W jednostce: $joined'
      '${waiting > 0 ? ' · zaproszeni, którzy jeszcze nie dołączyli: $waiting' : ''}';
}

enum _MemberAction { admin, shared, transfer, revoke }

class _MemberTile extends StatelessWidget {
  final UnitMember member;
  final bool isFounder;

  /// Wspólne urządzenie jednostki ([SyncState.isSharedDevice]).
  final bool sharedDevice;
  final bool isAdmin;
  final bool isMe;

  /// W menu „Przekaż jednostkę” — tylko u założyciela (feature/092).
  final bool canTransfer;

  final ValueChanged<bool> onToggleAdmin;
  final ValueChanged<bool> onToggleShared;
  final VoidCallback onRevoke;
  final VoidCallback onTransfer;

  const _MemberTile({
    required this.member,
    required this.isFounder,
    this.sharedDevice = false,
    required this.isAdmin,
    required this.isMe,
    this.canTransfer = false,
    required this.onToggleAdmin,
    required this.onToggleShared,
    required this.onRevoke,
    required this.onTransfer,
  });

  String get _role {
    if (sharedDevice) {
      if (isFounder && isAdmin) {
        return 'Wspólne urządzenie — administrator, dopóki nikt inny nim '
            'nie jest';
      }
      return 'Wspólne urządzenie — jak zwykły członek, pyta, kto wpisuje';
    }
    if (isFounder || member.isOwner) return 'Założyciel — stały administrator';
    return isAdmin ? 'Administrator' : 'Użytkownik';
  }

  @override
  Widget build(BuildContext context) {
    // Założyciel zawsze zostaje administratorem i nie da się go usunąć —
    // inaczej jednostka mogłaby zostać bez nikogo, kto może nią zarządzać.
    final locked = isFounder || member.isOwner;
    // Imię z konta Google (zapisane przy dołączeniu), a pod nim adres.
    final named = member.label != member.email;
    final me = isMe ? '  (Ty)' : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.label + me,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (named)
                    Text(
                      member.email,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 2),
                  Text(
                    _role,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    memberStatus(member, DateTime.now()),
                    style: TextStyle(
                      fontSize: 12,
                      color: member.invited
                          ? OspTheme.attention
                          : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<_MemberAction>(
              tooltip: 'Rola i dostęp',
              onSelected: (action) => switch (action) {
                _MemberAction.admin => onToggleAdmin(!isAdmin),
                _MemberAction.shared => onToggleShared(!sharedDevice),
                _MemberAction.transfer => onTransfer(),
                _MemberAction.revoke => onRevoke(),
              },
              itemBuilder: (_) => [
                if (!locked)
                  CheckedPopupMenuItem(
                    value: _MemberAction.admin,
                    checked: isAdmin,
                    child: const Text('Administrator'),
                  ),
                CheckedPopupMenuItem(
                  value: _MemberAction.shared,
                  checked: sharedDevice,
                  child: const Text('Wspólne urządzenie (tablet)'),
                ),
                if (canTransfer)
                  const PopupMenuItem(
                    value: _MemberAction.transfer,
                    child: Text('Przekaż jednostkę'),
                  ),
                if (!locked) ...[
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: _MemberAction.revoke,
                    child: Text('Odbierz dostęp',
                        style: TextStyle(color: OspTheme.danger)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Okno „Zaproś strażaka" — z własnym polem adresu.
///
/// Pole zwalnia okno dopiero po zamknięciu. Wcześniej ekran zwalniał je
/// zaraz po wybraniu przycisku, a okno w trakcie znikania jeszcze z niego
/// korzystało (test z feature/068 wykrył błąd „used after being disposed").
class _InviteDialog extends StatefulWidget {
  const _InviteDialog();

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _controller = TextEditingController();

  /// Wspólne urządzenie jednostki — np. tablet w wozie na koncie jednostki.
  bool _shared = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Pole adresu od razu otwiera klawiaturę — na mniejszym telefonie
      // okno się nie mieściło i „Wspólne urządzenie jednostki” nie dało
      // się zaznaczyć (Dawid 18.12.2026).
      scrollable: true,
      title: const Text('Zaproś do jednostki'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Podaj adres e-mail, którym ta osoba loguje się w aplikacji. '
            'Trafi na listę zaproszonych, a kod zaproszenia wyślesz jej '
            'w następnym kroku.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Adres e-mail',
              hintText: 'np. jan.kowalski@gmail.com',
            ),
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _shared,
            onChanged: (v) => setState(() => _shared = v ?? false),
            title: const Text('Wspólne urządzenie jednostki'),
            subtitle: const Text(
              'Np. tablet w wozie na koncie jednostki — przy wpisach '
              'zapyta, kto wpisuje.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Anuluj'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(
              context, (email: _controller.text.trim(), shared: _shared)),
          child: const Text('Zaproś'),
        ),
      ],
    );
  }
}

/// Czy i kiedy osoba dołączyła (feature/080), np.
/// „W aplikacji od 25.11.2026 · ostatnio dziś 14:05 · wersja 1.9.20".
@visibleForTesting
String memberStatus(UnitMember member, DateTime now) {
  if (member.invited) return 'Zaproszony — jeszcze nie dołączył';
  final parts = <String>[
    if (member.joinedAt != null)
      'W aplikacji od ${TimeFormat.date(member.joinedAt!)}',
    if (member.lastSyncAt != null) 'ostatnio ${_when(member.lastSyncAt!, now)}',
    if (member.appVersion.isNotEmpty) 'wersja ${member.appVersion}',
  ];
  return parts.isEmpty ? 'W aplikacji' : parts.join(' · ');
}

String _when(DateTime at, DateTime now) {
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  final days = today.difference(day).inDays;
  if (days == 0) return 'dziś ${TimeFormat.hhmm(at)}';
  if (days == 1) return 'wczoraj ${TimeFormat.hhmm(at)}';
  return TimeFormat.date(at);
}
