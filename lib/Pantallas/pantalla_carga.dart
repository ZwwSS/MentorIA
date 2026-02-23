import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🔥 Necesario para el nombre
import '../servicios/ia_service.dart';
import '../servicios/modelo_vocacional_service.dart';
import '../servicios/database_service.dart';
import 'rutas.dart';

class PantallaCarga extends StatefulWidget {
  final Map<String, int> respuestasUsuario;
  final Map<String, String> contextoExtra;

  const PantallaCarga({
    super.key,
    this.respuestasUsuario = const {},
    this.contextoExtra = const {}
  });

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  final IaService _iaService = IaService();
  final ModeloVocacionalService _modeloService = ModeloVocacionalService();
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _prepararYAnalizar();
  }

  Future<void> _prepararYAnalizar() async {
    Map<String, int> respuestas = widget.respuestasUsuario;
    Map<String, String> contexto = widget.contextoExtra;

    if (respuestas.isEmpty) {
      try {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid == null) throw 'Usuario no autenticado';
        final dataRecuperada = await _dbService.getUltimoResultadoYAnalisis(uid);
        respuestas = dataRecuperada.respuestas;
      } catch (e) {
        debugPrint("❌ Error recuperando datos: $e");
        if (mounted) Rutas.irAHome(context);
        return;
      }
    }
    _ejecutarAnalisisIA(respuestas, contexto);
  }

  Future<void> _ejecutarAnalisisIA(Map<String, int> respuestas, Map<String, String> contexto) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? "";

      // 1. 🔥 BUSCAR EL NOMBRE REAL EN FIRESTORE
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final nombreReal = userDoc.data()?['datos_personales']?['nombre_completo'] ?? "Estudiante";

      // 2. Predicción de carreras
      List<String> carrerasPredichas = await _modeloService.predecirTop4Carreras(respuestas);

      // 3. Llamada a la IA pasando el nombreReal
      final resultados = await Future.wait([
        _iaService.obtenerAnalisisVocacional(
          respuestas,
          contexto,
          carrerasPredichas,
          nombreReal, // 🔥 PASAMOS EL NOMBRE AQUÍ
        ),
        Future.delayed(const Duration(seconds: 3)),
      ]);

      final analisis = resultados[0] as AnalisisVocacionalResult;

      if (mounted) {
        Rutas.irAResultados(
          context: context,
          respuestasUsuario: respuestas,
          analisisPreviamenteGenerado: analisis.perfilGeneral,
          contextoExtra: contexto,
          explicacionesCarrerasIA: analisis.explicaciones,
        );
      }
    } catch (e) {
      debugPrint("❌ Error en análisis IA: $e");
      if (mounted) Rutas.irAHome(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(seconds: 2),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, -20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: SizedBox(
                height: 180,
                width: 180,
                child: SvgPicture.asset('assets/delfin.svg', fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "Analizando tu futuro...",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 60),
            const CircularProgressIndicator(color: Color(0xFF22D3EE)),
          ],
        ),
      ),
    );
  }
}