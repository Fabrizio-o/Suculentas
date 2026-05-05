import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TfLiteService {
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isModelLoaded = false;

  static final TfLiteService _instance = TfLiteService._internal();
  factory TfLiteService() => _instance;
  TfLiteService._internal();

  bool get isModelLoaded => _isModelLoaded;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model/model.tflite');
      final String labelsData = await rootBundle.loadString('assets/model/labels.txt');
      _labels = labelsData.split('\n').where((s) => s.isNotEmpty).toList();
      _isModelLoaded = true;
      debugPrint('TfLiteService: Modelo cargado correctamente (${_labels?.length} clases)');
    } catch (e, stackTrace) {
      _isModelLoaded = false;
      debugPrint('TfLiteService: ERROR al cargar modelo: $e');
      debugPrint('StackTrace: $stackTrace');
    }
  }

  Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    if (!_isModelLoaded) await loadModel();
    if (!_isModelLoaded) return {'error': 'Modelo no cargado'};

    try {
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final img.Image? originalImage = img.decodeImage(imageBytes);
      if (originalImage == null) return {'error': 'Error al decodificar imagen'};

      final img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);

      final Float32List input = Float32List(1 * 224 * 224 * 3);
      var index = 0;
      for (var y = 0; y < 224; y++) {
        for (var x = 0; x < 224; x++) {
          final img.Pixel pixel = resizedImage.getPixel(x, y);
          input[index++] = pixel.r / 255.0;
          input[index++] = pixel.g / 255.0;
          input[index++] = pixel.b / 255.0;
        }
      }

      final output = Float32List(1 * (_labels?.length ?? 0)).reshape([1, _labels?.length ?? 0]);
      _interpreter!.run(input.reshape([1, 224, 224, 3]), output);

      final List<double> results = List<double>.from(output[0]);
      double maxConfidence = -1.0;
      int maxIndex = -1;
      
      for (int i = 0; i < results.length; i++) {
        if (results[i] > maxConfidence) {
          maxConfidence = results[i];
          maxIndex = i;
        }
      }

      return {
        'label': _labels![maxIndex],
        'confidence': maxConfidence,
        'index': maxIndex,
      };
    } catch (e) {
      return {'error': 'Error en inferencia: $e'};
    }
  }

  void dispose() {
    _interpreter?.close();
  }
}
