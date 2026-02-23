import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UltimoResultadoData {
  const UltimoResultadoData({
    required this.respuestas,
    required this.analisis,
    this.top4Carreras,
    this.explicaciones,
  });

  final Map<String, int> respuestas;
  final String analisis;
  final List<String>? top4Carreras;
  final Map<String, String>? explicaciones;
}

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==========================================
  // 💎 SECCIÓN DE PERMISOS (ADMIN Y PREMIUM)
  // ==========================================

  /// Stream para saber si el usuario tiene acceso (ya sea por pago o por ser Admin)
  /// Esto permite que tú como Admin entres libremente.
  Stream<Map<String, dynamic>> streamPermisos(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return {'esPremium': false, 'rol': 'usuario'};
      final data = doc.data();
      return {
        'esPremium': data?['esPremium'] ?? false,
        'rol': data?['rol'] ?? 'usuario',
      };
    });
  }

  /// Stream específico para el estado Premium (mantenido por compatibilidad)
  Stream<bool> streamEsPremium(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return false;
      final data = doc.data();
      return data?['esPremium'] ?? false;
    });
  }

  /// Stream específico para el Rol (Para detectar si eres 'admin')
  Stream<String> streamRol(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return 'usuario';
      final data = doc.data();
      return data?['rol'] ?? 'usuario';
    });
  }

  /// Activa el estado premium tras el pago (lo usa el botón manual)
  Future<void> marcarComoPremium() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _db.collection('users').doc(uid).set({
        'esPremium': true,
        'fecha_pago': FieldValue.serverTimestamp(),
        'monto_pagado': 10.0,
        'moneda': 'PEN'
      }, SetOptions(merge: true));
    }
  }

  // ===============================
  // STREAM NOMBRE USUARIO
  // ===============================
  Stream<String> streamNombreUsuario(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return 'Usuario';
      final data = doc.data();
      if (data == null) return 'Usuario';
      try {
        if (data.containsKey('datos_personales')) {
          final dp = data['datos_personales'] as Map<String, dynamic>?;
          return dp?['nombre_completo'] ?? 'Usuario';
        }
      } catch (_) {}
      return 'Usuario';
    });
  }

  // ===============================
  // STREAM TIENE RESULTADOS
  // ===============================
  Stream<bool> streamTieneResultados(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('test_results')
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty);
  }

  // ==========================================
  // RECUPERACIÓN Y GUARDADO DE RESULTADOS
  // ==========================================

  Future<UltimoResultadoData> getUltimoResultadoYAnalisis(String uid) async {
    final querySnapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('test_results')
        .orderBy('fecha', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw 'No se encontraron resultados previos.';
    }

    final datos = querySnapshot.docs.first.data();
    final respuestas = Map<String, int>.from(datos['respuestas_raw'] as Map);

    String analisis = 'Tu análisis previo no pudo ser recuperado.';
    List<String>? carrerasGuardadas;
    Map<String, String>? explicacionesGuardadas;

    final userDoc = await _db.collection('users').doc(uid).get();

    if (userDoc.exists) {
      final data = userDoc.data();
      if (data != null && data.containsKey('resultado_ia')) {
        final ra = data['resultado_ia'] as Map<String, dynamic>?;
        analisis = ra?['analisis_ia'] ?? analisis;

        if (ra?['top_4_recommendaciones'] != null) {
          carrerasGuardadas =
          List<String>.from(ra!['top_4_recommendaciones']);
        }

        if (ra?['explicaciones_ia'] != null) {
          explicacionesGuardadas =
          Map<String, String>.from(ra!['explicaciones_ia']);
        }
      }
    }

    return UltimoResultadoData(
      respuestas: respuestas,
      analisis: analisis,
      top4Carreras: carrerasGuardadas,
      explicaciones: explicacionesGuardadas,
    );
  }

  Future<void> guardarResultadosTest(
      String uid, Map<String, int> respuestas) async {
    final puntajes = <String, int>{
      'R': 0, 'I': 0, 'A': 0, 'S': 0, 'E': 0, 'C': 0
    };

    for (final e in respuestas.entries) {
      final letra = e.key.isNotEmpty ? e.key.substring(0, 1) : '';
      if (puntajes.containsKey(letra)) {
        puntajes[letra] = puntajes[letra]! + e.value;
      }
    }

    await _db.collection('users').doc(uid).collection('test_results').add({
      'fecha': DateTime.now().toIso8601String(),
      'respuestas_raw': respuestas,
      'puntajes_riasec': puntajes,
    });

    await _db.collection('users').doc(uid).set({
      'metadata': {'test_completado': true}
    }, SetOptions(merge: true));
  }

  Future<void> guardarResultadoIA({
    required String uid,
    required String carreraPrincipal,
    required List<String> top4Recommendaciones,
    required List<String> codigoHolland,
    required String analisisIA,
    Map<String, String>? explicacionesIA,
  }) async {
    final ref = _db.collection('users').doc(uid);

    final Map<String, dynamic> mapaResultado = {
      'carrera_principal': carreraPrincipal,
      'top_4_recommendaciones': top4Recommendaciones,
      'codigo_holland': codigoHolland,
      'analisis_ia': analisisIA,
      'fecha_analisis': DateTime.now().toIso8601String(),
      'explicaciones_ia': explicacionesIA ?? {},
    };

    await ref.set({'resultado_ia': mapaResultado},
        SetOptions(merge: true));
  }
}