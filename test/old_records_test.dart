import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:osp_app/models/models.dart';
import 'package:osp_app/providers/providers.dart';
import 'package:osp_app/services/database_service.dart';

/// Zapisy z wersji 1.10.1 otwarte nową wersją (feature/113): sprzęt bez
/// „Rodzaju" i konfiguracja bez liczby egzemplarzy.
void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('osp_old');
    Hive.init(dir.path);
    DatabaseService.registerAdapters();
  });

  tearDown(() async {
    Hive.registerAdapter(EquipmentAdapter(), override: true);
    Hive.registerAdapter(UnitConfigAdapter(), override: true);
    await Hive.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test('sprzęt i konfiguracja z 1.10.1 otwierają się z domyślnymi '
      'wartościami', () async {
    Hive.registerAdapter(_Equipment1101(), override: true);
    Hive.registerAdapter(_UnitConfig1101(), override: true);
    await DatabaseService.openBoxes();
    final db = DatabaseService();
    await db.equipmentBox.put(
        'e1', Equipment(id: 'e1', name: 'Pilarka 1', brand: 'Stihl', kind: 'x'));
    await db.configBox.put(
        'main',
        UnitConfig(
            unitFullName: 'OSP Kielno',
            btPrinterMac: 'AA:BB',
            btPrinterName: 'NETUM',
            reportCopies: 2,
            handoverCopies: 1,
            separateCrewCards: true));
    await Hive.close();

    Hive.registerAdapter(EquipmentAdapter(), override: true);
    Hive.registerAdapter(UnitConfigAdapter(), override: true);
    await DatabaseService.openBoxes();
    final saw = db.getEquipment('e1')!;
    expect([saw.name, saw.brand, saw.kind], ['Pilarka 1', 'Stihl', '']);
    expect(saw.cardKind, 'Pilarka 1');
    final config = db.getConfig();
    expect(config.btPrinterName, 'NETUM');
    expect([config.reportCopies, config.handoverCopies], [1, 2]);
    expect(config.separateCrewCards, isFalse);
  });

  test('ponowna konfiguracja jednostki nie zeruje ustawień druku', () async {
    await DatabaseService.openBoxes();
    final db = DatabaseService();
    await db.configBox.put(
        'main',
        UnitConfig(
            btPrinterMac: 'AA:BB',
            btPrinterName: 'NETUM',
            reportCopies: 2,
            handoverCopies: 1,
            separateCrewCards: true));

    await UnitConfigNotifier(db).completeOnboarding('OSP Kielno');
    final config = db.getConfig();
    expect(config.unitFullName, 'OSP Kielno');
    expect(config.onboardingCompleted, isTrue);
    expect([config.btPrinterMac, config.btPrinterName], ['AA:BB', 'NETUM']);
    expect([config.reportCopies, config.handoverCopies], [2, 1]);
    expect(config.separateCrewCards, isTrue);
  });
}

/// Zapis sprzętu w 1.10.1 — bez pola 10.
class _Equipment1101 extends EquipmentAdapter {
  @override
  void write(BinaryWriter writer, Equipment obj) {
    final fields = [
      obj.id,
      obj.name,
      obj.vehicleId,
      obj.poweredByVehicle,
      obj.fuelType,
      obj.fuelPerHour,
      obj.model,
      obj.serialNumber,
      obj.updatedAt,
      obj.brand,
    ];
    writer.writeByte(fields.length);
    for (var i = 0; i < fields.length; i++) {
      writer
        ..writeByte(i)
        ..write(fields[i]);
    }
  }
}

/// Zapis konfiguracji w 1.10.1 — bez pól 11–13.
class _UnitConfig1101 extends UnitConfigAdapter {
  @override
  void write(BinaryWriter writer, UnitConfig obj) {
    final fields = [
      obj.namePrefix,
      obj.locality,
      obj.onboardingCompleted,
      obj.isAdmin,
      obj.ownerEmail,
      obj.btPrinterMac,
      obj.btPrinterName,
      obj.unitFullName,
      obj.unitStreet,
      obj.pskEmail,
      obj.extraEmails,
    ];
    writer.writeByte(fields.length);
    for (var i = 0; i < fields.length; i++) {
      writer
        ..writeByte(i)
        ..write(fields[i]);
    }
  }
}
