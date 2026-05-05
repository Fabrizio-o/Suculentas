class AppConstants {
  // Configuración del modelo IA
  static const String modelPath = 'assets/model/model.tflite';
  static const String labelsPath = 'assets/model/labels.txt';
  static const int inputSize = 224; // Tamaño de entrada del modelo
  static const double confidenceThreshold = 0.7; // 70% mínimo
  
  // Nombres de las 6 clases (DEBEN coincidir con labels.txt)
  static const List<String> classNames = [
    'Sanas',
    'Podredumbre de raíces',
    'Hongos foliares', 
    'Cochinilla algodonosa',
    'Pulgones',
    'Ácaros o araña roja'
  ];
  
  // Información detallada de cada enfermedad
  static Map<String, Map<String, dynamic>> diseaseInfo = {
    'Sanas': {
      'icon': '✅',
      'description': 'Tu suculenta está en perfecto estado de salud',
      'recommendations': [
        'Continúa con el cuidado actual',
        'Riega solo cuando el sustrato esté seco',
        'Proporciona luz solar indirecta adecuada'
      ],
      'treatment': 'No se requiere tratamiento',
      'severity': 'Ninguna'
    },
    'Podredumbre de raíces': {
      'icon': '🚨',
      'description': 'Enfermedad causada por exceso de agua que afecta las raíces',
      'symptoms': [
        'Hojas blandas y translúcidas',
        'Coloración amarillenta o marrón',
        'Base del tallo blanda'
      ],
      'recommendations': [
        'Suspende el riego inmediatamente',
        'Extrae la planta y corta raíces podridas',
        'Trasplanta a sustrato nuevo y con buen drenaje',
        'Aplica fungicida sistémico'
      ],
      'treatment': 'Cirugía de raíces y cambio de sustrato',
      'severity': 'Alta'
    },
    'Hongos foliares': {
      'icon': '🍄',
      'description': 'Infección por hongos que aparece como manchas en las hojas',
      'symptoms': [
        'Manchas circulares marrones o negras',
        'Polvo blanco o gris en superficie',
        'Hojas que se caen prematuramente'
      ],
      'recommendations': [
        'Aísla la planta para evitar contagio',
        'Retira hojas afectadas',
        'Aplica fungicida de cobre o azufre',
        'Reduce humedad ambiental'
      ],
      'treatment': 'Fungicida específico para suculentas',
      'severity': 'Media'
    },
    'Cochinilla algodonosa': {
      'icon': '🐛',
      'description': 'Plaga que forma masas algodonosas blancas en hojas y tallos',
      'symptoms': [
        'Masas blancas algodonosas',
        'Hojas pegajosas (melaza)',
        'Hongos negros (fumagina)',
        'Crecimiento atrofiado'
      ],
      'recommendations': [
        'Limpia manualmente con alcohol isopropílico',
        'Aplica jabón potásico o aceite de neem',
        'Para infestaciones graves, usa insecticida sistémico',
        'Revisa plantas cercanas'
      ],
      'treatment': 'Control mecánico + insecticida',
      'severity': 'Media-Alta'
    },
    'Pulgones': {
      'icon': '🦗',
      'description': 'Pequeños insectos que chupan la savia de brotes nuevos',
      'symptoms': [
        'Insectos verdes, negros o marrones visibles',
        'Brotes deformados o atrofiados',
        'Hojas rizadas o pegajosas',
        'Presencia de hormigas'
      ],
      'recommendations': [
        'Rocía con agua a presión',
        'Aplica jabón insecticida o aceite de neem',
        'Introduce depredadores naturales (mariquitas)',
        'Poda brotes muy afectados'
      ],
      'treatment': 'Control biológico o insecticida suave',
      'severity': 'Baja-Media'
    },
    'Ácaros o araña roja': {
      'icon': '🕷️',
      'description': 'Ácaros microscópicos que tejen finas telarañas',
      'symptoms': [
        'Punteaduras amarillas en hojas',
        'Finas telarañas en envés de hojas',
        'Hojas con aspecto polvoriento',
        'Crecimiento lento'
      ],
      'recommendations': [
        'Aumenta la humedad ambiental',
        'Rocía con agua frecuentemente',
        'Aplica acaricida específico',
        'Usa aceite de neem preventivo'
      ],
      'treatment': 'Acaricidas y aumento de humedad',
      'severity': 'Media'
    },
  };
} 