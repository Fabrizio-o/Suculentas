import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class ScanModel extends HiveObject {
  @HiveField(0)
  final String imagePath;
  @HiveField(1)
  final String label;
  @HiveField(2)
  final double confidence;
  @HiveField(3)
  final DateTime timestamp;

  ScanModel({
    required this.imagePath,
    required this.label,
    required this.confidence,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'imagePath': imagePath,
    'label': label,
    'confidence': confidence,
    'timestamp': timestamp.toIso8601String(),
  };
}

class ScanModelAdapter extends TypeAdapter<ScanModel> {
  @override
  final int typeId = 1;

  @override
  ScanModel read(BinaryReader reader) {
    return ScanModel(
      imagePath: reader.readString(),
      label: reader.readString(),
      confidence: reader.readDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, ScanModel obj) {
    writer.writeString(obj.imagePath);
    writer.writeString(obj.label);
    writer.writeDouble(obj.confidence);
    writer.writeInt(obj.timestamp.millisecondsSinceEpoch);
  }
}
