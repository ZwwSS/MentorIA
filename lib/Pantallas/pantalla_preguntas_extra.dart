import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importante para la consulta
import 'package:firebase_auth/firebase_auth.dart';    // Importante para el UID
import 'rutas.dart';

class PantallaPreguntasExtra extends StatefulWidget {
  final Map<String, int> respuestasHolland;
  const PantallaPreguntasExtra({super.key, required this.respuestasHolland});

  @override
  State<PantallaPreguntasExtra> createState() => _PantallaPreguntasExtraState();
}

class _PantallaPreguntasExtraState extends State<PantallaPreguntasExtra> {
  int paso = 0;
  Map<String, String> contextoExtra = {};
  bool _verificando = false; // Para evitar doble clic

  final List<Map<String, dynamic>> preguntas = [
    {
      "titulo": "🎯 ¿En qué 'mood' andas?",
      "opciones": ["Explorando opciones", "Debo decidir este año", "Postulo pronto"]
    },
    {
      "titulo": "💭 ¿Qué te importa más?",
      "opciones": ["Estabilidad económica", "Pasión total", "Apoyo familiar", "Chamba rápida"]
    },
    {
      "titulo": "🏢 ¿Tu entorno ideal?",
      "opciones": ["Oficina/Tranquilo", "Campo/Viajes", "Equipo/Gente", "Ser mi jefe"]
    }
  ];

  // 🔥 NUEVA FUNCIÓN CON FILTRO DE ACCESO
  Future<void> _gestionarFinalizacion(String valor) async {
    if (_verificando) return;

    String clave = "";
    if (paso == 0) clave = "mood";
    if (paso == 1) clave = "motivacion";
    if (paso == 2) clave = "entorno";

    contextoExtra[clave] = valor;

    if (paso < 2) {
      setState(() => paso++);
    } else {
      // INICIO DEL FILTRO
      setState(() => _verificando = true);

      try {
        final uid = FirebaseAuth.instance.currentUser?.uid ?? "";

        // Consultamos los permisos del usuario
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = userDoc.data();

        final String rol = data?['rol'] ?? 'usuario';
        final bool esPremium = data?['esPremium'] ?? false;

        if (mounted) {
          if (rol == 'admin' || esPremium == true) {
            // ✅ VIP: Salta el cobro
            Rutas.irACarga(context, widget.respuestasHolland, contextoExtra);
          } else {
            // ❌ USUARIO COMÚN: Debe pagar
            Rutas.irAPago(context, widget.respuestasHolland, contextoExtra);
          }
        }
      } catch (e) {
        // Si hay error, por seguridad lo mandamos a pago para no romper el flujo
        if (mounted) Rutas.irAPago(context, widget.respuestasHolland, contextoExtra);
      } finally {
        if (mounted) setState(() => _verificando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pregunta = preguntas[paso];

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (paso + 1) / 3,
              backgroundColor: Colors.white10,
              color: const Color(0xFF22D3EE),
            ),
            const SizedBox(height: 30),
            if (_verificando)
              const Center(child: CircularProgressIndicator(color: Color(0xFF22D3EE)))
            else
              Text(
                  pregunta["titulo"],
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
              ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView(
                children: pregunta["opciones"].map<Widget>((opt) =>
                    GestureDetector(
                      onTap: () => _gestionarFinalizacion(opt), // 👈 Llamamos a la nueva función
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D3748),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(opt, style: const TextStyle(color: Colors.white, fontSize: 16)),
                            const Icon(Icons.check_circle_outline, color: Color(0xFF22D3EE)),
                          ],
                        ),
                      ),
                    )
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}