import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/bottom_inset.dart';
import '../../core/utils/time_format.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/equipment_usage.dart';
import '../../services/trip_from_report.dart';
import '../../core/theme/osp_theme.dart';
import '../../widgets/action_strip.dart';
import '../../widgets/navigation.dart';
import '../../widgets/person_field.dart';

/// Dodawanie i edycja jednego przejazdu — jednego wiersza karty drogowej.
///
/// Sedno ekranu to licznik. Kierowca wpisuje **jedną liczbę**: stan po
/// powrocie do jednostki. Stan przed wyjazdem aplikacja podstawia z poprzedniego
/// przejazdu tego pojazdu i pokazuje jako zablokowany — do odblokowania
/// kłódką, gdy ktoś pojechał i nie odnotował.
class TripFormScreen extends ConsumerStatefulWidget {
  final String? tripId;
  final String? initialVehicleId;

  const TripFormScreen({super.key, this.tripId, this.initialVehicleId});

  bool get isEdit => tripId != null;

  @override
  ConsumerState<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends ConsumerState<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Wpisano coś, czego jeszcze nie zapisano — wyjście pyta o zgodę.
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  late String _vehicleId;
  late DateTime _date;
  TimeOfDay? _departure;
  TimeOfDay? _return;

  /// Pobyt na miejscu — drugi i trzeci punkt dwóch wierszy karty drogowej
  /// (przyjazd na miejsce, wyjazd z miejsca).
  TimeOfDay? _sceneArrival;
  TimeOfDay? _sceneDeparture;
  String _purpose = TripPurposes.economic;

  final _dispatcherCtrl = TextEditingController();
  final _routeFromCtrl = TextEditingController();
  final _routeToCtrl = TextEditingController();
  final _driverCtrl = TextEditingController();
  final _odometerEndCtrl = TextEditingController();
  final _odometerStartCtrl = TextEditingController();
  final _sceneOdometerCtrl = TextEditingController();
  final _idleCtrl = TextEditingController();
  final _extrasCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  /// Rozbicie pracy urządzeń specjalnych — edytowane w miejscu, więc
  /// trzymane jako lista modeli, a nie kontrolery tekstowe.
  final List<TripEquipmentUse> _equipment = [];

  String? _driverId;

  /// Czy stan przed wyjazdem jest wpisywany ręcznie zamiast z łańcucha.
  bool _manualStart = false;

  /// Czy dysponent jest wpisywany z ręki zamiast wybierany z załogi.
  bool _dispatcherManual = false;

  VehicleTrip? _existing;

  /// Kopia pól pochodzących z raportu z chwili otwarcia formularza.
  ///
  /// Nie [_existing]: Hive zwraca ciągle tę samą instancję, a uzgadnianie
  /// w tle (start aplikacji, synchronizacja) zmienia ją w miejscu. Porównanie
  /// z nią brało poprawkę kolegi za zmianę wpisaną tutaj.
  VehicleTrip? _asLoaded;
  bool _loaded = false;

