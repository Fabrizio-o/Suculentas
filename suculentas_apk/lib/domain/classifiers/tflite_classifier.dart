// ignore_for_file: avoid_print
import 'dart:io';

class TFLiteClassifier {
  Future<void> initialize() async {
    print('✅ Clasificador simulado inicializado');
  }

  Future<Map<String, double>> classifyImage(File imageFile) async {
    // Simulación temporal mientras arreglamos TFLite
    await Future.delayed(const Duration(seconds: 2));
    
    // Resultados simulados (reales después)
    return {
      'Sanas': 0.85,
      'Podredumbre de raíces': 0.05,
      'Hongos foliares': 0.04,
      'Cochinilla algodonosa': 0.03,
      'Pulgones': 0.02,
      'Ácaros o araña roja': 0.01,
    };
  }

  Future<MapEntry<String, double>> getTopPrediction(File imageFile) async {
    final predictions = await classifyImage(imageFile);
    return predictions.entries.first;
  }

  void dispose() {
    print('🔴 Clasificador eliminado');
  }
}