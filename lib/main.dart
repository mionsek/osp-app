import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'core/theme/osp_theme.dart';
import 'core/router/app_router.dart';
import 'models/sync_state.dart';
import 'services/database_service.dart';
import 'services/sync_service.dart';
import 'providers/providers.dart';
import 'services/error_log.dart';

/// Wersja testowa obok wersji ze Sklepu (`--dart-define=OSP_TEST=true`,
/// razem z `--android-project-arg=testowa=true`, android/app/build.gradle.kts).
const bool isTestBuild = bool.fromEnvironment('OSP_TEST');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.initialize();
  // Dziennik błędów do „Zgłoś problem" (fix/087) — dotąd błędy szły tylko
  // do debugPrint i z prawdziwego telefonu nie było czego obejrzeć.
  final flutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    ErrorLog.record('Ekran', details.exception, details.stack);
    flutterOnError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorLog.record('Aplikacja', error, stack);
    return false;
  };
  // Serwer jednostek (feature/081). Konfiguracja z google-services.json;
  // bez niej aplikacja działa dalej, tylko na telefonie (tryb offline).
  try {
    await Firebase.initializeApp();
    // Kolejkę zmian bez sieci prowadzi już lokalna baza (Hive) — druga
    // kolejka w Firestore wysyłałaby te same zmiany dwa razy.
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: false);
  } catch (e) {
    debugPrint('Firebase niedostępny: $e');
  }
  // Wersja do notatki członka jednostki (feature/080) — widać ją na liście
  // „Członkowie jednostki", np. kto jeszcze nie zaktualizował aplikacji.
  try {
    SyncService.appVersion = (await PackageInfo.fromPlatform()).version +
        (isTestBuild ? ' (test)' : '');
  } catch (_) {}
  // Czcionka wydruków (Open Sans) jest w paczce aplikacji — jej licencja
  // wymaga dołączenia tekstu licencji.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Open Sans'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
    // Cztery ikony z Material Design Icons (OspIcons) — Apache 2.0.
    yield LicenseEntryWithLineBreaks(
      const ['Material Design Icons'],
      await rootBundle.loadString('assets/fonts/MDI-LICENSE.txt'),
    );
  });
  runApp(const ProviderScope(child: OspApp()));
}

/// Migracje danych, których wynik nie jest potrzebny do narysowania
/// pierwszego ekranu.
///
/// Świadomie **po** `runApp`, a nie przed: to trzy pełne przebiegi po
/// raportach i przejazdach z zapisem do Hive, wykonywane przy każdym
/// uruchomieniu. Wykonane przed `runApp` opóźniały pierwszą klatkę tym
/// bardziej, im więcej jednostka ma danych — czyli najmocniej u tych,
/// którzy używają aplikacji najdłużej.
///
/// Ekran główny czyta dane przez providery, więc gdy migracja coś zmieni,
/// odświeżamy je i widok sam się przerysuje.
Future<void> _runMigrations(WidgetRef ref) async {
  final db = ref.read(databaseServiceProvider);

  // Słownik zagrożeń do aktualnych stałych list.
  await db.ensureDefaultThreats();
  ref.read(threatsProvider.notifier).refresh();

  final stationAddress = db.getConfig().stationAddress;

  // Powrót po północy zapisany na dzień wyjazdu — musi zostać naprawiony
  // przed uzgadnianiem, żeby do ewidencji trafiła już poprawna godzina.
  final overnight = await db.fixOvernightReturnTimes();
  if (overnight > 0) ref.read(reportsProvider.notifier).refresh();

  // Wyjazdy zapisane, zanim istniała ewidencja przejazdów, nie mają swojego
  // wiersza w karcie drogowej.
  final added = await db.backfillTripsFromReports(
    stationAddress: stationAddress,
  );
  // Dane rozjechane, zanim istniała synchronizacja raport → ewidencja
  // (np. godzina powrotu dopisana w starszej wersji aplikacji).
  final reconciled = await db.reconcileTripsWithReports();
  // „Skąd" w przejazdach sprzed wpisania adresu remizy uzupełnia się już
  // tylko przy zapisie nowego adresu w Ustawieniach — przy każdym starcie
  // wracało też tam, gdzie ktoś je celowo wyczyścił (fix/087).

  if (added + reconciled > 0) {
    ref.read(vehicleTripsProvider.notifier).refresh();
  }
}

class OspApp extends ConsumerStatefulWidget {
  const OspApp({super.key});

  @override
  ConsumerState<OspApp> createState() => _OspAppState();
}

class _OspAppState extends ConsumerState<OspApp> with WidgetsBindingObserver {
  /// Powrót do aplikacji z tła — synchronizacja co 5 minut stoi, gdy Android
  /// uśpi aplikację.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(syncStateProvider.notifier).onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Migracje i logowanie po pierwszej klatce — ekran główny nie potrzebuje
    // ich wyniku, żeby się narysować.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _runMigrations(ref);

      if (!mounted) return;
      final authService = ref.read(authServiceProvider);
      await authService.trySilentSignIn();
      if (!mounted) return;
      await ref.read(syncStateProvider.notifier).initialize();
    });
  }

  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    // Nowy numer wyjazdu po powtórzeniu z dwóch telefonów — na każdym
    // ekranie, bo synchronizacja przychodzi w tle.
    ref.listen<SyncState>(syncStateProvider, (_, next) {
      if (next.renumberNotes.isEmpty) return;
      _messenger.currentState?.showSnackBar(SnackBar(
        backgroundColor: OspTheme.attention,
        // Zostaje do „OK" (fix/091): numer mógł już trafić na wydruk,
        // więc tego nie wolno przegapić.
        persist: true,
        content: Text(next.renumberNotes.join('\n\n')),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ));
      // Nie w trakcie powiadamiania o tej samej zmianie stanu.
      Future.microtask(
          () => ref.read(syncStateProvider.notifier).clearRenumberNotes());
    });

    return MaterialApp.router(
      scaffoldMessengerKey: _messenger,
      title: isTestBuild ? 'Raporty OSP TEST' : 'Raporty OSP',
      // Wersja testowa rozpoznawalna na każdym ekranie — rozmawia z tym samym
      // serwerem co wersja ze Sklepu.
      builder: isTestBuild
          ? (context, child) => Banner(
                message: 'TEST',
                location: BannerLocation.topEnd,
                color: OspTheme.testBuild,
                child: child ?? const SizedBox.shrink(),
              )
          : null,
      theme: OspTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pl')],
      locale: const Locale('pl'),
    );
  }
}