  @override
  void dispose() {
    _dispatcherCtrl.dispose();
    _routeFromCtrl.dispose();
    _routeToCtrl.dispose();
    _driverCtrl.dispose();
    _odometerEndCtrl.dispose();
    _odometerStartCtrl.dispose();
    _sceneOdometerCtrl.dispose();
    _idleCtrl.dispose();
    _extrasCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _loadOnce() {
    if (_loaded) return;
    _loaded = true;

    final db = ref.read(databaseServiceProvider);
    final vehicles = ref.read(vehiclesProvider);

    if (widget.isEdit) {
      final trip = db.getTrip(widget.tripId!);
      if (trip != null) {
        _existing = trip;
        _asLoaded = VehicleTrip(
          id: trip.id,
          vehicleId: trip.vehicleId,
          date: trip.date,
          departureTime: trip.departureTime,
          returnTime: trip.returnTime,
          routeTo: trip.routeTo,
          driverId: trip.driverId,
          driverName: trip.driverName,
          reportId: trip.reportId,
          createdAt: trip.createdAt,
          updatedAt: trip.updatedAt,
          overriddenFields: List.of(trip.overriddenFields),
        );
        _vehicleId = trip.vehicleId;
        _date = trip.date;
        _departure = TimeOfDay.fromDateTime(trip.departureTime);
        _return = trip.returnTime == null
            ? null
            : TimeOfDay.fromDateTime(trip.returnTime!);
        _sceneArrival = trip.sceneArrivalTime == null
            ? null
            : TimeOfDay.fromDateTime(trip.sceneArrivalTime!);
        _sceneDeparture = trip.sceneDepartureTime == null
            ? null
            : TimeOfDay.fromDateTime(trip.sceneDepartureTime!);
        // Połowa drogi wpisana sama zostaje w polu pusta (podpowiedź), żeby
        // po poprawce licznika liczyła się od nowa, a nie została stara.
        final scene = trip.sceneOdometer;
        _sceneOdometerCtrl.text = scene == null ||
                scene ==
                    VehicleTrip.halfwayOdometer(
                        trip.odometerStart, trip.odometerEnd)
            ? ''
            : '$scene';
        _purpose = trip.purpose;
        _dispatcherCtrl.text = trip.dispatcherName;
        _routeFromCtrl.text = trip.routeFrom;
        _routeToCtrl.text = trip.routeTo;
        _driverCtrl.text = trip.driverName;
        _driverId = trip.driverId;
        _manualStart = trip.odometerStartManual;
        _odometerStartCtrl.text = trip.odometerStart?.toString() ?? '';
        _odometerEndCtrl.text = trip.odometerEnd?.toString() ?? '';
        _equipment
          ..clear()
          ..addAll(trip.equipmentUse.map((e) => TripEquipmentUse(
              name: e.name,
              minutes: e.minutes,
              equipmentId: e.equipmentId,
              operatorName: e.operatorName,
              operatorId: e.operatorId)));
        // Przejazd sprzed listy urzadzen ma tylko liczbe minut — pokazujemy
        // ja jako jedna pozycje bez nazwy, zeby dalo sie ja uzupelnic zamiast
        // tracic.
        if (_equipment.isEmpty && (trip.specialEquipmentMinutes ?? 0) > 0) {
          _equipment.add(TripEquipmentUse(
              name: '', minutes: trip.specialEquipmentMinutes!));
        }
        _idleCtrl.text = trip.idleMinutes?.toString() ?? '';
        _extrasCtrl.text = trip.extras;
        _notesCtrl.text = trip.notes ?? '';

        _loadCrewOfLinkedReport();

        // Wyjazd alarmowy dopisuje się bez dysponenta — podpowiadamy dowódcę
        // tego zastępu, bo to on w praktyce dysponuje pojazdem.
        if (_dispatcherCtrl.text.trim().isEmpty) {
          final commander = _crewOfLinkedReport.firstOrNull;
          if (commander != null) _dispatcherCtrl.text = commander.lastNameFirst;
        }
        return;
      }
    }

    // Nowy przejazd
    _vehicleId = widget.initialVehicleId ??
        (vehicles.isNotEmpty ? vehicles.first.id : '');
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    _departure = TimeOfDay.fromDateTime(now);

    // Trasa prawie zawsze zaczyna się w remizie — podpowiadamy jej adres
    // z danych jednostki, ale zostaje edytowalny.
    _routeFromCtrl.text = ref.read(unitConfigProvider).stationAddress;
  }

  /// Załoga tego pojazdu z powiązanego wyjazdu alarmowego.
  ///
  /// Kolejność ma znaczenie: **dowódca pierwszy**, bo to on trafia do pola
  /// dysponenta jako podpowiedź. Dalej kierowca i reszta zastępu.
  ///
  /// Pusta lista dla przejazdów gospodarczych — tam nie ma z czego wybierać
  /// i pole zostaje zwykłym wpisem z podpowiedziami ze wszystkich ratowników.
  List<Firefighter> _crewOfLinkedReport = const [];

  void _loadCrewOfLinkedReport() {
    final reportId = _existing?.reportId;
    if (reportId == null || _vehicleId.isEmpty) {
      _crewOfLinkedReport = const [];
      return;
    }
    final db = ref.read(databaseServiceProvider);
    final report = db.getReport(reportId);
    final crew = report?.crewAssignments
        .where((c) => c.vehicleId == _vehicleId)
        .firstOrNull;
    if (crew == null) {
      _crewOfLinkedReport = const [];
      return;
    }

    final ids = <String>[
      if (crew.commanderId != null && crew.commanderId!.isNotEmpty)
        crew.commanderId!,
      if (crew.driverId != null && crew.driverId!.isNotEmpty) crew.driverId!,
      ...crew.crewMemberIds.where((id) => id.isNotEmpty),
    ];

    final seen = <String>{};
    _crewOfLinkedReport = [
      for (final id in ids)
        if (seen.add(id)) db.getFirefighter(id),
    ].whereType<Firefighter>().toList();
  }

  /// Stan licznika przed wyjazdem podstawiony z poprzedniego przejazdu.
  int? get _chainedStart {
    if (_vehicleId.isEmpty) return null;
    return ref.read(databaseServiceProvider).suggestedOdometerStart(
          vehicleId: _vehicleId,
          departureTime: _departureDateTime,
          excludeTripId: widget.tripId,
        );
  }

  DateTime get _departureDateTime {
    final t = _departure ?? const TimeOfDay(hour: 0, minute: 0);
    return DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);
  }

  DateTime? get _returnDateTime => _afterDeparture(_return);
  DateTime? get _sceneArrivalDateTime => _afterDeparture(_sceneArrival);
  DateTime? get _sceneDepartureDateTime => _afterDeparture(_sceneDeparture);

