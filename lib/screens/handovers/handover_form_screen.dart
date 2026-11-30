import '../../core/utils/bottom_inset.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/handover_property_kinds.dart';
import '../../core/constants/handover_recipient_types.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/location_service.dart';
import '../../widgets/entered_by_field.dart';
import '../../widgets/firefighter_picker.dart';
import '../../core/theme/osp_theme.dart';
import '../../core/utils/time_format.dart';
import '../../widgets/navigation.dart';

/// Formularz „Potwierdzenie przekazania terenu, obiektu lub mienia".
/// Jeden ekran (nie kreator) — pola są prostsze niż w wyjeździe.
class HandoverFormScreen extends ConsumerStatefulWidget {
  final String? handoverId;
  const HandoverFormScreen({super.key, this.handoverId});

  @override
  ConsumerState<HandoverFormScreen> createState() =>
      _HandoverFormScreenState();
}

class _HandoverFormScreenState extends ConsumerState<HandoverFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Wpisano coś, czego jeszcze nie zapisano — wyjście pyta o zgodę.
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  final _eventLocationController = TextEditingController();
  final _recipientTypeOtherController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientAddressController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _propertyDescriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _signLocalityController = TextEditingController();

  /// Czy miejscowość w stopce wpisał człowiek, czy podstawiła ją aplikacja.
  ///
  /// Bez tego rozróżnienia nie da się jednocześnie spełnić dwóch wymagań:
  /// nie kasować tego, co ktoś wpisał ręcznie, i jednocześnie nadążać za
  /// zmianą źródła adresu. Wcześniejszy warunek „aktualizuj tylko gdy puste”
  /// spełniał pierwsze kosztem drugiego — po pobraniu adresu z GPS albo po
  /// zmianie powiązanego wyjazdu w stopce zostawała poprzednia miejscowość.
  bool _signLocalityEditedByUser = false;

  /// Miejsce i data wstawione z ostatnio wybranego wyjazdu. Zmiana wyjazdu
  /// podmienia tylko pola, które nadal mają te wartości — wpisanych ręcznie
  /// nie rusza (fix/087).
  String? _autoLocation;
  DateTime? _autoDate;

  late DateTime _eventDate;
  late TimeOfDay _eventTime;
  late DateTime _signDate;
  String? _recipientType;
  String? _propertyKind;
  String? _handoverFirefighterId;
  String? _linkedReportId;
  bool _locating = false;

  /// „Kto wpisuje?" wybrane ręcznie — tylko na wspólnym koncie jednostki.
  String? _enteredById;
  bool _enteredByMissing = false;

  /// Wybrany „Kto wpisuje?", a bez wyboru przekazujący — zwykle to on
  /// wypełnia potwierdzenie.
  String? get _enteredBy => _enteredById ?? _handoverFirefighterId;

  bool get _isEditing => widget.handoverId != null;

  /// Podpowiada miejsce zdarzenia na podstawie GPS. Wynik wpisujemy do
  /// zwykłego pola tekstowego — użytkownik może go dowolnie poprawić, bo
  /// GPS potrafi się mylić, a bez internetu adresu w ogóle nie ustalimy.
  Future<void> _fillAddressFromGps() async {
    setState(() => _locating = true);
    try {
      final address = await LocationService.currentAddress();
      if (!mounted) return;
      if (address.isEmpty) {
        _showSnack('Nie udało się ustalić adresu — wpisz go ręcznie.');
        return;
      }
      setState(() {
        _eventLocationController.text = address.oneLine;
        // Świadome pobranie adresu z GPS jest silniejszą deklaracją niż to,
        // co w stopce zostało z wcześniejszego wyboru — nadpisujemy nawet
        // wpis ręczny, bo użytkownik właśnie poprosił o adres stąd.
        if (address.locality.isNotEmpty) {
          _signLocalityController.text = address.locality;
          _signLocalityEditedByUser = false;
        }
      });
      _showSnack('Wstawiono adres z GPS — sprawdź i popraw w razie potrzeby.',
          ok: true);
    } on LocationFailure catch (e) {
      if (mounted) _showSnack(e.message);
    } catch (e) {
      if (mounted) _showSnack('Błąd lokalizacji: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showSnack(String text, {bool ok = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: ok ? OspTheme.success : Colors.orange[800],
    ));
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _eventDate = DateTime(now.year, now.month, now.day);
    _eventTime = TimeOfDay.fromDateTime(now);
    _signDate = DateTime(now.year, now.month, now.day);

    // Miejscowość w stopce zostaje pusta — uzupełnia ją przycisk GPS
    // („Wstaw adres z GPS") albo użytkownik ręcznie. Formularz wypełnia
    // się zwykle na miejscu zdarzenia, więc miejscowość jednostki z
    // ustawień bywałaby po prostu nieprawdziwa.

    if (_isEditing) {
      final db = ref.read(databaseServiceProvider);
      final h = db.getHandover(widget.handoverId!);
      if (h != null) {
        _linkedReportId = h.reportId;
        _eventLocationController.text = h.eventLocation;
        _eventDate = h.eventDate;
        _eventTime = TimeOfDay.fromDateTime(h.eventTime);
        _recipientType = h.recipientType;
        _recipientTypeOtherController.text = h.recipientTypeOther ?? '';
        _recipientNameController.text = h.recipientName;
        _recipientAddressController.text = h.recipientAddress;
        _recipientPhoneController.text = h.recipientPhone;
        _propertyDescriptionController.text = h.propertyDescription;
        _propertyKind = h.propertyKind;
        _notesController.text = h.notes ?? '';
        _handoverFirefighterId = h.handoverFirefighterId;
        _enteredById = h.enteredById;
        _signLocalityController.text = h.signLocality;
        // Zapisany druk ma już ustaloną miejscowość — traktujemy ją jak
        // decyzję autora, a nie jak wartość do podmiany.
        _signLocalityEditedByUser = h.signLocality.trim().isNotEmpty;
        _signDate = h.signDate;
        // Miejsce i data zapisane z powiązanego wyjazdu (bez ręcznej
        // poprawki) zmieniają się razem z wyjazdem jak w nowym przekazaniu.
        final report =
            h.reportId == null ? null : db.getReport(h.reportId!);
        if (report != null) {
          if (h.eventLocation == _reportPlace(report)) {
            _autoLocation = h.eventLocation;
          }
          if (DateUtils.isSameDay(h.eventDate, report.date)) {
            _autoDate = h.eventDate;
          }
        }
      }
    }
  }

  static String _reportPlace(Report report) =>
      [report.addressLocality, report.addressStreet]
          .where((s) => s.isNotEmpty)
          .join(', ');

  @override
  void dispose() {
    _eventLocationController.dispose();
    _recipientTypeOtherController.dispose();
    _recipientNameController.dispose();
    _recipientAddressController.dispose();
    _recipientPhoneController.dispose();
    _propertyDescriptionController.dispose();
    _notesController.dispose();
    _signLocalityController.dispose();
    super.dispose();
  }

  /// Wybór wyjazdu uzupełnia miejsce i datę zdarzenia — ale nie te, które
  /// ktoś poprawił ręcznie, i nigdy godziny. Na druku to „W dniu … o godzinie
  /// … przekazuję", czyli chwila przekazania po działaniach, a nie godzina
  /// wyjazdu z remizy (fix/087).
  void _applyReport(Report? report) {
    setState(() {
      _linkedReportId = report?.id;
      if (report != null) {
        final place = _reportPlace(report);
        final location = _eventLocationController.text.trim();
        if (location.isEmpty || location == _autoLocation) {
          _eventLocationController.text = place;
          _autoLocation = place;
        }
        final today = DateUtils.dateOnly(DateTime.now());
        if (_autoDate == null
            ? (!_isEditing && DateUtils.isSameDay(_eventDate, today))
            : DateUtils.isSameDay(_eventDate, _autoDate)) {
          _eventDate = report.date;
          _autoDate = report.date;
        }

        // Stopka „Miejscowość… dnia…” idzie za wybranym wyjazdem, dopóki
        // użytkownik nie wpisze tam czegoś sam. Zmiana powiązanego wyjazdu
        // musi zmieniać też miejscowość — inaczej na druku zostaje ta
        // z poprzednio wybranego zdarzenia.
        if (!_signLocalityEditedByUser &&
            report.addressLocality.trim().isNotEmpty) {
          _signLocalityController.text = report.addressLocality.trim();
        }
      }
    });
  }

  Future<void> _onSave() async {
    final shared = ref.read(syncStateProvider).isSharedAccount;
    final askEnteredBy = shared && ref.read(firefightersProvider).isNotEmpty;
    if (askEnteredBy && _enteredBy == null) {
      setState(() => _enteredByMissing = true);
    }
    if (!_formKey.currentState!.validate()) return;
    if (askEnteredBy && _enteredBy == null) return;

    // Bez numeru telefonu: przejmujący ma prawo go nie podać (dane osobowe),
    // więc jego brak nie jest niedopatrzeniem do zgłaszania przy zapisie.
    final missing = <String>[
      if (_recipientNameController.text.trim().isEmpty)
        'imię i nazwisko przejmującego',
      if (_recipientType == null) 'rodzaj podmiotu przejmującego',
      if (_propertyKind == null) 'rodzaj przekazywanego (teren/obiekt/mienie)',
      if (_handoverFirefighterId == null) 'przekazujący strażak',
    ];
    if (missing.isNotEmpty) {
      final proceed = await _confirmIncomplete(missing);
      if (proceed != true) return;
    }

    final now = DateTime.now();
    final eventDateTime = DateTime(
      _eventDate.year,
      _eventDate.month,
      _eventDate.day,
      _eventTime.hour,
      _eventTime.minute,
    );
    final syncState = ref.read(syncStateProvider);

    if (_isEditing) {
      final db = ref.read(databaseServiceProvider);
      final h = db.getHandover(widget.handoverId!);
      if (h != null) {
        h
          ..reportId = _linkedReportId
          ..eventLocation = _eventLocationController.text.trim()
          ..eventDate = _eventDate
          ..eventTime = eventDateTime
          ..recipientType = _recipientType
          ..recipientTypeOther = _recipientType == HandoverRecipientTypes.other
              ? _recipientTypeOtherController.text.trim()
              : null
          ..recipientName = _recipientNameController.text.trim()
          ..recipientAddress = _recipientAddressController.text.trim()
          ..recipientPhone = _recipientPhoneController.text.trim()
          ..propertyDescription = _propertyDescriptionController.text.trim()
          ..propertyKind = _propertyKind
          ..notes = _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim()
          ..handoverFirefighterId = _handoverFirefighterId
          ..signLocality = _signLocalityController.text.trim()
          ..signDate = _signDate
          // Poprawka z prywatnego konta nie kasuje, kto wpisał na tablecie.
          ..enteredById = shared ? _enteredBy : h.enteredById
          ..updatedAt = now;
        await ref.read(handoversProvider.notifier).update(h);
        if (mounted) _afterSave(h.id);
      }
      return;
    }

    final handover = PropertyHandover(
      id: const Uuid().v4(),
      reportId: _linkedReportId,
      eventLocation: _eventLocationController.text.trim(),
      eventDate: _eventDate,
      eventTime: eventDateTime,
      recipientType: _recipientType,
      recipientTypeOther: _recipientType == HandoverRecipientTypes.other
          ? _recipientTypeOtherController.text.trim()
          : null,
      recipientName: _recipientNameController.text.trim(),
      recipientAddress: _recipientAddressController.text.trim(),
      recipientPhone: _recipientPhoneController.text.trim(),
      propertyDescription: _propertyDescriptionController.text.trim(),
      propertyKind: _propertyKind,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      handoverFirefighterId: _handoverFirefighterId,
      signLocality: _signLocalityController.text.trim(),
      signDate: _signDate,
      createdAt: now,
      updatedAt: now,
      createdBy: syncState.userEmail ?? '',
      enteredById: shared ? _enteredBy : null,
    );
    await ref.read(handoversProvider.notifier).add(handover);
    if (mounted) _afterSave(handover.id);
  }

  /// Po zapisie — tak jak przy dodawaniu wyjazdu — przechodzimy od razu do
  /// ekranu szczegółów, skąd można wydrukować lub wysłać potwierdzenie.
  void _afterSave(String handoverId) {
    final syncState = ref.read(syncStateProvider);
    final inUnit = syncState.isConnected && syncState.unitId != null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(inUnit
            ? 'Przekazanie mienia zapisane. Wysyłanie na serwer jednostki…'
            : 'Przekazanie mienia zapisane lokalnie.'),
        backgroundColor: OspTheme.success,
        duration: const Duration(seconds: 3),
      ),
    );
    context.go('/handovers/view/$handoverId');
  }

  Future<bool?> _confirmIncomplete(List<String> missing) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Niepełne dane'),
        content: Text(
          'Nie uzupełniono: ${missing.join(', ')}.\n\n'
          'Możesz zapisać mimo to i uzupełnić brakujące pola ręcznie na '
          'wydruku, albo wrócić i je wypełnić.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Wróć do formularza'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Zapisz mimo to'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider);
    final firefighters = ref.watch(firefightersProvider);
    final selectedHandoverFF = _handoverFirefighterId == null
        ? null
        : firefighters
            .where((f) => f.id == _handoverFirefighterId)
            .firstOrNull;

    return LeaveGuard(dirty: _dirty, child: Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edytuj przekazanie mienia' : 'Nowe przekazanie mienia',
        ),
        actions: [HomeButton(confirmLeave: _dirty)],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + context.bottomInset()),
        child: Form(
          key: _formKey,
          onChanged: _markDirty,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reports.isNotEmpty) ...[
                Text(
                  'Powiązany wyjazd (opcjonalnie)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _linkedReportId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.local_fire_department),
                    hintText: 'Brak powiązania',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Brak powiązania'),
                    ),
                    ...reports.map(
                      (r) => DropdownMenuItem<String?>(
                        value: r.id,
                        child: Text(
                          '${r.reportNumber} — ${r.addressLocality}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (id) {
                    final report =
                        id == null ? null : reports.where((r) => r.id == id).firstOrNull;
                    _applyReport(report);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Wybór wyjazdu uzupełni miejsce i datę zdarzenia poniżej — '
                  'możesz je jeszcze poprawić. Godzinę przekazania wpisz sam.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
              ],

              Text(
                'Zdarzenie',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _eventLocationController,
                decoration: InputDecoration(
                  labelText: 'Miejsce zdarzenia',
                  hintText: 'Miejscowość, adres',
                  prefixIcon: const Icon(Icons.place),
                  suffixIcon: IconButton(
                    icon: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    tooltip: 'Wstaw adres z GPS',
                    onPressed: _locating ? null : _fillAddressFromGps,
                  ),
                ),
                textCapitalization: TextCapitalization.words,
                maxLength: 150,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Podaj miejsce zdarzenia'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: 'Data zdarzenia',
                      value: _eventDate,
                      onChanged: (d) => setState(() => _eventDate = d),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimeField(
                      label: 'Godzina',
                      value: _eventTime,
                      onChanged: (t) => setState(() => _eventTime = t),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              Text(
                'Przejmujący',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _recipientType,
                decoration: const InputDecoration(
                  labelText: 'Rodzaj podmiotu przejmującego',
                  hintText: 'Nie wybrano',
                  prefixIcon: Icon(Icons.badge),
                ),
                isExpanded: true,
                items: HandoverRecipientTypes.all
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _recipientType = v),
              ),
              if (_recipientType == null) ...[
                const SizedBox(height: 8),
                const _WarningBanner(
                  text: 'Nie wybrano rodzaju podmiotu przejmującego — na '
                      'wydruku ta pozycja zostanie pusta, do ręcznego '
                      'skreślenia długopisem.',
                ),
              ],
              if (_recipientType == HandoverRecipientTypes.other) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _recipientTypeOtherController,
                  decoration: const InputDecoration(
                    labelText: 'Podaj rodzaj podmiotu',
                    prefixIcon: Icon(Icons.edit),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 80,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Podaj rodzaj podmiotu'
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientNameController,
                decoration: const InputDecoration(
                  labelText: 'Imię i nazwisko',
                  prefixIcon: Icon(Icons.person),
                ),
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientAddressController,
                decoration: const InputDecoration(
                  labelText: 'Adres służbowy lub zamieszkania',
                  prefixIcon: Icon(Icons.home),
                ),
                textCapitalization: TextCapitalization.words,
                maxLength: 150,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Numer telefonu (opcjonalnie)',
                  prefixIcon: Icon(Icons.phone),
                  helperText: 'Można pominąć, jeśli przejmujący nie chce '
                      'go podać',
                  helperMaxLines: 2,
                ),
                keyboardType: TextInputType.phone,
                maxLength: 20,
              ),

              const SizedBox(height: 24),
              Text(
                'Przekazywane mienie',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _propertyKind,
                decoration: const InputDecoration(
                  labelText: 'Rodzaj przekazywanego',
                  hintText: 'Nie wybrano',
                  prefixIcon: Icon(Icons.category),
                ),
                isExpanded: true,
                items: HandoverPropertyKinds.all
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _propertyKind = v),
              ),
              if (_propertyKind == null) ...[
                const SizedBox(height: 8),
                const _WarningBanner(
                  text: 'Nie wybrano rodzaju (teren / obiekt / mienie) — na '
                      'wydruku żadna pozycja nie zostanie skreślona, do '
                      'ręcznego uzupełnienia długopisem.',
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _propertyDescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Opis przekazywanego',
                  hintText: 'Co dokładnie jest przekazywane do nadzoru...',
                  prefixIcon: Icon(Icons.inventory_2),
                  alignLabelWithHint: true,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                maxLength: 400,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Opisz przekazywany teren, obiekt lub mienie'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Uwagi szczegółowe',
                  prefixIcon: Icon(Icons.note),
                  alignLabelWithHint: true,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                maxLength: 400,
              ),

              const SizedBox(height: 24),
              Text(
                'Przekazujący i podpis',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              // Panel z wyszukiwarką zamiast listy rozwijanej — przy
              // kilkudziesięciu ratownikach przewijanie było uciążliwe.
              InkWell(
                onTap: () async {
                  final result = await showFirefighterPicker(
                    context: context,
                    firefighters: firefighters,
                    title: 'Wybierz przekazującego',
                  );
                  if (result == null) return; // zamknięto bez wyboru
                  setState(() =>
                      _handoverFirefighterId = result.firefighter?.id);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Przekazujący (stopień, nazwisko i imię)',
                    prefixIcon: Icon(Icons.military_tech),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedHandoverFF == null
                              ? 'Nie wybrano'
                              : selectedHandoverFF.lastNameFirst,
                          overflow: TextOverflow.ellipsis,
                          style: selectedHandoverFF == null
                              ? TextStyle(color: Colors.grey[600])
                              : null,
                        ),
                      ),
                      Icon(Icons.search, color: Colors.grey[600]),
                    ],
                  ),
                ),
              ),
              if (_handoverFirefighterId == null) ...[
                const SizedBox(height: 8),
                _WarningBanner(
                  text: firefighters.isEmpty
                      ? 'Nie masz jeszcze dodanych ratowników — pole '
                          '„Przekazujący" na wydruku zostanie puste, do '
                          'uzupełnienia długopisem.'
                      : 'Nie wybrano przekazującego — pole na wydruku '
                          'zostanie puste, do uzupełnienia długopisem.',
                ),
              ],
              if (ref.watch(syncStateProvider).isSharedAccount &&
                  firefighters.isNotEmpty) ...[
                const SizedBox(height: 16),
                EnteredByField(
                  firefighters: firefighters,
                  selectedId: _enteredBy,
                  missing: _enteredByMissing && _enteredBy == null,
                  onChanged: (id) => setState(() {
                    _enteredById = id;
                    _enteredByMissing = false;
                  }),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _signLocalityController,
                      decoration: const InputDecoration(
                        labelText: 'Miejscowość',
                        hintText: 'z GPS lub ręcznie',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      textCapitalization: TextCapitalization.words,
                      maxLength: 50,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Podaj miejscowość' : null,
                      // Od tego momentu miejscowość należy do użytkownika
                      // i nie podmieniamy jej przy zmianie wyjazdu.
                      onChanged: (_) => _signLocalityEditedByUser = true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateField(
                      label: 'Dnia',
                      value: _signDate,
                      onChanged: (d) => setState(() => _signDate = d),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _onSave,
                icon: const Icon(Icons.save),
                label: Text(
                  _isEditing ? 'Zapisz zmiany' : 'Zapisz przekazanie mienia',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OspTheme.success,
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    ));
  }
}

class _WarningBanner extends StatelessWidget {
  final String text;
  const _WarningBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[300]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange[800], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: Colors.orange[900]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
          locale: const Locale('pl'),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(TimeFormat.date(value)),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;

  const _TimeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: value,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!,
            );
          },
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.access_time),
        ),
        child: Text(
          TimeFormat.hhmmOf(value),
        ),
      ),
    );
  }
}
