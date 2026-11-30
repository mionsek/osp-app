import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/screens/handovers/handover_form_screen.dart';
import 'package:osp_app/services/database_service.dart';

import '../helpers/test_app.dart';

/// Przekazanie mienia powiązane z wyjazdem (fix/087): wybór wyjazdu
/// uzupełnia miejsce i datę, ale nie nadpisuje tego, co wpisano ręcznie,
/// i nigdy nie wstawia godziny wyjazdu — na druku to „W dniu … o godzinie
/// … przekazuję", czyli chwila przekazania po działaniach.
void main() {
  late Directory tempDir;
  late DatabaseService db;

  setUp(() async {
    tempDir = await setUpTestHive();
    db = seededDb(
      config: UnitConfig(
        unitFullName: 'OSP Testowa',
        locality: 'Kielno',
        onboardingCompleted: true,
      ),
    );
  });
  tearDown(() => disposeTestHive(tempDir));

  Report report(String id, String number, String locality, String street,
          DateTime departure) =>
      Report(
        id: id,
        reportNumber: number,
        year: departure.year,
        date: DateTime(departure.year, departure.month, departure.day),
        departureTime: departure,
        addressLocality: locality,
        addressStreet: street,
        addressDescription: '',
        threatCategory: 'Pożar',
        createdAt: departure,
        updatedAt: departure,
      );

  Future<void> pump(WidgetTester tester, {String? handoverId}) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      await db.reportsBox.put(
          'r1',
          report('r1', '0001/2026', 'Kielno', 'Szkolna 1',
              DateTime(2026, 11, 20, 14, 30)));
      await db.reportsBox.put(
          'r2',
          report('r2', '0002/2026', 'Gdynia', '',
              DateTime(2026, 11, 21, 9, 15)));
    });
    final sync = fakeSync();
    when(() => sync.handoversAwaitingUpload(any())).thenReturn(const {});
    await tester.pumpWidget(
        testApp(HandoverFormScreen(handoverId: handoverId), sync: sync));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String item) async {
    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  String place(WidgetTester tester) => tester
      .widget<TextFormField>(find.widgetWithText(TextFormField, 'Miejsce zdarzenia'))
      .controller!
      .text;

  testWidgets('wyjazd uzupełnia miejsce i datę, ale nie godzinę wyjazdu',
      (tester) async {
    await pump(tester);
    await pick(tester, '0001/2026 — Kielno');

    expect(place(tester), 'Kielno, Szkolna 1');
    expect(find.text('20.11.2026'), findsWidgets);
    expect(find.text('14:30'), findsNothing,
        reason: 'godzina wyjazdu to nie godzina przekazania');
  });

  testWidgets('zmiana wyjazdu nie nadpisuje miejsca wpisanego ręcznie, '
      'a datę z poprzedniego wyjazdu podmienia', (tester) async {
    await pump(tester);
    await pick(tester, '0001/2026 — Kielno');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Miejsce zdarzenia'),
        'Kielno, za remizą');
    await pick(tester, '0002/2026 — Gdynia');

    expect(place(tester), 'Kielno, za remizą');
    expect(find.text('21.11.2026'), findsWidgets);
  });

  testWidgets('bez ręcznej poprawki zmiana wyjazdu zmienia też miejsce',
      (tester) async {
    await pump(tester);
    await pick(tester, '0001/2026 — Kielno');
    await pick(tester, '0002/2026 — Gdynia');
    expect(place(tester), 'Gdynia');
  });
}
