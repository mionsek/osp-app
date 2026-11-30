import 'package:hive/hive.dart';
import 'crew_assignment.dart';

part 'report.g.dart';

@HiveType(typeId: 4)
class Report extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String reportNumber;

  @HiveField(2)
  int year;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  DateTime departureTime;

  @HiveField(5)
  DateTime? returnTime;

  @HiveField(6)
  String addressLocality;

  @HiveField(7)
  String addressStreet;

  @HiveField(17, defaultValue: '')
  String addressDescription;

  @HiveField(8)
  String threatCategory;

  @HiveField(9)
  String? threatSubtype;

  @HiveField(10)
  List<CrewAssignment> crewAssignments;

  @HiveField(11)
  String? operationCommanderId;

  @HiveField(12)
  String? notes;

  @HiveField(13)
  DateTime createdAt;

  @HiveField(14)
  DateTime updatedAt;

  @HiveField(15)
  String createdBy;

  /// Sync status: 'local', 'queued', 'sent'.
  @HiveField(16)
  String syncStatus;

  /// Ratownik, który wpisał wyjazd na wspólnym koncie jednostki (np. tablet
  /// w samochodzie) — tam [createdBy] mówi tylko, z którego konta. Na
  /// prywatnych kontach puste: autorem jest właściciel konta.
  @HiveField(18)
  String? enteredById;

  Report({
    required this.id,
    required this.reportNumber,
    required this.year,
    required this.date,
    required this.departureTime,
    this.returnTime,
    required this.addressLocality,
    this.addressStreet = '',
    this.addressDescription = '',
    required this.threatCategory,
    this.threatSubtype,
    List<CrewAssignment>? crewAssignments,
    this.operationCommanderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy = '',
    this.syncStatus = 'local',
    this.enteredById,
  }) : crewAssignments = crewAssignments ?? [];

  int get vehicleCount => crewAssignments.length;

  /// Wyjazd zastępu [crew]: własny albo — gdy go nie ma — całej akcji
  /// (feature/090). [departureTime] raportu to wyjazd pierwszego zastępu.
  DateTime departureOf(CrewAssignment crew) =>
      crew.departureTime ?? departureTime;

  /// Powrót zastępu [crew]: własny albo całej akcji. [returnTime] raportu
  /// to powrót ostatniego zastępu.
  DateTime? returnOf(CrewAssignment crew) => crew.returnTime ?? returnTime;

  int get totalFirefighters {
    final ids = <String>{};
    for (final crew in crewAssignments) {
      ids.addAll(crew.allAssignedIds);
    }
    return ids.length;
  }
}
