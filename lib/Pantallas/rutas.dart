import 'package:flutter/material.dart';
import 'pantalla_bienvenida.dart';
import 'pantalla_personaldata.dart';
import 'pantalla_login.dart';
import 'pantalla_home.dart';
import 'pantalla_registro.dart';
import 'pantalla_test.dart';
import 'pantalla_resultados.dart';
import 'pantalla_rondaextra.dart';
import 'pantalla_preguntas_extra.dart';
import 'pantalla_carga.dart';
import 'pantalla_chatbot.dart';
import 'pantalla_cobro.dart';

class Rutas {
  // 🔥 NUEVO: Mapa de rutas para Deep Links y navegación por nombre
  static Map<String, WidgetBuilder> obtenerRutas() {
    return {
      '/': (context) => const PantallaBienvenida(),
      '/login': (context) => const PantallaLogin(),
      '/home': (context) => const PantallaHome(),
      // Nota: '/carga' y '/pago' usualmente necesitan argumentos.
      // El Deep Link lo mandará aquí y la pantalla de carga
      // debe estar lista para jalar los datos de Firestore si faltan los argumentos.
      '/carga': (context) => const PantallaCarga(respuestasUsuario: {}, contextoExtra: {}),
      '/pago': (context) => const PantallaCobro(respuestasUsuario: {}, contextoExtra: {}),
    };
  }

  // --- NAVEGACIÓN DE INICIO Y AUTH ---
  static void irABienvenidaLimpiandoStack(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PantallaBienvenida()),
          (route) => false,
    );
  }

  static void volver(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  static void irALogin(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const PantallaLogin()));
  }

  static void irALoginLimpiandoStack(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PantallaLogin()),
          (route) => false,
    );
  }

  static void irARegistro(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const PantallaPersonalData()));
  }

  static void irARegistroConDatos({
    required BuildContext context,
    required String nombre,
    required String dni,
    required String fecha,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaRegistro(
          nombre: nombre,
          dni: dni,
          fechaNacimiento: fecha,
        ),
      ),
    );
  }

  // --- NAVEGACIÓN HOME Y TEST ---
  static void irAHome(BuildContext context) {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PantallaHome()));
  }

  static void irAHomeLimpiandoStack(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PantallaHome()),
          (route) => false,
    );
  }

  static void irATest(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const PantallaTest()));
  }

  // --- FLUJO DE COBRO (MERCADO PAGO) ---
  static void irAPago(BuildContext context, Map<String, int> respuestas, Map<String, String> contexto) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaCobro(
          respuestasUsuario: respuestas,
          contextoExtra: contexto,
        ),
      ),
    );
  }

  // --- FLUJO DE RESULTADOS E IA ---
  static void irARondaExtra(BuildContext context, Map<String, int> respuestasHolland) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaRondaExtra(respuestasHolland: respuestasHolland),
      ),
    );
  }

  static void irAPreguntasExtra(BuildContext context, Map<String, int> respuestasHolland) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaPreguntasExtra(respuestasHolland: respuestasHolland),
      ),
    );
  }

  static void irACarga(BuildContext context, Map<String, int> respuestasUsuario, Map<String, String> contextoExtra) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaCarga(
          respuestasUsuario: respuestasUsuario,
          contextoExtra: contextoExtra,
        ),
      ),
    );
  }

  static void irAResultados({
    required BuildContext context,
    required Map<String, int> respuestasUsuario,
    required String analisisPreviamenteGenerado,
    Map<String, String>? contextoExtra,
    Map<String, String>? explicacionesCarrerasIA,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaResultados(
          respuestasUsuario: respuestasUsuario,
          analisisPreviamenteGenerado: analisisPreviamenteGenerado,
          contextoExtra: contextoExtra ?? const {},
          explicacionesCarrerasIA: explicacionesCarrerasIA,
        ),
      ),
    );
  }

  static void irAChatbot(BuildContext context, List<String> topCarreras, List<String> codigoHolland) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaChatbot(
          topCarreras: topCarreras,
          codigoHolland: codigoHolland,
        ),
      ),
    );
  }
}