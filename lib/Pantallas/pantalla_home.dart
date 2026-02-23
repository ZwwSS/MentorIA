import 'package:flutter/material.dart';
// 🔥 Importamos tu archivo con el nombre exacto
import '../widgets/delfin_animado_home.dart';
import '../servicios/auth_service.dart';
import '../servicios/database_service.dart';
import 'rutas.dart';

class PantallaHome extends StatefulWidget {
  const PantallaHome({super.key});

  @override
  State<PantallaHome> createState() => _PantallaHomeState();
}

class _PantallaHomeState extends State<PantallaHome> {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();

  Future<void> _verResultadosAnteriores() async {
    final user = _authService.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF22D3EE)),
      ),
    );

    try {
      final data = await _dbService.getUltimoResultadoYAnalisis(user.uid);

      // ✅ SOLUCIÓN ASYNC GAP: Verificamos si la pantalla sigue activa
      if (!mounted) return;

      // Cerramos el diálogo de carga de forma segura
      Navigator.of(context).pop();

      Rutas.irAResultados(
        context: context,
        respuestasUsuario: data.respuestas,
        analisisPreviamenteGenerado: data.analisis,
        contextoExtra: const {},
        explicacionesCarrerasIA: data.explicaciones,
      );
    } catch (e) {
      // ✅ SOLUCIÓN ASYNC GAP
      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e is String ? e : "Error: $e"))
      );
    }
  }

  void _confirmarCerrarSesion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D3748),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("¿Cerrar Sesión?", style: TextStyle(color: Colors.white)),
        content: const Text("¿Seguro que quieres salir de tu cuenta?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Cierra el diálogo
              await _authService.signOut();

              // ✅ SOLUCIÓN ASYNC GAP
              if (!mounted) return;
              Rutas.irALoginLimpiandoStack(context);
            },
            child: const Text("Salir", style: TextStyle(color: Color(0xFF22D3EE), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 28),
              tooltip: 'Cerrar Sesión',
              onPressed: _confirmarCerrarSesion,
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (user != null)
                StreamBuilder<String>(
                  stream: _dbService.streamNombreUsuario(user.uid),
                  builder: (context, snapshot) {
                    String nombreMostrar = snapshot.connectionState == ConnectionState.waiting
                        ? "Cargando..."
                        : (snapshot.hasData && snapshot.data != null ? snapshot.data! : "Usuario");

                    if (nombreMostrar != "Cargando..." && nombreMostrar != "Usuario" && nombreMostrar.isEmpty) {
                      nombreMostrar = user.email?.split('@')[0] ?? "Estudiante";
                    }

                    String nombreBonito = nombreMostrar.toLowerCase().split(' ').map((word) {
                      if (word.isEmpty) return '';
                      return word[0].toUpperCase() + word.substring(1);
                    }).join(' ');

                    return Column(
                      children: [
                        const Text("Hola 👋", style: TextStyle(fontSize: 22, color: Colors.white)),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              nombreBonito,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text("¡Vamos a descubrir tu vocación!", style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ],
                    );
                  },
                ),

              const Spacer(),

              // 🔥 MentorIA Home: Interactiva con emojis
              Expanded(
                flex: 3,
                child: DelfinHome(width: 180, height: 180),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  // ✅ CORRECCIÓN withValues: Nueva forma de manejar opacidad
                    color: const Color(0xFF2D3748).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10)
                ),
                child: const Text(
                  "Responde con sinceridad. No hay respuestas incorrectas, solo quiero conocerte mejor 🌟",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.5),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: () => Rutas.irATest(context),
                icon: const Icon(Icons.play_circle_fill),
                label: const Text("Empezar test Holland"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22D3EE),
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 5,
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              if (user != null)
                StreamBuilder<bool>(
                  stream: _dbService.streamTieneResultados(user.uid),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || !snapshot.data!) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 15.0),
                        child: Text("⏱️ Aproximadamente 5 minutos", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 15.0),
                      child: OutlinedButton.icon(
                        onPressed: _verResultadosAnteriores,
                        icon: const Icon(Icons.bar_chart, color: Colors.white70),
                        label: const Text("Ver mis Resultados Anteriores"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          minimumSize: const Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}