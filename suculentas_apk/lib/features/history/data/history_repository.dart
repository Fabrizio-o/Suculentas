import 'package:hive/hive.dart';
import '../data/scan_model.dart';

class HistoryRepository {
  final Box<ScanModel> _box = Hive.box<ScanModel>('history_box');

  Future<void> saveScan(ScanModel scan) async {
    await _box.add(scan);
  }

  List<ScanModel> getHistory() {
    return _box.values.toList().reversed.toList();
  }

  Future<void> clearHistory() async {
    await _box.clear();
  }
}