  /// Godzina po odjeździe — przez północ na następny dzień, jak powrót.
  DateTime? _afterDeparture(TimeOfDay? t) {
    if (t == null) return null;
    return OvernightReturn.adjust(
      _departureDateTime,
      DateTime(_date.year, _date.month, _date.day, t.hour, t.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    _loadOnce();

    final vehicles = ref.watch(vehiclesProvider);
    final syncState = ref.watch(syncStateProvider);
    final canEdit =
        !widget.isEdit || syncState.canEditDocument(_existing?.createdBy);

    return LeaveGuard(dirty: _dirty, child: Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edytuj przejazd' : 'Nowy przejazd'),
        actions: [HomeButton(confirmLeave: _dirty)],
      ),
      body: Form(
        key: _formKey,
        onChanged: _markDirty,
        child: ListView(
          padding: context.scrollPadding(),
          children: [
            if (!canEdit) _readOnlyNotice(syncState.founderEmail),
            AbsorbPointer(
              absorbing: !canEdit,
              child: Opacity(
                opacity: canEdit ? 1 : 0.6,
                child: Column(
                  children: [
                    _vehicleField(vehicles),
                    const SizedBox(height: 14),
                    _dateAndTimes(),
                    const SizedBox(height: 20),
                    _odometerSection(),
                    const SizedBox(height: 20),
                    _equipmentField(),
                    const SizedBox(height: 20),
                    _purposeField(),
                    const SizedBox(height: 14),
                    _routeFields(),
                    const SizedBox(height: 14),
                    _driverField(),
                    const SizedBox(height: 14),
                    _dispatcherField(),
                    const SizedBox(height: 14),
                    _idleField(),
                    const SizedBox(height: 14),
                    _extrasField(),
                    const SizedBox(height: 14),
                    _notesField(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (canEdit)
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(widget.isEdit ? 'Zapisz zmiany' : 'Dodaj przejazd'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            if (widget.isEdit && canEdit)
              DeleteEntryButton(
                label: 'Usuń przejazd',
                onPressed: _confirmDelete,
              ),
          ],
        ),
      ),
    ));
  }

  Widget _readOnlyNotice(String? adminEmail) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline, color: Colors.grey[700], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ten przejazd dodał ktoś inny. Zmienić go może autor wpisu '
              'lub administrator jednostki'
              '${adminEmail != null && adminEmail.isNotEmpty ? ' ($adminEmail)' : ''}.',
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleField(List<Vehicle> vehicles) {
    // Przejazd z raportu ma identyfikator wyprowadzony z pojazdu. Po zmianie
    // wozu tutaj kolejny zapis raportu tworzył „brakujący" przejazd pod tym
    // samym identyfikatorem i kasował licznik, minuty i uwagi kierowcy.
    final fromReport = _linkedReport != null;
    return DropdownButtonFormField<String>(
      initialValue: _vehicleId.isEmpty ? null : _vehicleId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Pojazd',
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.fire_truck),
        helperText: fromReport
            ? 'Z wyjazdu alarmowego — pojazd zmienisz w składzie zastępu'
            : null,
      ),
      items: vehicles
          .map((v) => DropdownMenuItem(
                value: v.id,
                child: Text(v.name, overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      validator: (v) =>
          (v == null || v.isEmpty) ? 'Wybierz pojazd' : null,
      // Zmiana pojazdu zmienia łańcuch licznika, więc podpowiedź trzeba
      // przeliczyć od nowa.
      onChanged: fromReport
          ? null
          : (v) => setState(() => _vehicleId = v ?? ''),
    );
  }

  Widget _dateAndTimes() {
    return Column(
      children: [
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Data',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              '${_date.day.toString().padLeft(2, '0')}.'
              '${_date.month.toString().padLeft(2, '0')}.${_date.year}',
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Kolejność jak dwa wiersze karty drogowej: wyjazd (odjazd z OSP,
        // przyjazd na miejsce) i powrót (wyjazd z miejsca, przyjazd do OSP).
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _timeBox(
                label: 'Odjazd',
                value: _departure,
                onPick: (t) {
                  _departure = t;
                  _departureDayOfAction();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeBox(
                label: 'Na miejscu',
                value: _sceneArrival,
                onPick: (t) => _sceneArrival = t,
                onClear: () => _sceneArrival = null,
                clearTooltip: 'Wyczyść godzinę przyjazdu na miejsce',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _timeBox(
                label: 'Z miejsca',
                value: _sceneDeparture,
                onPick: (t) => _sceneDeparture = t,
                onClear: () => _sceneDeparture = null,
                clearTooltip: 'Wyczyść godzinę wyjazdu z miejsca',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeBox(
                label: 'Przyjazd',
                value: _return,
                onPick: (t) => _return = t,
                // Bez tego raz wpisanej godziny nie dało się cofnąć do
                // „jeszcze nie wrócił".
                onClear: () => _return = null,
                clearTooltip: 'Wyczyść godzinę przyjazdu',
                emptyHelper: 'jeszcze nie wrócił',
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
          child: Text(
            'Na karcie drogowej: wiersz wyjazdu (OSP → miejsce) i wiersz '
            '„Powrót". Godzin na miejscu nie trzeba wpisywać — puste '
            'zostaną puste na wydruku.',
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ),
        if (_linkedReport != null) _linkedReportNote(_linkedReport!),
      ],
    );
  }

  /// Godzina do wybrania z zegara; [onClear] — krzyżyk czyszczący wpis.
  Widget _timeBox({
    required String label,
    required TimeOfDay? value,
    required void Function(TimeOfDay) onPick,
    VoidCallback? onClear,
    String? clearTooltip,
    String? emptyHelper,
  }) {
    return InkWell(
      onTap: () => _pickTime(value, onPick),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
          helperText: value == null ? emptyHelper : null,
          suffixIcon: value == null || onClear == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: clearTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    _markDirty();
                    setState(onClear);
                  },
                ),
        ),
        child: Text(value?.format(context) ?? '—'),
      ),
    );
  }

  /// Odjazd wozu po północy nocnej akcji to następny dzień (fix/088) —
  /// np. drugi zastęp o 0:30 przy akcji od 23:00. Data zmienia się sama
  /// i mówimy o tym wprost.
  void _departureDayOfAction() {
    final report = _linkedReport;
    final t = _departure;
    if (report == null || t == null) return;
    final day = TripFromReport.departureDay(report,
        current: _date, hour: t.hour, minute: t.minute);
    if (day.year == _date.year &&
        day.month == _date.month &&
        day.day == _date.day) {
      return;
    }
    _date = day;
    _snack('Odjazd po północy — data przejazdu: '
        '${day.day.toString().padLeft(2, '0')}.'
        '${day.month.toString().padLeft(2, '0')}.${day.year}');
  }

  /// Wyjazd alarmowy, z którego powstał ten przejazd.
  Report? get _linkedReport {
    final id = _existing?.reportId;
    return id == null ? null : ref.read(databaseServiceProvider).getReport(id);
  }

  bool _canEditReport(Report report) =>
      ref.read(syncStateProvider).canEditDocument(report.createdBy);

  /// Mówi wprost, dokąd trafi zmiana godziny — wcześniej trafiała tylko do
  /// ewidencji i tester szukał jej na próżno w raporcie.
  Widget _linkedReportNote(Report report) {
    final canWrite = _canEditReport(report);
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(canWrite ? Icons.link : Icons.link_off,
              size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              canWrite
                  ? 'Powiązany z wyjazdem nr ${report.reportNumber} — '
                      'zmienione godziny trafią też do raportu.'
                  : 'Powiązany z wyjazdem nr ${report.reportNumber}. Raport '
                      'może poprawić jego autor lub administrator — tu '
                      'zmienisz tylko ewidencję.',
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  /// Licznik — jedyne miejsce, gdzie ten ekran różni się od zwykłego formularza.
  Widget _odometerSection() {
    final chained = _chainedStart;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OspTheme.vehiclesSurface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: OspTheme.vehiclesBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.speed, size: 19, color: OspTheme.sectionVehicles),
              const SizedBox(width: 8),
              Text('Stan licznika pojazdu',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),

          // Stan przed wyjazdem: normalnie z łańcucha i zablokowany.
          if (!_manualStart && chained != null)
            _chainedStartRow(chained)
          else
            TextFormField(
              controller: _odometerStartCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Przed wyjazdem (km)',
                border: const OutlineInputBorder(),
                isDense: true,
                // Gdy nie ma poprzedniego przejazdu, mówimy wprost, że to
                // jedyny raz. Sam komunikat „Wpisany ręcznie" brzmiał jak
                // zapowiedź, że tak już będzie zawsze.
                helperText: chained == null
                    ? 'Pierwszy przejazd tego pojazdu — przy kolejnych podstawi się sam'
                    : 'Wpisany ręcznie — zamiast stanu z poprzedniego przejazdu',
                helperMaxLines: 2,
                suffixIcon: _manualStart && chained != null
                    ? IconButton(
                        icon: const Icon(Icons.undo, size: 20),
                        tooltip: 'Wróć do wartości z poprzedniego przejazdu',
                        onPressed: () => setState(() {
                          _manualStart = false;
                          _odometerStartCtrl.clear();
                        }),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),

          const SizedBox(height: 12),
          // Ostrzeżenie w podpisie pola, a nie osobnym wierszem pod nim:
          // wstawiony między pola wiersz przebudowywał pole „Po powrocie",
          // które traciło kursor w trakcie pisania (sprawdzone na emulatorze).
          TextFormField(
            controller: _sceneOdometerCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Na miejscu (km, opcjonalnie)',
              border: const OutlineInputBorder(),
              isDense: true,
              // Puste pole pokazuje połowę drogi, która się zapisze
              // (Dawid, 18.11.2026) — etykieta u góry, żeby było ją widać.
              hintText: _sceneHalfway?.toString(),
              floatingLabelBehavior: _sceneHalfway == null
                  ? null
                  : FloatingLabelBehavior.always,
              helperText: _sceneOdometerOutOfRange
                  ? 'Licznik na miejscu jest poza zakresem przed wyjazdem – '
                      'po powrocie'
                  : _sceneHalfway != null
                      ? 'Puste — zapisze się połowa drogi: $_sceneHalfway. '
                          'Wpisz, jeśli było inaczej'
                      : 'Koniec wiersza wyjazdu i początek wiersza „Powrót" '
                          'na karcie drogowej',
              helperStyle: _sceneOdometerOutOfRange
                  ? const TextStyle(
                      fontWeight: FontWeight.w600, color: OspTheme.attention)
                  : null,
              helperMaxLines: 2,
            ),
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: 12),
          TextFormField(
            controller: _odometerEndCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Po powrocie (km)',
              border: OutlineInputBorder(),
              isDense: true,
              helperText: 'Wpisuje kierowca po powrocie do jednostki',
              helperMaxLines: 2,
            ),
            onChanged: (_) => setState(() {}),
          ),

          if (_distancePreview != null) ...[
            const SizedBox(height: 10),
            Text(
              _distancePreview! < 0
                  ? 'Licznik po powrocie jest mniejszy niż przed wyjazdem'
                  : 'Przejechano ${_distancePreview!} km',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _distancePreview! < 0
                    ? OspTheme.danger
                    : Colors.grey[800],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chainedStartRow(int chained) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Przed wyjazdem (km)',
        border: const OutlineInputBorder(),
        isDense: true,
        helperText: 'Stan po poprzednim przejeździe tego pojazdu',
        helperMaxLines: 2,
        suffixIcon: IconButton(
          icon: const Icon(Icons.lock_outline, size: 20),
          tooltip: 'Popraw ręcznie',
          onPressed: () => setState(() {
            _manualStart = true;
            _odometerStartCtrl.text = chained.toString();
          }),
        ),
      ),
      child: Text('$chained',
          style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  /// Stan przed wyjazdem, który faktycznie zostanie zapisany.
  ///
  /// Jedno źródło prawdy dla podglądu, ostrzeżenia i zapisu. Przy pierwszym
  /// przejeździe pojazdu nie ma łańcucha, a [_manualStart] jest jeszcze
  /// `false` — wpisana wtedy liczba i tak musi się liczyć.
  int? get _effectiveStart {
    if (_manualStart) return int.tryParse(_odometerStartCtrl.text.trim());
    return _chainedStart ?? int.tryParse(_odometerStartCtrl.text.trim());
  }

  int? get _distancePreview {
    final end = int.tryParse(_odometerEndCtrl.text.trim());
    final start = _effectiveStart;
    if (end == null || start == null) return null;
    return end - start;
  }

  /// Połowa drogi, gdy licznika na miejscu nikt nie wpisał — zapisze się
  /// zamiast pustego pola.
  int? get _sceneHalfway => _sceneOdometerCtrl.text.trim().isNotEmpty
      ? null
      : VehicleTrip.halfwayOdometer(
          _effectiveStart, int.tryParse(_odometerEndCtrl.text.trim()));

  bool get _sceneOdometerOutOfRange => VehicleTrip.sceneOdometerOutOfRange(
        int.tryParse(_sceneOdometerCtrl.text.trim()),
        _effectiveStart,
        int.tryParse(_odometerEndCtrl.text.trim()),
      );

  /// Cel jazdy pełną nazwą. Przy wyjeździe z raportu to rodzaj zdarzenia
  /// z raportu („Pożar", „Miejscowe Zagrożenie") — tylko do odczytu, jak
  /// pojazd, bo karta i tak bierze go z raportu.
  Widget _purposeField() {
    final report = _linkedReport;
    if (report != null && report.threatCategory.trim().isNotEmpty) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Cel jazdy',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.flag_outlined),
          helperText: 'Z wyjazdu alarmowego — rodzaj zdarzenia zmienisz '
              'w raporcie',
          helperMaxLines: 2,
        ),
        child: Text(report.threatCategory.trim()),
      );
    }
    // Cel spoza listy (np. „Wyjazd alarmowy" wpisany ręcznie przed
    // 18.11.2026) zostaje do wyboru, żeby rozwijana lista go nie zgubiła.
    final purposes = [
      if (!TripPurposes.all.contains(_purpose)) _purpose,
      ...TripPurposes.all,
    ];
    return DropdownButtonFormField<String>(
      initialValue: _purpose,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Cel jazdy',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.flag_outlined),
      ),
      items: purposes
          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
          .toList(),
      onChanged: (v) => setState(() => _purpose = v ?? TripPurposes.economic),
    );
  }

  /// Trasa jeden pod drugim, a nie obok siebie.
  ///
  /// Adres w rodzaju „Kielno, Oliwska 12” nie mieści się w połowie szerokości
  /// ekranu telefonu — obok siebie oba pola urywały tekst w połowie.
  Widget _routeFields() {
    return Column(
      children: [
        TextFormField(
          controller: _routeFromCtrl,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Skąd',
            border: OutlineInputBorder(),
            isDense: true,
            prefixIcon: Icon(Icons.trip_origin, size: 18),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 2),
          child: Icon(Icons.arrow_downward, size: 18),
        ),
        TextFormField(
          controller: _routeToCtrl,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Dokąd',
            border: OutlineInputBorder(),
            isDense: true,
            prefixIcon: Icon(Icons.place_outlined, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _driverField() {
    final drivers = ref
        .watch(firefightersProvider)
        .where((f) => f.isDriver)
        .toList();

    return Autocomplete<Firefighter>(
      initialValue: TextEditingValue(text: _driverCtrl.text),
      displayStringForOption: (f) => f.lastNameFirst,
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return drivers;
        return drivers.where((f) =>
            f.lastNameFirst.toLowerCase().contains(q) ||
            f.fullName.toLowerCase().contains(q));
      },
      onSelected: (f) {
        _driverCtrl.text = f.lastNameFirst;
        _driverId = f.id;
        // Osoba wybrana — klawiatura już niepotrzebna (Dawid 18.12.2026).
        FocusManager.instance.primaryFocus?.unfocus();
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmit) {
        // Autocomplete trzyma własny kontroler; utrzymujemy go w zgodzie
        // z naszym, żeby wpisanie nazwiska z ręki też się zapisało.
        //
        // Świadomie przez `onChanged`, a **nie** `controller.addListener`:
        // ten builder uruchamia się przy każdym przebudowaniu formularza,
        // więc dodawanie nasłuchu dokładałoby kolejny przy każdym `setState`,
        // bez usuwania poprzednich. Po kilkunastu przebudowaniach jedno
        // naciśnięcie klawisza odpalałoby kilkanaście reakcji.
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) {
            _driverCtrl.text = value;
            if (_driverId != null &&
                !drivers.any((f) => f.lastNameFirst == value || f.fullName == value)) {
              _driverId = null;
            }
          },
          decoration: const InputDecoration(
            labelText: 'Kierowca',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
            helperText: 'Podpowiadani są ratownicy z uprawnieniem kierowcy',
            helperMaxLines: 2,
          ),
        );
      },
    );
  }

  /// Dysponent — przy wyjeździe alarmowym wybierany z załogi tego zastępu.
  ///
  /// Lista jest krótka i konkretna, więc rozwijana bije wpisywanie z ręki.
  /// Zostaje pozycja „Inna osoba", bo dysponować może ktoś spoza zastępu
  /// (dyżurny, naczelnik). Wtedy, i przy przejeździe bez zastępu, pole
  /// podpowiada wszystkich ratowników jak pole kierowcy (Dawid, 18.11.2026:
  /// kierowcę wybierało się z listy, dysponenta nie). Nazwisko spoza
  /// kartoteki da się dalej wpisać z ręki.
  Widget _dispatcherField() {
    final crew = _crewOfLinkedReport;
    if (crew.isEmpty || _dispatcherManual) {
      return PersonField(
        label: 'Dysponent',
        initialName: _dispatcherCtrl.text,
        people: ref.watch(firefightersProvider),
        icon: Icons.record_voice_over,
        helperText: 'Kto zadysponował pojazd — z listy ratowników albo '
            'wpisz nazwisko',
        onChanged: (name, _) => _dispatcherCtrl.text = name,
        suffixIcon: crew.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.undo, size: 20),
                tooltip: 'Wróć do listy zastępu',
                onPressed: () => setState(() {
                  _dispatcherManual = false;
                  _dispatcherCtrl.text = crew.first.lastNameFirst;
                }),
              ),
      );
    }

    final current = crew
        .where((f) => f.lastNameFirst == _dispatcherCtrl.text.trim())
        .firstOrNull;

    return DropdownButtonFormField<String>(
      initialValue: current?.id,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Dysponent',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.record_voice_over),
        helperText: 'Z zastępu tego pojazdu — domyślnie dowódca',
        helperMaxLines: 2,
      ),
      items: [
        for (final f in crew)
          DropdownMenuItem(
            value: f.id,
            child: Text(
              crew.first.id == f.id ? '${f.lastNameFirst} (dowódca)' : f.lastNameFirst,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const DropdownMenuItem(
          value: _otherDispatcher,
          child: Text('Inna osoba…'),
        ),
      ],
      onChanged: (value) {
        setState(() {
          if (value == _otherDispatcher) {
            _dispatcherManual = true;
            _dispatcherCtrl.clear();
            return;
          }
          final picked = crew.where((f) => f.id == value).firstOrNull;
          if (picked != null) _dispatcherCtrl.text = picked.lastNameFirst;
        });
      },
    );
  }

  static const String _otherDispatcher = '__other__';

  /// Praca sprzętu na tym przejeździe — zaraz pod licznikiem, bo wpisuje się
  /// ją razem z nim, po powrocie (Dawid, 9.11.2026: „zastęp wraca do domu,
  /// wpisuje kilometry i od razu wybiera z listy, jakie urządzenia
  /// pracowały"). Wcześniej sekcja była na samym dole formularza i ginęła.
  ///
  /// Sprzęt zasilany z wozu (autopompa) idzie do kolumny „Minuty pracy
  /// urządzeń" karty drogowej, sprzęt z własnym silnikiem — na swoją kartę
  /// pracy, razem z obsługującym.
  Widget _equipmentField() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OspTheme.vehiclesSurface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: OspTheme.vehiclesBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.handyman,
                  size: 19, color: OspTheme.sectionVehicles),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Praca sprzętu',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              if (_equipment.isNotEmpty)
                Text('${_totalEquipmentMinutes()} min',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          if (_equipment.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Co pracowało na tym wyjeździe i ile minut — sprzęt tego '
                'wozu albo bez przypisanego wozu.',
                style: TextStyle(fontSize: 12.5, color: Colors.grey[700]),
              ),
            ),
          for (var i = 0; i < _equipment.length; i++)
            Container(
              key: ObjectKey(_equipment[i]),
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.fromLTRB(10, 12, 2, 10),
              decoration: BoxDecoration(
                color: OspTheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _equipmentRow(i),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () =>
                setState(() => _equipment.add(_newEquipmentEntry())),
            icon: const Icon(Icons.add),
            label: const Text('Dodaj urządzenie'),
          ),
        ],
      ),
    );
  }

  int _totalEquipmentMinutes() =>
      _equipment.fold(0, (sum, e) => sum + e.minutes);

  /// Pozycja listy dla nazwy wpisanej spoza listy sprzętu.
  static const _customEquipment = '__spoza_listy__';

  /// Nagłówek „Bez przypisanego wozu" na liście — nie do wybrania.
  static const _freeHeader = '__bez_wozu__';

  /// Urządzenie z listy sprzętu jednostki: sprzęt wozu tego przejazdu, pod
  /// nagłówkiem sprzęt bez przypisanego wozu, na końcu nazwa spoza listy
  /// (Dawid, 9.11.2026 — sprzętu innych wozów na liście nie ma). Bez listy
  /// sprzętu — dawna stała lista nazw.
  Widget _equipmentRow(int index) {
    final devices = ref.watch(equipmentProvider);
    if (devices.isEmpty) return _fixedListEquipmentRow(index);

    final item = _equipment[index];
    final vehicleIds = ref.watch(vehiclesProvider).map((v) => v.id).toSet();
    final device =
        EquipmentUsage.resolve(item, devices, vehicleId: _vehicleId);
    final own = devices.where((e) => e.vehicleId == _vehicleId).toList();
    // Wóz usunięty z listy pojazdów — sprzęt jest jak nieprzypisany.
    final free = devices
        .where((e) => e.vehicleId == null || !vehicleIds.contains(e.vehicleId))
        .toList();
    // Sprzęt innego wozu wybrany wcześniej (np. po zmianie pojazdu
    // przejazdu) zostaje na liście, żeby wybór nie zniknął.
    final kept = device != null && !own.contains(device) && !free.contains(device)
        ? device
        : null;

    return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: device?.id ?? _customEquipment,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    labelText: 'Urządzenie',
                  ),
                  items: [
                    // Nie `?kept` — patrz ewidencja przejazdów (hive_generator).
                    // ignore: use_null_aware_elements
                    for (final e in [...own, if (kept != null) kept])
                      DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name, overflow: TextOverflow.ellipsis),
                      ),
                    if (free.isNotEmpty)
                      DropdownMenuItem(
                        value: _freeHeader,
                        enabled: false,
                        child: Text(
                          'Bez przypisanego wozu',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    for (final e in free)
                      DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name, overflow: TextOverflow.ellipsis),
                      ),
                    const DropdownMenuItem(
                      value: _customEquipment,
                      child: Text('Spoza listy — wpisz nazwę',
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (v) => setState(() {
                    if (v == _customEquipment) {
                      item.equipmentId = null;
                      if (device != null) item.name = '';
                      return;
                    }
                    final chosen = devices.firstWhere((e) => e.id == v);
                    item
                      ..equipmentId = chosen.id
                      ..name = chosen.name;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: _equipmentMinutes(item)),
              _removeEquipment(index),
            ],
          ),
          if (device == null) ...[
            const SizedBox(height: 8),
            _customEquipmentName(item),
          ],
          // Sprzęt z własnym silnikiem ma kartę pracy z rubryką
          // „Nazwisko i imię obsługującego".
          if (device != null && device.hasWorkCard) ...[
            const SizedBox(height: 8),
            PersonField(
              key: ValueKey('operator_${device.id}'),
              label: 'Obsługujący',
              initialName: item.operatorName,
              people: _operatorCandidates(),
              dense: true,
              onChanged: (name, id) {
                item
                  ..operatorName = name
                  ..operatorId = id;
              },
            ),
          ],
        ],
    );
  }

  /// Zastęp z wyjazdu na górze, potem reszta kartoteki.
  List<Firefighter> _operatorCandidates() {
    final crew = _crewOfLinkedReport;
    final crewIds = crew.map((f) => f.id).toSet();
    return [
      ...crew,
      ...ref.watch(firefightersProvider).where((f) => !crewIds.contains(f.id)),
    ];
  }

  Widget _equipmentMinutes(TripEquipmentUse item) => TextFormField(
        initialValue: item.minutes == 0 ? '' : item.minutes.toString(),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
          labelText: 'Minuty',
        ),
        onChanged: (v) =>
            setState(() => item.minutes = int.tryParse(v.trim()) ?? 0),
      );

