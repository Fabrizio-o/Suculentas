import 'package:hive_flutter/hive_flutter.dart';
import '../shared/models/plant_model.dart';
import '../features/history/data/scan_model.dart';
import '../features/consultation/data/consultation_model.dart';

class Initializer {
  static Future<void> init() async {
    // 1. Hive Setup
    await Hive.initFlutter();
    Hive.registerAdapter(PlantAdapter());
    Hive.registerAdapter(ScanModelAdapter());
    Hive.registerAdapter(ConsultationModelAdapter());
    
    await Hive.openBox<Plant>('catalog_box');
    await Hive.openBox<ScanModel>('history_box');
    await Hive.openBox<ConsultationModel>('consultations_box');
  }
}
