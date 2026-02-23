import 'package:flutter/material.dart';
// 🔥 Asegúrate de que el import coincida con tu archivo
import '../widgets/delfin_animado_test.dart';
import '../servicios/auth_service.dart';
import '../servicios/database_service.dart';
import 'rutas.dart';

class PantallaTest extends StatefulWidget {
  const PantallaTest({super.key});

  @override
  State<PantallaTest> createState() => _PantallaTestState();
}

class _PantallaTestState extends State<PantallaTest> {
  // 🔥 CORRECCIÓN 1: El tipo de la llave ahora es DelfinTestState
  final GlobalKey<DelfinTestState> _delfinKey = GlobalKey<DelfinTestState>();

  final Map<String, int> _respuestas = {};
  int _preguntaActual = 0;
  bool _isLoading = false;
  int? _opcionSeleccionadaTemporal;

  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();

  // ... (Lista de preguntas se mantiene igual)
  final List<Map<String, dynamic>> _preguntas = [
    {'code': 'R1', 'texto': 'Probar la calidad de piezas antes de enviarlas'},
    {'code': 'R2', 'texto': 'Colocar ladrillos o baldosas'},
    {'code': 'R3', 'texto': 'Trabajar en una plataforma petrolífera'},
    {'code': 'R4', 'texto': 'Ensamblar partes electrónicas'},
    {'code': 'R5', 'texto': 'Operar una máquina rectificadora en una fábrica'},
    {'code': 'R6', 'texto': 'Arreglar un grifo roto'},
    {'code': 'R7', 'texto': 'Ensamblar productos en una fábrica'},
    {'code': 'R8', 'texto': 'Instalar pisos en casas'},

    {'code': 'I1', 'texto': 'Estudiar la estructura del cuerpo humano'},
    {'code': 'I2', 'texto': 'Estudiar el comportamiento animal'},
    {'code': 'I3', 'texto': 'Investigar sobre plantas o animales'},
    {'code': 'I4', 'texto': 'Desarrollar un nuevo tratamiento médico'},
    {'code': 'I5', 'texto': 'Conducir investigación biológica'},
    {'code': 'I6', 'texto': 'Estudiar ballenas y vida marina'},
    {'code': 'I7', 'texto': 'Trabajar en un laboratorio de biología'},
    {'code': 'I8', 'texto': 'Hacer un mapa del fondo del océano'},

    {'code': 'A1', 'texto': 'Dirigir un coro musical'},
    {'code': 'A2', 'texto': 'Dirigir una obra de teatro'},
    {'code': 'A3', 'texto': 'Diseñar arte para revistas'},
    {'code': 'A4', 'texto': 'Escribir una canción'},
    {'code': 'A5', 'texto': 'Escribir libros o guiones'},
    {'code': 'A6', 'texto': 'Tocar un instrumento musical'},
    {'code': 'A7', 'texto': 'Actuar en escenas de riesgo para películas'},
    {'code': 'A8', 'texto': 'Diseñar escenografías para teatro'},

    {'code': 'S1', 'texto': 'Dar orientación vocacional a personas'},
    {'code': 'S2', 'texto': 'Hacer voluntariado en una ONG'},
    {'code': 'S3', 'texto': 'Ayudar a personas con problemas de adicción'},
    {'code': 'S4', 'texto': 'Enseñar una rutina de ejercicios'},
    {'code': 'S5', 'texto': 'Ayudar a personas con problemas familiares'},
    {'code': 'S6', 'texto': 'Supervisar niños en un campamento'},
    {'code': 'S7', 'texto': 'Enseñar a leer a niños o adultos'},
    {'code': 'S8', 'texto': 'Ayudar a ancianos con sus actividades diarias'},

    {'code': 'E1', 'texto': 'Vender franquicias de restaurantes'},
    {'code': 'E2', 'texto': 'Vender mercancía en una tienda'},
    {'code': 'E3', 'texto': 'Administrar las operaciones de un hotel'},
    {'code': 'E4', 'texto': 'Operar un salón de belleza'},
    {'code': 'E5', 'texto': 'Dirigir un departamento en una gran empresa'},
    {'code': 'E6', 'texto': 'Gerenciar una tienda de ropa'},
    {'code': 'E7', 'texto': 'Vender casas (Bienes raíces)'},
    {'code': 'E8', 'texto': 'Dirigir una juguetería'},

    {'code': 'C1', 'texto': 'Generar nóminas mensuales'},
    {'code': 'C2', 'texto': 'Inventariar suministros con un escáner'},
    {'code': 'C3', 'texto': 'Usar software para facturar a clientes'},
    {'code': 'C4', 'texto': 'Mantener registros de empleados'},
    {'code': 'C5', 'texto': 'Calcular y registrar datos estadísticos'},
    {'code': 'C6', 'texto': 'Operar una calculadora para contabilidad'},
    {'code': 'C7', 'texto': 'Manejar transacciones bancarias'},
    {'code': 'C8', 'texto': 'Llevar registros de envíos y recepciones'},
  ];

