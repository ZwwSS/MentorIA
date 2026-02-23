// 🔥 1. Cambiamos HTTP por Cloud Functions
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // 🛑 2. ADIÓS AL TOKEN QUEMADO Y A LA URL: Tu app ya no sabe cuáles son.

  /// Busca un DNI en la API de Migo a través de nuestra bóveda en Firebase.
  /// Retorna el nombre si lo encuentra, o lanza un error si falla.
  Future<String> buscarNombrePorDNI(String dni) async {
    try {
      // 🚀 3. Llamamos al "intermediario seguro" que creamos en tu index.js
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('consultarDni');

      // Le mandamos únicamente el número de DNI
      final response = await callable.call(<String, dynamic>{
        'dni': dni,
      });

      final respuestaNube = response.data;

      // 4. Verificamos si la nube nos devolvió éxito
      if (respuestaNube['success'] == true) {
        // Migo devuelve los datos reales dentro de un objeto extra
        final datosMigo = respuestaNube['data'];

        if (datosMigo != null && datosMigo['success'] == true) {
          return datosMigo['nombre'] ?? '';
        } else {
          throw 'DNI no encontrado o no válido en RENIEC';
        }
      } else {
        throw respuestaNube['error'] ?? 'Error en el servidor de consultas';
      }

    } catch (e) {
      debugPrint("🚨 ERROR REAL DE FIREBASE: $e");
      if (e is String) rethrow; // Si es un error nuestro, lo lanzamos tal cual
      throw 'Error de conexión con la nube. Revisa tu internet.';
    }
  }
}