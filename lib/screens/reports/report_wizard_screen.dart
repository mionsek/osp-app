import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/crew_times.dart';
import '../../services/report_numbers.dart';
import '../../services/sync_json.dart';
import '../../services/trip_from_report.dart';
import 'steps/step_basic_info.dart';
import 'steps/step_crew.dart';
import 'steps/step_summary.dart';
import '../../core/utils/time_format.dart';
import '../../core/theme/osp_theme.dart';
import '../../widgets/navigation.dart';

class ReportWizardScreen extends ConsumerStatefulWidget {
  final String? reportId;
  const ReportWizardScreen({super.key, this.reportId});

  @override
  ConsumerState<ReportWizardScreen> createState() =>
      _ReportWizardScreenState();
}

class _ReportWizardScreenState extends ConsumerState<ReportWizardScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  static const _totalSteps = 3;

  // Step 1 data
  late String _reportNumber;

  /// Numer nadany przez aplikację. Dopóki [_reportNumber] jest mu równy,
  /// wolno go podmienić na świeższy; wpisanego ręcznie nie ruszamy.
  String? _autoNumber;

  /// Zapis w toku — przed zapisem kreator jeszcze raz sprawdza numer.
  bool _saving = false;

  /// Coś wpisano albo wybrano — wyjście z kreatora pyta o zgodę.
  bool _touched = false;

  /// Systemowe „wstecz" i strzałka na pasku cofają o krok, jak przyciski
  /// „Wróć do…" w krokach. Na pierwszym kroku — wyjście z kreatora.
  bool _stepBack() {
    if (_currentStep == 0) return false;
    _prevPage();
    return true;
  }

  /// Najdłużej tyle czekamy przy zapisie na wyjazdy z serwera. Przy słabym
  /// zasięgu zapis nie może wisieć — wyjazd musi się zapisać na telefonie.
  /// Całkiem bez sieci pobranie wraca od razu.
  static const _numberCheckTimeout = Duration(seconds: 6);
  late DateTime _date;
  late TimeOfDay _departureTime;
  TimeOfDay? _returnTime;
  String _addressLocality = '';
  String _addressStreet = '';
  String _addressDescription = '';
  String _threatCategory = '';
  String? _threatSubtype;
  List<String> _selectedVehicleIds = [];

  // Step 2 data
  final Map<String, CrewAssignment> _crewAssignments = {};

  /// Własne godziny zastępów (feature/090); bez wpisu — jak cały wyjazd.
  final Map<String, CrewTimeInput> _crewTimes = {};

  String _notes = '';

  /// „Kto wpisuje?" wybrane ręcznie — tylko na wspólnym koncie jednostki.
  String? _enteredById;

  /// Zapis zatrzymany, bo nikt nie wybrał, kto wpisuje.
  bool _enteredByMissing = false;

  /// Wybrany „Kto wpisuje?", a bez wyboru dowódca pierwszego zastępu —
  /// na tablecie w samochodzie zwykle to on wypełnia wyjazd.
  String? get _enteredBy {
    if (_enteredById != null) return _enteredById;
    for (final crew in _crewAssignments.values) {
      final id = crew.commanderId;
      if (id != null && id.isNotEmpty) return id;
    }
    return null;
  }

  bool get _isEditing => widget.reportId != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // Sama data, bez godziny — inaczej porównania „ten sam dzień"
    // z ewidencją przejazdów wychodziły fałszywie.
    _date = DateTime(now.year, now.month, now.day);
    // Podpowiedź wyjazdu to godzina temu, ale nie przed północą: data
    // zostaje dzisiejsza, bo numer raportu liczy się z bieżącego roku, a 1.01
    // raport z datą 31.12 dostałby numer z innego roku niż jego pole „rok".
    final h = now.hour - 1;
    _departureTime = h < 0
        ? const TimeOfDay(hour: 0, minute: 0)
        : TimeOfDay(hour: h, minute: now.minute);
    // Godzina powrotu zostaje pusta — przy tworzeniu raportu zwykle jeszcze
    // jej nie znamy, a PSP i tak wpisuje własne godziny.
    _returnTime = null;

    if (_isEditing) {
      _loadExistingReport();
    } else {
      // Tymczasowy numer z telefonu — po pobraniu wyjazdów z serwera
      _reportNumber = ref.read(reportsProvider.notifier).getNextNumber();
      _autoNumber = _reportNumber;
      final config = ref.read(unitConfigProvider);
      _addressLocality = config.locality;
      // liczy się na nowo z aktualnych danych.
      _pullAndRefreshNumber();
    }
  }

  /// Pobiera wyjazdy z serwera i aktualizuje numer, jeśli zmienił się max.
  Future<void> _pullAndRefreshNumber() async {
    await ref.read(syncStateProvider.notifier).pullReportsOnly();
    if (!mounted) return;
    // Numer wpisany w tym czasie ręcznie zostaje.
    if (_reportNumber != _autoNumber) return;
    final freshNumber = ref.read(reportsProvider.notifier).getNextNumber();
    setState(() {
      _reportNumber = freshNumber;
      _autoNumber = freshNumber;
    });
  }

  /// Ostatnie sprawdzenie numeru, tuż przed zapisem.
  ///
  /// Numer liczy się z wyjazdów znanych telefonowi w chwili otwarcia
  /// kreatora. W teście 1.7.4 dwa telefony dodały wyjazd w tych samych
  /// minutach i oba nadały 0002/2026 — żaden nie widział jeszcze wyjazdu
  /// drugiego. Dlatego nowy wyjazd przed zapisem pobiera wyjazdy z serwera
  /// jeszcze raz.
  ///
  /// Numer nadany przez aplikację przesuwamy na pierwszy wolny, wpisany
  /// ręcznie — tylko za zgodą. `proceed: false` przerywa zapis, `note`
  /// mówi o zmianie numeru.
  Future<({bool proceed, String? note})> _settleReportNumber() async {
    const ({bool proceed, String? note}) go = (proceed: true, note: null);
    final db = ref.read(databaseServiceProvider);
    final previous = _isEditing ? db.getReport(widget.reportId!) : null;
    if (previous != null &&
        ReportNumbers.sameNumber(previous.reportNumber, _reportNumber)) {
      return go;
    }

    if (!_isEditing) {
      await ref
          .read(syncStateProvider.notifier)
          .pullReportsOnly()
          .timeout(_numberCheckTimeout, onTimeout: () {});
      if (!mounted) return (proceed: false, note: null);
    }

    final taken = db.reportsWithNumber(_reportNumber, exceptId: widget.reportId);
    if (taken.isEmpty) return go;

    final notifier = ref.read(reportsProvider.notifier);
    final old = _reportNumber;
    if (!_isEditing && _reportNumber == _autoNumber) {
      final next = notifier.getNextNumber();
      setState(() {
        _reportNumber = next;
        _autoNumber = next;
      });
      return (
        proceed: true,
        note: 'Numer $old ma już wyjazd dodany w międzyczasie na innym '
            'telefonie — ten wyjazd zapisano jako $next.',
      );
    }

    final next = db.nextReportNumberFor(old);
    final other = taken.first;
    // Okno i tak blokuje ekran — bez kręcącego się przycisku za nim.
    setState(() => _saving = false);
    final change = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Numer $old jest zajęty'),
        content: Text(
          'Ma go już wyjazd z ${TimeFormat.date(other.date)}: '
          '${[other.addressLocality, other.threatCategory].where((s) => s.isNotEmpty).join(' — ')}.\n\n'
          'Numery w roku nie powinny się powtarzać.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Wróć'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Zapisz jako $next'),
          ),
        ],
      ),
    );
    if (change != true || !mounted) return (proceed: false, note: null);
    setState(() {
      _reportNumber = next;
      _saving = true;
    });
    return go;
  }

  void _loadExistingReport() {
    final db = ref.read(databaseServiceProvider);
    final report = db.getReport(widget.reportId!);
    if (report == null) return;

    _reportNumber = report.reportNumber;
    _date = report.date;
    _departureTime = TimeOfDay.fromDateTime(report.departureTime);
    _returnTime = report.returnTime != null
        ? TimeOfDay.fromDateTime(report.returnTime!)
        : null;
    _addressLocality = report.addressLocality;
    _addressStreet = report.addressStreet;
    _addressDescription = report.addressDescription;
    _threatCategory = report.threatCategory;
    _threatSubtype = report.threatSubtype;
    _selectedVehicleIds =
        report.crewAssignments.map((c) => c.vehicleId).toList();
    for (final crew in report.crewAssignments) {
      // Kopia, nie obiekt z bazy: zmiany w kreatorze nie mogą zmieniać
      // zapisanego raportu przed „Zapisz" (ani po wyjściu bez zapisu),
      // a porównanie „przed i po" przy zapisie musi widzieć różnicę.
      _crewAssignments[crew.vehicleId] = crew.copyWith();
      if (crew.hasOwnTimes) {
        final ret = report.returnOf(crew);
        _crewTimes[crew.vehicleId] = CrewTimeInput(
          departure: TimeOfDay.fromDateTime(report.departureOf(crew)),
          returnTime: ret == null ? null : TimeOfDay.fromDateTime(ret),
        );
      }
    }
    _notes = report.notes ?? '';
    _enteredById = report.enteredById;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _nextPage() async {
    if (_currentStep < _totalSteps - 1) {
      // Initialize crew assignments for newly selected vehicles
      if (_currentStep == 0) {
        _initializeCrewAssignments();
      }
      // Warn about understaffed crews when leaving step 2
      if (_currentStep == 1) {
        final understaffed = <String>[];
        for (final entry in _crewAssignments.entries) {
          final crew = entry.value;
          final count = crew.allAssignedIds.length;
          if (count < 3) {
            understaffed.add('${crew.vehicleName} ($count os.)');
          }
        }
        if (understaffed.isNotEmpty && mounted) {
          final proceed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Mała obsada zastępu'),
              content: Text(
                'Następujące zastępy mają mniej niż 3 osoby:\n\n'
                '${understaffed.join('\n')}\n\n'
                'Zastęp powinien liczyć minimum 3 ratowników. Kontynuować mimo to?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Wróć i uzupełnij'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Kontynuuj mimo to'),
                ),
              ],
            ),
          );
          if (proceed != true) return;
        }
      }
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _initializeCrewAssignments() {
    final vehicles = ref.read(vehiclesProvider);
    // Remove crew for deselected vehicles
    _crewAssignments.removeWhere(
        (key, _) => !_selectedVehicleIds.contains(key));
    _crewTimes.removeWhere((key, _) => !_selectedVehicleIds.contains(key));
    // Add empty crew for newly selected vehicles
    for (final id in _selectedVehicleIds) {
      if (!_crewAssignments.containsKey(id)) {
        final vehicle = vehicles.firstWhere((v) => v.id == id);
        _crewAssignments[id] = CrewAssignment(
          vehicleId: id,
          vehicleName: vehicle.name,
        );
      }
    }
  }

  Set<String> _getAllAssignedFirefighterIds({String? excludeVehicleId}) {
    final ids = <String>{};
    for (final entry in _crewAssignments.entries) {
      if (entry.key == excludeVehicleId) continue;
      ids.addAll(entry.value.allAssignedIds);
    }
    return ids;
  }

  Future<void> _saveReport() async {
    // Validate no duplicate firefighter assignments across vehicles
    final allIds = <String>[];
    for (final crew in _crewAssignments.values) {
      allIds.addAll(crew.allAssignedIds);
    }
    final uniqueIds = allIds.toSet();
    if (uniqueIds.length != allIds.length) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Błąd: ten sam ratownik przypisany do wielu pojazdów'),
            backgroundColor: OspTheme.danger,
          ),
        );
      }
      return;
    }

    // Bez ratowników na liście nie ma kogo wybrać — wtedy zostaje samo konto.
    if (ref.read(syncStateProvider).isSharedAccount &&
        _enteredBy == null &&
        ref.read(firefightersProvider).isNotEmpty) {
      setState(() => _enteredByMissing = true);
      return;
    }

    if (_saving) return;
    setState(() => _saving = true);
    try {
      final settled = await _settleReportNumber();
      if (!settled.proceed || !mounted) return;
      await _writeReport(numberNote: settled.note);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static DateTime _onDay(DateTime day, TimeOfDay t) =>
      DateTime(day.year, day.month, day.day, t.hour, t.minute);

  /// Godziny całego wyjazdu z kroku 1.
  CrewTime _mainTimes() {
    final departure = _onDay(_date, _departureTime);
    final ret = _returnTime;
    return (
      departure: departure,
      // Powrót nad ranem po nocnej akcji należy do następnego dnia — tak
      // samo liczy formularz przejazdu. Bez tego akcja 23:10–1:30 trwała
      // minus 21 godzin w statystykach.
      returnTime: ret == null
          ? null
          : OvernightReturn.adjust(departure, _onDay(_date, ret)),
    );
  }

  /// Godziny każdego zastępu (feature/090): własne z kroku 2, a bez nich —
  /// całego wyjazdu. Wyjazd zastępu po północy nocnej akcji to następny
  /// dzień, powrót liczy się od wyjazdu zastępu.
  Map<String, CrewTime> _crewTimesFor(CrewTime main) {
    return {
      for (final id in _crewAssignments.keys)
        id: () {
          final own = _crewTimes[id];
          if (own == null) return main;
          final dep = OvernightReturn.adjust(
              main.departure, _onDay(_date, own.departure));
          final ret = own.returnTime;
          return (
            departure: dep,
            returnTime:
                ret == null ? null : OvernightReturn.adjust(dep, _onDay(dep, ret)),
          );
        }(),
    };
  }

  /// Godziny całej akcji, które pokaże podsumowanie i trafią do zapisu:
  /// wyjazd pierwszego i powrót ostatniego zastępu.
  CrewTime _actionTimes() {
    final main = _mainTimes();
    final crews = _crewTimesFor(main);
    return crews.isEmpty ? main : CrewTimes.span(crews.values);
  }

  /// Godziny zastępów z własnymi godzinami — do podsumowania.
  Map<String, String> _ownTimeLabels() {
    final crews = _crewTimesFor(_mainTimes());
    return {
      for (final id in _crewTimes.keys)
        if (crews[id] != null)
          id: TimeFormat.span(crews[id]!.departure, crews[id]!.returnTime),
    };
  }

  Future<void> _writeReport({String? numberNote}) async {
    final now = DateTime.now();
    final main = _mainTimes();
    final departure = main.departure;
    final returnDt = main.returnTime;

    final db = ref.read(databaseServiceProvider);
    final previous = _isEditing ? db.getReport(widget.reportId!) : null;

    final report = Report(
      id: _isEditing ? widget.reportId! : const Uuid().v4(),
      reportNumber: _reportNumber,
      year: _date.year,
      date: _date,
      departureTime: departure,
      returnTime: returnDt,
      addressLocality: _addressLocality,
      addressStreet: _addressStreet,
      addressDescription: _addressDescription,
      threatCategory: _threatCategory,
      threatSubtype: _threatSubtype,
      crewAssignments: _crewAssignments.values.toList(),
      notes: _notes.isNotEmpty ? _notes : null,
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
      // Autor decyduje, kto może raport edytować i usunąć. Kreator go dotąd
      // nie zapisywał, więc każdy raport był edytowalny dla wszystkich.
      // Przy edycji autor zostaje ten sam — poprawka admina go nie przejmuje.
      createdBy: previous?.createdBy ??
          (ref.read(syncStateProvider).userEmail ?? ''),
      // Kreator tego pola nie edytuje, więc nie może go kasować.
      operationCommanderId: previous?.operationCommanderId,
      // Poprawka z prywatnego konta (np. administratora) nie kasuje tego,
      // kto wpisał wyjazd na tablecie.
      enteredById: ref.read(syncStateProvider).isSharedAccount
          ? _enteredBy
          : previous?.enteredById,
    );
    // Raport: wyjazd pierwszego i powrót ostatniego zastępu; zastęp —
    // własne godziny tylko tam, gdzie różnią się od raportu (feature/090).
    CrewTimes.apply(report, _crewTimesFor(main));

    if (_isEditing) {
      await ref.read(reportsProvider.notifier).update(report);
    } else {
      await ref.read(reportsProvider.notifier).add(report);
    }

    final addedTrips = await _addToVehicleLog(report, previous: previous);

    if (mounted) {
      final syncState = ref.read(syncStateProvider);
      final inUnit = syncState.isConnected && syncState.unitId != null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(numberNote ??
              (inUnit
                  ? 'Raport zapisany. Wysyłanie na serwer jednostki…'
                  : 'Raport zapisany lokalnie.')),
          backgroundColor:
              numberNote != null ? OspTheme.attention : OspTheme.success,
          duration: Duration(seconds: numberNote != null ? 8 : 3),
        ),
      );
      // Router pobrany, zanim opuścimy ten ekran. Przycisk „Otwórz" w pasku
      // działa już po zniszczeniu kreatora, więc jego własny context jest
      // wtedy bezużyteczny — wcześniej naciśnięcie nic nie robiło.
      final router = GoRouter.of(context);
      if (addedTrips > 0) _promptForOdometer(addedTrips, router);
      context.go('/reports/view/${report.id}');
    }
  }

  /// Dopisuje wyjazd do ewidencji przejazdów każdego z pojazdów zastępu.
  ///
  /// Zwraca liczbę nowych wpisów. Przy edycji raportu pojazdy już dopisane
  /// są pomijane, żeby ponowny zapis nie mnożył wierszy w karcie.
  ///
  /// [previous] to raport sprzed tej edycji. Pola faktycznie zmienione teraz
  /// w raporcie nadpisują ręczne poprawki w ewidencji — wygrywa ostatnia
  /// edycja. Pól nietkniętych poprawki z ewidencji chronią.
  Future<int> _addToVehicleLog(Report report, {Report? previous}) async {
    final db = ref.read(databaseServiceProvider);
    final notifier = ref.read(vehicleTripsProvider.notifier);
    String driverName(String id) => db.getFirefighter(id)?.lastNameFirst ?? '';

    // Najpierw odśwież przejazdy już powiązane z tym raportem — dopisana
    // godzina powrotu albo zmieniony kierowca muszą trafić do ewidencji.
    final linked =
        db.getAllTrips().where((t) => t.reportId == report.id).toList();
    for (final trip in linked) {
      final force = previous == null
          ? ReportLinkedField.all.toSet()
          : TripFromReport.changedBetween(previous, report,
              vehicleId: trip.vehicleId);
      if (TripFromReport.applyReportFields(trip, report,
          resolveDriverName: driverName, force: force)) {
        await notifier.update(trip);
      }
    }

    final alreadyLogged = linked.map((t) => t.vehicleId).toSet();

    final trips = TripFromReport.build(
      report: report,
      stationAddress: ref.read(unitConfigProvider).stationAddress,
      resolveDriverName: driverName,
      existingVehicleIdsForReport: alreadyLogged,
      createdBy: ref.read(syncStateProvider).userEmail ?? '',
    );

    var added = 0;
    for (final trip in trips) {
      // Identyfikator z raportu i pojazdu mógł zostać zajęty przez przejazd
      // przepięty na inny wóz w starszej wersji — nadpisanie skasowałoby
      // wpisane w nim dane.
      if (db.getTrip(trip.id) != null) continue;
      // Przejazd usunięty ręcznie nie wraca przy kolejnym zapisie raportu.
      if (db.tombstoneOf(SyncKind.trip, trip.id) != null) continue;
      await notifier.add(trip);
      added++;
    }
    return added;
  }

  /// Przypomnienie o jedynej rzeczy, której z raportu wyczytać się nie da.
  ///
  /// Nie blokuje i nie otwiera formularza od razu — kierowca wpisuje licznik
  /// po powrocie do jednostki, a nie w chwili zamykania raportu.
  void _promptForOdometer(int count, GoRouter router) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(count == 1
            ? 'Wyjazd dopisany do ewidencji przejazdów. Po powrocie uzupełnij stan licznika.'
            : 'Wyjazd dopisany do ewidencji przejazdów ($count pojazdy). Po powrocie uzupełnij stany liczników.'),
        // Z przyciskiem Flutter domyślnie trzyma komunikat bez końca — na
        // tablecie zasłaniał „Dalej" w następnym wyjeździe (fix/091).
        duration: const Duration(seconds: 8),
        persist: false,
        showCloseIcon: true,
        action: SnackBarAction(
          label: 'Otwórz',
          onPressed: () => router.push('/trips'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LeaveGuard(
      dirty: _touched,
      onBack: _stepBack,
      child: Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edycja wyjazdu' : 'Nowy wyjazd'),
        actions: [HomeButton(confirmLeave: _touched)],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / _totalSteps,
            backgroundColor: Colors.white24,
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          StepBasicInfo(
            reportNumber: _reportNumber,
            date: _date,
            departureTime: _departureTime,
            returnTime: _returnTime,
            addressLocality: _addressLocality,
            addressStreet: _addressStreet,
            addressDescription: _addressDescription,
            threatCategory: _threatCategory,
            threatSubtype: _threatSubtype,
            selectedVehicleIds: _selectedVehicleIds,
            notes: _notes,
            onChanged: ({
              String? reportNumber,
              DateTime? date,
              TimeOfDay? departureTime,
              TimeOfDay? returnTime,
              bool clearReturnTime = false,
              String? addressLocality,
              String? addressStreet,
              String? addressDescription,
              String? threatCategory,
              String? threatSubtype,
              bool clearThreatSubtype = false,
              List<String>? selectedVehicleIds,
              String? notes,
            }) {
              setState(() {
                _touched = true;
                if (reportNumber != null) _reportNumber = reportNumber;
                if (date != null) _date = date;
                if (departureTime != null) _departureTime = departureTime;
                if (returnTime != null) _returnTime = returnTime;
                if (clearReturnTime) _returnTime = null;
                if (addressLocality != null) {
                  _addressLocality = addressLocality;
                }
                if (addressStreet != null) _addressStreet = addressStreet;
                if (addressDescription != null) {
                  _addressDescription = addressDescription;
                }
                if (threatCategory != null) _threatCategory = threatCategory;
                if (threatSubtype != null) _threatSubtype = threatSubtype;
                if (clearThreatSubtype) _threatSubtype = null;
                if (selectedVehicleIds != null) {
                  _selectedVehicleIds = selectedVehicleIds;
                }
                if (notes != null) _notes = notes;
              });
            },
            onNext: _nextPage,
          ),
          StepCrew(
            crewAssignments: _crewAssignments,
            selectedVehicleIds: _selectedVehicleIds,
            getAllAssignedIds: _getAllAssignedFirefighterIds,
            departureTime: _departureTime,
            returnTime: _returnTime,
            crewTimes: _crewTimes,
            onChanged: () => setState(() => _touched = true),
            onNext: _nextPage,
            onBack: _prevPage,
          ),
          StepSummary(
            reportNumber: _reportNumber,
            date: _date,
            // Cała akcja — od pierwszego do ostatniego zastępu, jak w zapisie.
            departureTime: TimeOfDay.fromDateTime(_actionTimes().departure),
            returnTime: switch (_actionTimes().returnTime) {
              final r? => TimeOfDay.fromDateTime(r),
              null => null,
            },
            crewTimeLabels: _ownTimeLabels(),
            addressLocality: _addressLocality,
            addressStreet: _addressStreet,
            addressDescription: _addressDescription,
            threatCategory: _threatCategory,
            threatSubtype: _threatSubtype,
            crewAssignments: _crewAssignments,
            notes: _notes,
            onSave: _saveReport,
            onBack: _prevPage,
            saving: _saving,
            askEnteredBy: ref.watch(syncStateProvider).isSharedAccount,
            enteredById: _enteredBy,
            enteredByMissing: _enteredByMissing,
            onEnteredByChanged: (id) => setState(() {
              _touched = true;
              _enteredById = id;
              _enteredByMissing = false;
            }),
          ),
        ],
      ),
    ));
  }
}