  Widget _removeEquipment(int index) => IconButton(
        icon: const Icon(Icons.close, size: 20),
        tooltip: 'Usuń',
        visualDensity: VisualDensity.compact,
        onPressed: () => setState(() => _equipment.removeAt(index)),
      );

  /// Nowa pozycja: pierwszy sprzęt wozu przejazdu, a bez listy sprzętu —
  /// autopompa ze stałej listy, jak dotąd.
  TripEquipmentUse _newEquipmentEntry() {
    final devices = ref.read(equipmentProvider);
    if (devices.isEmpty) {
      return TripEquipmentUse(name: SpecialEquipment.pump, minutes: 0);
    }
    final first = devices.where((e) => e.vehicleId == _vehicleId).firstOrNull ??
        devices.first;
    return TripEquipmentUse(
        name: first.name, minutes: 0, equipmentId: first.id);
  }

  /// Dawna stała lista nazw — dopóki jednostka nie ma listy sprzętu.
  Widget _fixedListEquipmentRow(int index) {
    final item = _equipment[index];
    final isCustom = !SpecialEquipment.all.contains(item.name);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              initialValue: isCustom ? SpecialEquipment.other : item.name,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                labelText: 'Urządzenie',
              ),
              items: SpecialEquipment.all
                  .map((n) => DropdownMenuItem(
                        value: n,
                        child: Text(n, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) => setState(() {
                // Wybór „Inne" zostawia puste pole na wpisanie własnej nazwy.
                item.name = v == SpecialEquipment.other ? '' : (v ?? '');
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: item.minutes == 0 ? '' : item.minutes.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                labelText: 'Minuty',
              ),
              onChanged: (v) =>
                  setState(() => item.minutes = int.tryParse(v.trim()) ?? 0),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: 'Usuń',
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _equipment.removeAt(index)),
          ),
        ],
          ),
          // Własna nazwa pojawia się dopiero po wybraniu „Inne" — reszta
          // wyborów jej nie potrzebuje i zajmowałaby tylko miejsce.
          if (isCustom || item.name.isEmpty) ...[
            const SizedBox(height: 8),
            _customEquipmentName(item),
          ],
        ],
      ),
    );
  }

  /// Pole na własną nazwę, gdy wybrano „Inne".
  Widget _customEquipmentName(TripEquipmentUse item) => TextFormField(
        initialValue: item.name,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
          labelText: 'Nazwa urządzenia',
        ),
        onChanged: (v) => item.name = v.trim(),
      );

  /// Praca silnika na postoju — osobna kolumna druku i osobna pozycja
  /// rozliczenia, z własną normą (litry na minutę), więc nie da się jej
  /// wliczyć do minut pracy urządzeń.
  Widget _idleField() {
    return TextFormField(
      controller: _idleCtrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Praca silnika na postoju (minuty)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.timer_outlined),
        helperText: 'Kolumna 12 karty drogowej — rozliczana osobną normą',
        helperMaxLines: 2,
      ),
    );
  }

  /// Kolumna „Dodatki*" — wolna rubryka druku na dopiski wpływające
  /// na rozliczenie, np. dodatek zimowy.
  Widget _extrasField() {
    return TextFormField(
      controller: _extrasCtrl,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Dodatki (opcjonalne)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.add_circle_outline),
        helperText: 'Kolumna 11 karty drogowej, np. dodatek zimowy',
        helperMaxLines: 2,
      ),
    );
  }

  Widget _notesField() {
    return TextFormField(
      controller: _notesCtrl,
      maxLines: 2,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Uwagi (opcjonalne)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.notes),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateTime.now().year - 2),
      lastDate: DateTime(DateTime.now().year + 1),
      locale: const Locale('pl'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(
    TimeOfDay? initial,
    void Function(TimeOfDay) apply,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    _markDirty();
    setState(() => apply(picked));
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Usuń przejazd'),
        content: const Text(
            'Czy na pewno usunąć ten wpis z ewidencji? Stany licznika '
            'kolejnych przejazdów zostaną przeliczone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Anuluj')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: OspTheme.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(vehicleTripsProvider.notifier).delete(widget.tripId!);
    if (mounted) context.pop();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_departure == null) {
      _snack('Podaj godzinę odjazdu', isError: true);
      return;
    }

    // Sprzeczny licznik ostrzega, ale nie blokuje — papierowa karta jest
    // dokumentem źródłowym i czasem trzeba odwzorować to, co już w niej jest.
    final d = _distancePreview;
    if (d != null && d < 0) {
      final proceed = await _confirmOdometerConflict();
      if (proceed != true) return;
    }

    final syncState = ref.read(syncStateProvider);
    final now = DateTime.now();

    final odometerEnd = int.tryParse(_odometerEndCtrl.text.trim());
    final odometerStart = _effectiveStart;

    // Pierwszy przejazd pojazdu: wpisany stan początkowy jest jedynym punktem
    // odniesienia dla całego dalszego łańcucha, więc musi przetrwać przeliczanie.
    final manual = _manualStart || (_chainedStart == null && odometerStart != null);

    final trip = VehicleTrip(
      id: _existing?.id ??
          'trip_${now.millisecondsSinceEpoch}_${now.microsecond}',
      vehicleId: _vehicleId,
      date: _date,
      dispatcherName: _dispatcherCtrl.text.trim(),
      routeFrom: _routeFromCtrl.text.trim(),
      routeTo: _routeToCtrl.text.trim(),
      purpose: _purpose,
      driverName: _driverCtrl.text.trim(),
      driverId: _driverId,
      departureTime: _departureDateTime,
      returnTime: _returnDateTime,
      sceneArrivalTime: _sceneArrivalDateTime,
      sceneDepartureTime: _sceneDepartureDateTime,
      sceneOdometer: int.tryParse(_sceneOdometerCtrl.text.trim()) ??
          VehicleTrip.halfwayOdometer(odometerStart, odometerEnd),
      odometerStart: odometerStart,
      odometerEnd: odometerEnd,
      odometerStartManual: manual,
      // Zapisujemy rozbicie ORAZ sume w starym polu: karta drukuje sume,
      // a starsze wersje aplikacji u kolegow czytaja tylko stare pole.
      // Wpis sprzed listy sprzetu dostaje urzadzenie, gdy nazwa pasuje.
      equipmentUse: [
        for (final e in _equipment.where((e) => e.minutes > 0))
          e
            ..equipmentId ??= EquipmentUsage.resolve(
                    e, ref.read(equipmentProvider),
                    vehicleId: _vehicleId)
                ?.id,
      ],
      specialEquipmentMinutes:
          _totalEquipmentMinutes() == 0 ? null : _totalEquipmentMinutes(),
      idleMinutes: int.tryParse(_idleCtrl.text.trim()),
      extras: _extrasCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      reportId: _existing?.reportId,
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
      createdBy: _existing?.createdBy ?? (syncState.userEmail ?? ''),
      syncStatus: 'local',
    );

    final notifier = ref.read(vehicleTripsProvider.notifier);
    final linked = _linkedReport;
    Report? updatedReport;
    final asLoaded = _asLoaded;
    if (widget.isEdit && asLoaded != null && asLoaded.reportId != null) {
      trip.overriddenFields = List.of(asLoaded.overriddenFields);
      updatedReport = await notifier.saveEditedByUser(
        trip,
        touched: _touchedReportFields(asLoaded, trip),
        canEditReport: linked != null && _canEditReport(linked),
      );
      if (updatedReport != null) ref.read(reportsProvider.notifier).refresh();
    } else if (widget.isEdit) {
      await notifier.update(trip);
    } else {
      await notifier.add(trip);
    }

    if (!mounted) return;
    _snack(updatedReport != null
        ? 'Zapisano. Godziny zaktualizowane też w wyjeździe nr '
            '${updatedReport.reportNumber}.'
        : widget.isEdit
            ? 'Zapisano zmiany'
            : 'Przejazd dodany do ewidencji');
    context.pop();
  }

  /// Pola pochodzące z raportu, które użytkownik zmienił w tej edycji.
  ///
  /// Liczone względem wartości wczytanych do formularza, a nie względem
  /// raportu: przy kilku wozach przejazd może różnić się od raportu, choć
  /// nikt go teraz nie ruszał.
  static Set<String> _touchedReportFields(VehicleTrip before, VehicleTrip after) {
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    return {
      if (!sameDay(before.date, after.date) ||
          before.departureTime != after.departureTime)
        ReportLinkedField.departure,
      if (before.returnTime != after.returnTime) ReportLinkedField.returnTime,
      if (before.routeTo.trim() != after.routeTo.trim())
        ReportLinkedField.routeTo,
      if (before.driverId != after.driverId ||
          before.driverName.trim() != after.driverName.trim())
        ReportLinkedField.driver,
    };
  }

  Future<bool?> _confirmOdometerConflict() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sprawdź licznik'),
        content: const Text(
            'Stan po powrocie jest mniejszy niż przed wyjazdem. Zwykle to '
            'literówka albo zamienione wartości.\n\n'
            'Możesz zapisać mimo to — jeśli tak jest w papierowej karcie.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Popraw')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Zapisz mimo to')),
        ],
      ),
    );
  }

  void _snack(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? OspTheme.danger : null,
      ),
    );
  }
}
