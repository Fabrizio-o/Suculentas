import 'package:hive/hive.dart';
import 'consultation_model.dart';

class ConsultationRepository {
  final Box<ConsultationModel> _box = Hive.box<ConsultationModel>('consultations_box');

  Future<void> save(ConsultationModel consultation) async {
    await _box.add(consultation);
    
    // Mantener solo las últimas 3 consultas
    while (_box.length > 3) {
      await _box.deleteAt(0);
    }
  }

  List<ConsultationModel> getAll() {
    return _box.values.toList().reversed.toList();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
