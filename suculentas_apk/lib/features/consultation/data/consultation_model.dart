import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class ConsultationModel extends HiveObject {
  @HiveField(0)
  final String question;
  @HiveField(1)
  final String answer;
  @HiveField(2)
  final DateTime timestamp;

  ConsultationModel({
    required this.question,
    required this.answer,
    required this.timestamp,
  });
}

class ConsultationModelAdapter extends TypeAdapter<ConsultationModel> {
  @override
  final int typeId = 2;

  @override
  ConsultationModel read(BinaryReader reader) {
    return ConsultationModel(
      question: reader.readString(),
      answer: reader.readString(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, ConsultationModel obj) {
    writer.writeString(obj.question);
    writer.writeString(obj.answer);
    writer.writeInt(obj.timestamp.millisecondsSinceEpoch);
  }
}
