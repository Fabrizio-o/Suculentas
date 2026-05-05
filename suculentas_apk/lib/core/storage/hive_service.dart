import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/models/plant_model.dart';
import '../../features/history/data/scan_model.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  static const String catalogBox = 'catalog_box';
  static const String historyBox = 'history_box';

  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register Adapters (Will create these next)
    // Hive.registerAdapter(PlantAdapter());
    // Hive.registerAdapter(ScanModelAdapter());
    
    await Hive.openBox<Plant>(catalogBox);
    await Hive.openBox<ScanModel>(historyBox);
  }
}
