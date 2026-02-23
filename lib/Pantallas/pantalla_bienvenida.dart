import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'rutas.dart'; // 👈 Asegúrate de que la ruta sea correcta según dónde creaste el archivo

class PantallaBienvenida extends StatelessWidget {
  const PantallaBienvenida({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937), // Fondo oscuro
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // 1. MASCOTA (Delfín)
              SizedBox(
                height: size.height * 0.25,
                child: SvgPicture.asset(
                  'assets/delfin.svg',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 30),

              // 2. TÍTULO "MentorIA"
              const Text(
                "MentorIA",
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF22D3EE),
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(height: 10),

              // 3. SUBTÍTULO
              const Text(
                "Descubre tu vocación. Construye tu futuro.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),

              const Spacer(),

              // 4. BOTONES

              // --- BOTÓN 1: EMPIEZA AHORA
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => Rutas.irARegistro(context), // 👈 Navegación limpia
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007AFF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                    shadowColor: const Color(0xFF007AFF).withValues(alpha: 0.5),
                  ),
                  child: const Text(
                    'EMPIEZA AHORA',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // --- BOTÓN 2: YA TENGO UNA CUENTA
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () => Rutas.irALogin(context), // 👈 Navegación limpia
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF22D3EE),
                    side: const BorderSide(color: Color(0xFF22D3EE), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'YA TENGO UNA CUENTA',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}