import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/screens/reports/steps/step_crew.dart';
import 'package:osp_app/screens/trips/trip_form_screen.dart';
import 'package:osp_app/widgets/person_field.dart';

import '../helpers/test_app.dart';

/// Wybór osoby z podpowiedzi zamyka klawiaturę (fix/105).
///
/// Dawid 18.12.2026: „jak dodajemy strażaków/cokolwiek z listy, to fajnie
/// byłoby, że jak już wybierzemy, to klawiatura znika (teraz znika po
/// kliknięciu OK/Enter)”.
void main() {
  late Directory tempDir;

  // Dane tylko w `setUp` — zapis Hive w ciele `testWidgets` potrafi
  // zawiesić `pumpAndSettle` (patrz trip_form_test.dart).
  setUp(() async {
    tempDir = await setUpTestHive();
    seededDb(
      vehicles: [Vehicle(id: 'v1', name: 'GBA 2.5/16', seats: 4)],
      firefighters: [
        firefighter('ff1', 'Jan', 'Kowalski', isDriver: true),
        firefighter('ff2', 'Anna', 'Nowak'),
      ],
      config: UnitConfig(unitFullName: 'OSP Testowa', onboardingCompleted: true),
    );
  });

  tearDown(() => disposeTestHive(tempDir));

  Future<void> pick(WidgetTester tester, Finder field, String typed,
      String option) async {
    await tester.tap(field);
    await tester.enterText(field, typed);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('wspólne pole osoby (przejazd, praca sprzętu)', (tester) async {
    final picked = <String?>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PersonField(
          label: 'Obsługujący',
          initialName: '',
          people: [firefighter('ff1', 'Jan', 'Kowalski')],
          onChanged: (_, id) => picked.add(id),
        ),
      ),
    ));

    await pick(tester, find.byType(TextFormField), 'Kow', 'Kowalski Jan');

    expect(tester.testTextInput.isVisible, isFalse);
    expect(picked.last, 'ff1');
  });

  testWidgets('kierowca w przejeździe', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        testApp(const TripFormScreen(initialVehicleId: 'v1')));
    await tester.pumpAndSettle();

    final driver = find.widgetWithText(TextFormField, 'Kierowca');
    await tester.ensureVisible(driver);
    await pick(tester, driver, 'Kow', 'Kowalski Jan');

    expect(tester.testTextInput.isVisible, isFalse);
  });

  group('zastęp w kreatorze wyjazdu', () {
    late List<String?> driverIds;

    Future<void> pumpCrew(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      driverIds = [];
      final crew = CrewAssignment(vehicleId: 'v1', vehicleName: 'GBA 2.5/16');
      await tester.pumpWidget(testApp(Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => StepCrew(
            crewAssignments: {'v1': crew},
            selectedVehicleIds: const ['v1'],
            getAllAssignedIds: ({excludeVehicleId}) => {},
            departureTime: const TimeOfDay(hour: 10, minute: 0),
            crewTimes: const {},
            onChanged: () => setState(() => driverIds.add(crew.driverId)),
            onNext: () {},
            onBack: () {},
          ),
        ),
      )));
      await tester.pumpAndSettle();
    }

    Finder driverField() => find.byType(TextField).first;

    testWidgets('wybór z listy: klawiatura znika, osoba przypisana raz',
        (tester) async {
      await pumpCrew(tester);
      // Nowak nie ma uprawnień kierowcy — ostrzeżenie ma być jedno.
      await pick(tester, driverField(), 'Now', 'Nowak Anna');

      expect(tester.testTextInput.isVisible, isFalse);
      expect(driverIds, ['ff2'],
          reason: 'utrata fokusu po wyborze nie przypisuje drugi raz');
      expect(find.textContaining('nie ma w aplikacji uprawnień'),
          findsOneWidget);
    });

    testWidgets('nazwisko wpisane z ręki dalej dopasowuje się po wyjściu '
        'z pola', (tester) async {
      await pumpCrew(tester);
      await tester.tap(driverField());
      await tester.enterText(driverField(), 'Kowalski Jan');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      expect(driverIds, ['ff1']);
    });

    testWidgets('po wyborze z listy i wyczyszczeniu kolejne wpisanie z ręki '
        'też się dopasowuje', (tester) async {
      await pumpCrew(tester);
      await pick(tester, driverField(), 'Kow', 'Kowalski Jan');
      await tester.tap(find.byTooltip('Usuń przypisanie'));
      await tester.pumpAndSettle();

      await tester.tap(driverField());
      await tester.enterText(driverField(), 'Nowak Anna');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      expect(driverIds, ['ff1', null, 'ff2']);
    });
  });
}
