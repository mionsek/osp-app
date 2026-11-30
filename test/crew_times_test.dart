import 'package:flutter_test/flutter_test.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/services/crew_times.dart';
import 'package:osp_app/services/sync_json.dart';

/// Godziny każdego zastępu osobno (feature/090, Dawid 30.11.2026: „jeden
/// wóz jechał na akcję o 13, a drugi o 16 — nie możemy dać obydwu tej
/// samej godziny").
void main() {
  DateTime at(int h, [int m = 0, int day = 10]) => DateTime(2026, 8, day, h, m);

  Report report(List<CrewAssignment> crews) => Report(
        id: 'r1',
        reportNumber: '0001/2026',
        year: 2026,
        date: DateTime(2026, 8, 10),
        departureTime: at(13),
        returnTime: at(15),
        addressLocality: 'Kielno',
        addressStreet: '',
        addressDescription: '',
        threatCategory: 'Pożar',
        crewAssignments: crews,
        createdAt: at(13),
        updatedAt: at(13),
      );

  CrewAssignment crew(String id) => CrewAssignment(vehicleId: id, vehicleName: id);

  group('CrewTimes.apply', () {
    test('przyklad Dawida: 13:00–15:00 i 16:00–19:00 — raport 13–19, kazdy '
        'zastep swoje', () {
      final r = report([crew('gba'), crew('glm')]);
      CrewTimes.apply(r, {
        'gba': (departure: at(13), returnTime: at(15)),
        'glm': (departure: at(16), returnTime: at(19)),
      });

      expect(r.departureTime, at(13));
      expect(r.returnTime, at(19));
      final gba = r.crewAssignments[0];
      final glm = r.crewAssignments[1];
      expect((r.departureOf(gba), r.returnOf(gba)), (at(13), at(15)));
      expect((r.departureOf(glm), r.returnOf(glm)), (at(16), at(19)));
      expect(gba.departureTime, isNull,
          reason: 'wlasna godzina tylko tam, gdzie rozni sie od raportu');
      expect(glm.returnTime, isNull);
    });

    test('te same godziny wszedzie — zastepy bez wlasnych godzin, jak '
        'dawniej', () {
      final r = report([crew('gba'), crew('glm')]);
      final changed = CrewTimes.apply(r, CrewTimes.of(r));
      expect(changed, isFalse);
      expect(r.crewAssignments.any((c) => c.hasOwnTimes), isFalse);
    });

    test('powrot po polnocy liczy sie jako najpozniejszy', () {
      final r = report([crew('gba'), crew('glm')]);
      CrewTimes.apply(r, {
        'gba': (departure: at(23, 10), returnTime: at(1, 30, 11)),
        'glm': (departure: at(23, 20), returnTime: at(0, 50, 11)),
      });
      expect(r.returnTime, at(1, 30, 11));
    });

    test('brak powrotu wszedzie daje pusty powrot zamiast zmyslonego', () {
      final r = report([crew('gba')]);
      CrewTimes.apply(r, {'gba': (departure: at(13), returnTime: null)});
      expect(r.returnTime, isNull);
    });
  });

  test('godziny zastepu przechodza przez serwer; bez nich zapis jak dawniej',
      () {
    final own = CrewAssignment(
      vehicleId: 'glm',
      vehicleName: 'GLM',
      departureTime: at(16),
      returnTime: at(19),
    );
    final back = SyncJson.crewFromJson(SyncJson.crewToJson(own));
    expect(back.departureTime, at(16));
    expect(back.returnTime, at(19));

    final plain = SyncJson.crewToJson(crew('gba'));
    expect(plain.containsKey('departureTime'), isFalse,
        reason: 'dawne raporty nie róznia sie od serwera i nie ida drugi raz');
    expect(plain.containsKey('returnTime'), isFalse);
  });
}
