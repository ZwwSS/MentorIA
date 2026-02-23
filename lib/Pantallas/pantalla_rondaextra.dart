import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'rutas.dart';

class PantallaRondaExtra extends StatelessWidget {
  final Map<String, int> respuestasHolland;

  const PantallaRondaExtra({super.key, required this.respuestasHolland});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 150, child: SvgPicture.asset('assets/delfin.svg')),
            const SizedBox(height: 30),
            const Text(
              "¡Test de Holland completado! 🏁",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            const Text(
              "Para que tu análisis sea 100% único, necesitamos una última Ronda Extra de 3 preguntas rápidas.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Rutas.irAPreguntasExtra(context, respuestasHolland);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22D3EE),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("Empezar Ronda Extra", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
