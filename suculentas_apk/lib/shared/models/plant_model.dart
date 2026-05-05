import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Plant extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final String imageUrl;
  @HiveField(4)
  final String scientificName;
  @HiveField(5)
  final String watering;
  @HiveField(6)
  final String sunlight;
  @HiveField(7)
  final String careTips;

  Plant({
    required this.id,
    required this.name,
    required this.description,
    this.imageUrl = '',
    this.scientificName = '',
    this.watering = 'Moderado',
    this.sunlight = 'Luz indirecta',
    this.careTips = '',
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['common_name'] ?? json['name'] ?? 'Suculenta',
      description: json['description'] ?? 'Sin descripción disponible.',
      imageUrl: json['default_image']?['regular_url'] ?? json['imageUrl'] ?? '',
      scientificName: (json['scientific_name'] is List)
          ? (json['scientific_name'] as List).firstOrNull?.toString() ?? ''
          : json['scientificName']?.toString() ?? '',
      watering: json['watering']?.toString() ?? 'Moderado',
      sunlight: (json['sunlight'] is List)
          ? (json['sunlight'] as List).join(', ')
          : json['sunlight']?.toString() ?? 'Luz indirecta',
      careTips: json['careTips']?.toString() ?? '',
    );
  }
}

class PlantAdapter extends TypeAdapter<Plant> {
  @override
  final int typeId = 0;

  @override
  Plant read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Plant(
      id: fields[0] as int? ?? 0,
      name: fields[1] as String? ?? '',
      description: fields[2] as String? ?? '',
      imageUrl: fields[3] as String? ?? '',
      scientificName: fields[4] as String? ?? '',
      watering: fields[5] as String? ?? 'Moderado',
      sunlight: fields[6] as String? ?? 'Luz indirecta',
      careTips: fields[7] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, Plant obj) {
    writer.writeByte(8); // number of fields
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.name);
    writer.writeByte(2); writer.write(obj.description);
    writer.writeByte(3); writer.write(obj.imageUrl);
    writer.writeByte(4); writer.write(obj.scientificName);
    writer.writeByte(5); writer.write(obj.watering);
    writer.writeByte(6); writer.write(obj.sunlight);
    writer.writeByte(7); writer.write(obj.careTips);
  }
}
