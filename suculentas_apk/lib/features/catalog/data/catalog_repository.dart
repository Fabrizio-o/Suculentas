import 'package:hive/hive.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../shared/models/plant_model.dart';

class CatalogRepository {
  static const String _baseUrl = 'https://perenual.com/api/species-list';
  static const String _apiKey = 'sk-6nqy65ea97672221b4431';

  final Box<Plant> _box = Hive.box<Plant>('catalog_box');
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    validateStatus: (status) => true,
  ));

  // ─── Catálogo local completo de suculentas ───
  static final List<Plant> _defaultCatalog = [
    Plant(
      id: 1001,
      name: 'Echeveria Elegans',
      scientificName: 'Echeveria elegans',
      description: 'Suculenta en forma de roseta con hojas azul-verdosas cubiertas de pruina. '
          'Originaria de México, es una de las suculentas más populares del mundo.',
      watering: 'Cada 7-10 días en verano, cada 15-20 días en invierno',
      sunlight: 'Luz brillante indirecta, 6 horas diarias',
      careTips: '• Sustrato: 50% tierra, 25% perlita, 25% arena\n'
          '• No mojar las hojas al regar\n'
          '• Temperatura ideal: 15-27°C\n'
          '• Propagar por hojas o esquejes',
    ),
    Plant(
      id: 1002,
      name: 'Haworthia',
      scientificName: 'Haworthia attenuata',
      description: 'Pequeña suculenta con hojas puntiagudas marcadas con bandas blancas. '
          'Tolera muy bien la sombra parcial, ideal para interiores.',
      watering: 'Cada 10-14 días, dejar secar entre riegos',
      sunlight: 'Sombra parcial o luz filtrada',
      careTips: '• Perfecta para interiores con poca luz\n'
          '• No necesita sol directo\n'
          '• Sustrato con buen drenaje\n'
          '• Muy resistente a plagas',
    ),
    Plant(
      id: 1003,
      name: 'Lengua de Suegra',
      scientificName: 'Sansevieria trifasciata',
      description: 'Planta de hojas verticales y rígidas con bordes amarillos. '
          'Purifica el aire y es casi indestructible. Ideal para principiantes.',
      watering: 'Cada 2-3 semanas, muy tolerante a la sequía',
      sunlight: 'Cualquier condición, desde sombra hasta sol directo',
      careTips: '• Purifica el aire (NASA la recomienda)\n'
          '• Tolera olvidos de riego\n'
          '• Crecimiento lento pero longevo\n'
          '• Dividir cada 2-3 años',
    ),
    Plant(
      id: 1004,
      name: 'Aloe Vera',
      scientificName: 'Aloe barbadensis',
      description: 'Planta medicinal con hojas carnosas llenas de gel curativo. '
          'Usada desde la antigüedad para quemaduras, hidratación y salud digestiva.',
      watering: 'Cada 2-3 semanas, nunca encharcar',
      sunlight: 'Sol directo o luz brillante, 6+ horas',
      careTips: '• El gel es comestible y medicinal\n'
          '• Excelente para quemaduras leves\n'
          '• Produce hijuelos para propagar\n'
          '• Maceta con agujeros de drenaje obligatorios',
    ),
    Plant(
      id: 1005,
      name: 'Sedum Burrito',
      scientificName: 'Sedum morganianum',
      description: 'Suculenta colgante con tallos cubiertos de hojas gorditas en forma de gota. '
          'También conocida como "Cola de Burro". Perfecta para macetas elevadas.',
      watering: 'Cada 10-14 días, sustrato seco entre riegos',
      sunlight: 'Luz brillante indirecta, evitar sol directo intenso',
      careTips: '• Las hojas se caen fácilmente (normal)\n'
          '• Cada hoja caída puede generar una nueva planta\n'
          '• Ideal para macetas colgantes\n'
          '• No mover mucho la planta',
    ),
    Plant(
      id: 1006,
      name: 'Crassula Ovata',
      scientificName: 'Crassula ovata',
      description: 'Conocida como "Árbol de Jade" o "Planta del Dinero". '
          'Puede vivir décadas y se convierte en un pequeño arbusto con tronco leñoso.',
      watering: 'Cada 7-14 días en verano, mensual en invierno',
      sunlight: 'Sol directo parcial, mínimo 4 horas',
      careTips: '• Puede vivir más de 50 años\n'
          '• En Feng Shui atrae la prosperidad\n'
          '• Podar para dar forma de bonsái\n'
          '• Sensible al exceso de agua',
    ),
  ];

  /// Obtiene las plantas: primero del cache, luego intenta API, y fallback local.
  Future<List<Plant>> getPlants({bool forceRefresh = false}) async {
    // Si hay datos en cache y no se fuerza actualización
    if (_box.isNotEmpty && !forceRefresh) {
      return _box.values.toList();
    }

    // Intentar desde API
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {'key': _apiKey, 'q': 'succulent'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        if (data.isNotEmpty) {
          final plants = data.map((e) => Plant.fromJson(e)).toList();
          await _box.clear();
          await _box.addAll(plants);
          return plants;
        }
      }
    } catch (e) {
      debugPrint('Error sincronizando catálogo: $e');
    }

    // Fallback: usar cache existente o catálogo local predeterminado
    if (_box.isNotEmpty) return _box.values.toList();
    
    // Sembrar con el catálogo local por defecto
    await _box.addAll(_defaultCatalog);
    return _box.values.toList();
  }

  /// Agrega una nueva planta al catálogo local.
  Future<void> addPlant(Plant plant) async {
    await _box.add(plant);
  }

  /// Elimina una planta del catálogo.
  Future<void> deletePlant(Plant plant) async {
    await plant.delete();
  }
}
