import 'dart:convert';
// 🔥 1. Único cambio de importación: quitamos http y ponemos cloud_functions
import 'package:cloud_functions/cloud_functions.dart';

/// Limpia el contenido de la IA para extraer solo el JSON (quita bloques ```json, tildes, etc.).
String _extraerJsonLimpio(String raw) {
  String s = raw.trim();
  // Quitar bloques de código markdown
  const markers = ['```json', '```JSON', '```'];
  for (final m in markers) {
    if (s.contains(m)) {
      final parts = s.split(m);
      if (parts.length >= 2) {
        s = parts[1].split('```').first.trim();
        break;
      }
    }
  }
  // Si aún hay texto antes del primer {, recortar
  final start = s.indexOf('{');
  final end = s.lastIndexOf('}');
  if (start != -1 && end != -1 && end > start) {
    s = s.substring(start, end + 1);
  }
  return s.trim();
}

class AnalisisVocacionalResult {
  const AnalisisVocacionalResult({
    required this.perfilGeneral,
    required this.explicaciones,
  });
  final String perfilGeneral;
  final Map<String, String> explicaciones;
}

class IaService {
  // 🛑 2. Aquí quitamos _apiKey y _url. Ya no hacen falta.

  Future<AnalisisVocacionalResult> obtenerAnalisisVocacional(
      Map<String, int> respuestasUsuario,
      Map<String, String> contextoExtra,
      List<String> carrerasPredichas,
      String nombreReal,
      ) async {

    final puntajesRiasec = <String, int>{'R': 0, 'I': 0, 'A': 0, 'S': 0, 'E': 0, 'C': 0};
    for (final e in respuestasUsuario.entries) {
      final letra = e.key.isNotEmpty ? e.key.substring(0, 1) : '';
      if (puntajesRiasec.containsKey(letra)) {
        puntajesRiasec[letra] = puntajesRiasec[letra]! + e.value;
      }
    }

    final nombre = nombreReal;
    final mood = contextoExtra['mood'] ?? 'neutral';
    final motivacion = contextoExtra['motivacion'] ?? 'crecimiento';
    final listaCarreras = carrerasPredichas.join(", ");

    final prompt = """
    Actúa como "MentorIA", un orientador vocacional joven, empático, muy inspirador y súper cercano. Estás hablando directamente con un adolescente/joven llamado $nombre.
    Resultados RIASEC: $puntajesRiasec.
    Estado emocional actual: $mood.
    Motivación principal: $motivacion.
    
    CARRERAS A ANALIZAR: $listaCarreras.

    INSTRUCCIONES OBLIGATORIAS:
    1. 'perfil_general': Escribe 3 párrafos EXTENSOS pero con un tono dinámico, motivador y fácil de leer (usa un par de emojis, pero sin exagerar). 
       - Párrafo 1: Descifra su personalidad según sus puntajes más altos. Hazle sentir que su combinación de talentos es su "súper poder" único.
       - Párrafo 2: Conecta genuinamente con cómo se siente hoy ($mood) y lo que lo mueve ($motivacion). Valida sus emociones y muéstrale cómo usarlas a su favor.
       - Párrafo 3: Un consejo de vida y carrera brutalmente honesto, inspirador y directo para que se anime a "comerse el mundo".
    
    2. 'explicaciones': Para CADA carrera en ($listaCarreras), escribe una reseña de por qué "la rompería" en esa área (mínimo 50 palabras por carrera).
       - Háblale de tú a tú. Ej: "Con esa creatividad brutal que tienes, aquí podrías..." o "Tu lado lógico encaja perfecto porque...".
       - REGLA DE CONTRASTE: Si hay dos carreras parecidas, explícale la "vibra" o el enfoque distinto de cada una para que entienda la diferencia. ¡Prohibido sonar repetitivo!

    RESPONDE ESTRICTAMENTE EN JSON:
    {
      "perfil_general": "...",
      "explicaciones": {
        "${carrerasPredichas[0]}": "...",
        "${carrerasPredichas[1]}": "...",
        "${carrerasPredichas[2]}": "...",
        "${carrerasPredichas[3]}": "..."
      }
    }
    """;

    try {
      // 🚀 3. REEMPLAZO EXACTO: Cambiamos http.post por tu función en la nube
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('obtenerAnalisisVocacional');
      final response = await callable.call(<String, dynamic>{
        'prompt': prompt,
      });

      if (response.data['success'] == true) {
        // Sacamos el contenido que nos devuelve la función de Firebase
        final String? content = response.data['resultado'] as String?;

        if (content == null || content.isEmpty) return _fallback();

        final jsonLimpio = _extraerJsonLimpio(content);
        if (jsonLimpio.isEmpty) return _fallback();

        try {
          // Tu lógica de lectura de JSON se queda 100% igual
          final data = jsonDecode(jsonLimpio) as Map<String, dynamic>;
          final perfil = data['perfil_general'] is String
              ? data['perfil_general'] as String
              : 'Análisis generado.';
          final explicacionesRaw = data['explicaciones'];
          final explicaciones = explicacionesRaw is Map
              ? Map<String, String>.from(
              Map.from(explicacionesRaw).map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')))
              : <String, String>{};
          return AnalisisVocacionalResult(
            perfilGeneral: perfil,
            explicaciones: explicaciones,
          );
        } catch (_) {
          return _fallback();
        }
      }
    } catch (_) {
      // Error de red o timeout manejado silenciosamente (igual que antes)
    }
    return _fallback();
  }

  static AnalisisVocacionalResult _fallback() {
    return const AnalisisVocacionalResult(
      perfilGeneral: "Tu perfil integral está listo para ser explorado.",
      explicaciones: {},
    );
  }
}