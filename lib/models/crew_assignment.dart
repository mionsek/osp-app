                                                                                                                                                                                            import 'package:hive/hive.dart';

part 'crew_assignment.g.dart';

@HiveType(typeId: 2)
class CrewAssignment extends HiveObject {
  @HiveField(0)
  String vehicleId;

  @HiveField(1)
  String vehicleName;

  /// ID of the firefighter assigned as driver (seat 1).
  @HiveField(2)
  String? driverId;

  /// ID of the firefighter assigned as commander (seat 2).
  @HiveField(3)
  String? commanderId;

  /// IDs of remaining crew members (seats 3–N).
  @HiveField(4)
  List<String> crewMemberIds;

  /// Wyjazd tego zastępu, gdy inny niż wyjazd całej akcji — np. drugi wóz
  /// zadysponowany później (feature/090). `null` — jak w raporcie
  /// ([Report.departureOf]).
  @HiveField(5)
  DateTime? departureTime;

  /// Powrót tego zastępu, gdy inny niż powrót całej akcji. `null` — jak
  /// w raporcie ([Report.returnOf]).
  @HiveField(6)
  DateTime? returnTime;

  CrewAssignment({
    required this.vehicleId,
    required this.vehicleName,
    this.driverId,
    this.commanderId,
    List<String>? crewMemberIds,
    this.departureTime,
    this.returnTime,
  }) : crewMemberIds = crewMemberIds ?? [];

  /// Zastęp ma godziny inne niż cała akcja.
  bool get hasOwnTimes => departureTime != null || returnTime != null;

  /// All firefighter IDs assigned to this vehicle (non-null, non-empty).
  List<String> get allAssignedIds {
    return [
      if (driverId != null && driverId!.isNotEmpty) driverId!,
      if (commanderId != null && commanderId!.isNotEmpty) commanderId!,
      ...crewMemberIds.where((id) => id.isNotEmpty),
    ];
  }

  CrewAssignment copyWith({
    String? vehicleId,
    String? vehicleName,
    String? driverId,
    String? commanderId,
    List<String>? crewMemberIds,
  }) {
    return CrewAssignment(
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleName: vehicleName ?? this.vehicleName,
      driverId: driverId ?? this.driverId,
      commanderId: commanderId ?? this.commanderId,
      crewMemberIds: crewMemberIds ?? List.from(this.crewMemberIds),
      departureTime: departureTime,
      returnTime: returnTime,
    );
  }
}
