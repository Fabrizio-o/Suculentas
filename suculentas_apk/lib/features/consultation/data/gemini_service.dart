import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Servicio para consultas a Google Gemini API (gratuita).
/// Genera respuestas inteligentes sobre el cuidado de suculentas.
class GeminiService {
  static const String _apiKey = 'AIzaSyDKGAjKOJ1J5Bl_jJbZbLxBJ0V79xqz28k';

  // Modelos a intentar en orden de prioridad
  final List<String> _models = [
    'gemini-2.5-flash', // Principal
    'gemini-1.5-flash', // Fallback estable
  ];

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
    validateStatus: (status) => true,
  ));

  /// Envía una pregunta sobre suculentas al modelo Gemini con reintentos y fallback.
  Future<String> askAboutPlants(String question) async {
    int retryCount = 0;
    const int maxRetriesPerModel = 2;

    for (String model in _models) {
      retryCount = 0;
      
      while (retryCount <= maxRetriesPerModel) {
        try {
          final baseUrl = 'https://generativelanguage.googleapis.com/v1/models/$model:generateContent';
          
          if (retryCount > 0) {
            debugPrint('🔄 Reintentando con $model (Intento $retryCount)...');
          }

          final response = await _dio.post(
            '$baseUrl?key=$_apiKey',
            data: {
              'contents': [
                {
                  'parts': [
                    {
                      'text':
                          'Eres un experto botánico especializado en suculentas y plantas. '
                          'Responde de forma clara, concisa y útil en español. '
                          'Si la pregunta no es sobre plantas, responde amablemente que solo puedes ayudar con temas de botánica. '
                          'Pregunta del usuario: $question',
                    }
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.7,
                'maxOutputTokens': 800,
              }
            },
          );

          final statusCode = response.statusCode ?? 0;

          // Éxito
          if (statusCode == 200) {
            final candidates = response.data['candidates'] as List?;
            if (candidates != null && candidates.isNotEmpty) {
              final content = candidates[0]['content'];
              final parts = content['parts'] as List?;
              if (parts != null && parts.isNotEmpty) {
                return parts[0]['text'] ?? 'No se recibió respuesta.';
              }
            }
            return 'La IA no generó una respuesta válida.';
          }

          // Errores de saturación o límite (429 o 503)
          if (statusCode == 429 || statusCode == 503) {
            if (retryCount < maxRetriesPerModel) {
              retryCount++;
              final waitSecs = retryCount * 3; // Backoff: 3s, 6s...
              await Future.delayed(Duration(seconds: waitSecs));
              continue; 
            } else {
              debugPrint('⚠️ Agotados reintentos para $model. Probando siguiente modelo...');
              break; // Sale del while para el siguiente modelo en el for
            }
          }

          // API key inválida o no autorizado (Errores fatales 4xx)
          if (statusCode >= 400 && statusCode < 500 && statusCode != 429) {
            final errorMsg = response.data?['error']?['message'] ?? 'Error de cliente';
            return '⚠️ Error ($statusCode): $errorMsg';
          }

          // Otros fallos del servidor (5xx) -> Saltamos a fallback
          break;

        } on DioException catch (e) {
          debugPrint('DioException ($model): $e');
          if (retryCount < maxRetriesPerModel) {
            retryCount++;
            await Future.delayed(const Duration(seconds: 2));
            continue;
          }
          break;
        } catch (e) {
          debugPrint('Error inesperado ($model): $e');
          break;
        }
      }
    }

    return '❌ El servicio IA está saturado o fuera de línea (Error 503). \n\n'
        'Por favor, intenta de nuevo en unos minutos.';
  }
}