  Future<void> _guardarResultados() async {
    setState(() => _isLoading = true);
    final user = _authService.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      await _dbService.guardarResultadosTest(user.uid, _respuestas);
      if (mounted) {
        Rutas.irARondaExtra(context, _respuestas);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _siguientePregunta(int valor) {
    if (_opcionSeleccionadaTemporal != null) return;

    setState(() {
      _opcionSeleccionadaTemporal = valor;
    });

    // 🔥 Llamamos al método del nuevo DelfinTest
    _delfinKey.currentState?.dispararConfeti();

    String codigo = _preguntas[_preguntaActual]['code'];
    _respuestas[codigo] = valor;

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;

      if (_preguntaActual < _preguntas.length - 1) {
        setState(() {
          _preguntaActual++;
          _opcionSeleccionadaTemporal = null;
        });
      } else {
        _guardarResultados();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pregunta = _preguntas[_preguntaActual];
    double progreso = (_preguntaActual + 1) / _preguntas.length;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Pregunta ${_preguntaActual + 1} de ${_preguntas.length}",
                      style: const TextStyle(color: Colors.grey)),
                  Text("${(progreso * 100).toInt()}%",
                      style: const TextStyle(color: Color(0xFF22D3EE), fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progreso,
                backgroundColor: const Color(0xFF374151),
                color: const Color(0xFF22D3EE),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),

              const SizedBox(height: 15),

              // --- MASCOTA ---
              Center(
                // 🔥 CORRECCIÓN 2: Ahora usamos DelfinTest
                child: DelfinTest(
                  key: _delfinKey,
                  height: 110,
                  width: 110,
                ),
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3748).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  children: [
                    const Text("¿Cuánto te gustaría...",
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text(
                      pregunta['texto'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF22D3EE),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (_isLoading)
                const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFF22D3EE))))
              else
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: _opcionLikertVertical(5, "🤩", "Me encanta")),
                      const SizedBox(height: 8),
                      Expanded(child: _opcionLikertVertical(4, "🙂", "Bastante")),
                      const SizedBox(height: 8),
                      Expanded(child: _opcionLikertVertical(3, "😐", "Neutral")),
                      const SizedBox(height: 8),
                      Expanded(child: _opcionLikertVertical(2, "🙁", "Poco")),
                      const SizedBox(height: 8),
                      Expanded(child: _opcionLikertVertical(1, "😫", "Para nada")),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opcionLikertVertical(int valor, String emoji, String titulo) {
    bool isSelected = _opcionSeleccionadaTemporal == valor;

    return GestureDetector(
      onTap: () => _siguientePregunta(valor),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF2D3748),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF22D3EE) : Colors.white.withValues(alpha: 0.05),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: const Color(0xFF22D3EE).withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF22D3EE) : Colors.grey,
                  width: 2,
                ),
                color: isSelected ? const Color(0xFF22D3EE) : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.black)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}