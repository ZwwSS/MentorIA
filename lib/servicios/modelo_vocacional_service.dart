import 'package:tflite_flutter/tflite_flutter.dart';

/// Servicio que usa el modelo TFLite para predecir las top 4 carreras a partir de las respuestas Holland.
class ModeloVocacionalService {
  static const List<String> _etiquetasIA = [
    "Administración de Empresas", "Antropología", "Arquitectura", "Arte", "Artes liberales",
    "Asesoramiento", "Biología", "Ciencia política", "Ciencias Generales", "Ciencias de la computación",
    "Ciencias económicas", "Comercio", "Comunicaciones", "Comunicación", "Contabilidad", "Derecho",
    "Diseño", "Diseño grafico", "Educación", "Enfermería", "Filosofía", "Finanzas", "Física",
    "Gestión Empresarial", "Gestión empresarial", "Historia", "Ingeniería", "Ingeniería Eléctrica",
    "Ingeniería civil", "Ingeniería informática", "Ingeniería mecánica", "Ingeniería química",
    "Justicia penal", "Kinesiología", "Literatura/Idiomas", "Marketing", "Matemáticas", "Medicina",
    "Música", "Periodismo", "Psicología", "Química", "Servicios humanos", "Sociología",
    "Tecnologías de la información", "Trabajo social"
  ];

  static const List<String> _fallbackCarreras = [
    "Ingeniería informática",
    "Diseño grafico",
    "Administración",
    "Psicología",
  ];

  /// Predice las 4 carreras más recomendadas. En fallo retorna una lista por defecto (no lanza).
  Future<List<String>> predecirTop4Carreras(Map<String, int> respuestasUsuario) async {
    try {
      final interpreter = await Interpreter.fromAsset('assets/modelo_vocacional.tflite');
      final List<double> input = [];
      const orden = ['R', 'I', 'A', 'S', 'E', 'C'];

      for (final letra in orden) {
        for (int i = 1; i <= 8; i++) {
          input.add((respuestasUsuario["$letra$i"] ?? 3).toDouble());
        }
      }

      final output = List.filled(1 * 46, 0.0).reshape([1, 46]);
      interpreter.run([input], output);

      final probabilidades = List<double>.from(output[0]);
      final indicesOrdenados = List.generate(probabilidades.length, (i) => i);
      indicesOrdenados.sort((a, b) => probabilidades[b].compareTo(probabilidades[a]));

      final top4 = indicesOrdenados.take(4).map((i) => _etiquetasIA[i]).toList();
      interpreter.close();
      return top4;
    } catch (_) {
      return List.from(_fallbackCarreras);
    }
  }
}
