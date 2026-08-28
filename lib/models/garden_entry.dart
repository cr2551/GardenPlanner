/// A plant the user has added to their garden, with the date it was planted.
class GardenEntry {
  GardenEntry({
    required this.id,
    required this.plantId,
    required this.plantedOn,
  });

  final String id;
  final String plantId;
  final DateTime plantedOn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'plantedOn': plantedOn.toIso8601String(),
      };

  factory GardenEntry.fromJson(Map<String, dynamic> json) => GardenEntry(
        id: json['id'] as String,
        plantId: json['plantId'] as String,
        plantedOn: DateTime.parse(json['plantedOn'] as String),
      );
}
