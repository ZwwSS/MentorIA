import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fl_chart/fl_chart.dart';
import '../servicios/auth_service.dart';
import '../servicios/database_service.dart';
import '../servicios/modelo_vocacional_service.dart';
import 'rutas.dart';

class PantallaResultados extends StatefulWidget {
  final Map<String, int> respuestasUsuario;
  final Map<String, String>? contextoExtra;
  final String? analisisPreviamenteGenerado;
  final Map<String, String>? explicacionesCarrerasIA;

  const PantallaResultados({
    super.key,
    required this.respuestasUsuario,
    this.contextoExtra,
    this.analisisPreviamenteGenerado,
    this.explicacionesCarrerasIA,
  });

  @override
  State<PantallaResultados> createState() => _PantallaResultadosState();
}

class _PantallaResultadosState extends State<PantallaResultados> {
  bool _cargando = true;
  String _analisisIA = "";
  Map<String, int> _puntajesRiasec = {};
  List<MapEntry<String, int>> _top3Riasec = [];
  List<String> _top4CarrerasPredichas = [];

  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();
  final ModeloVocacionalService _modeloService = ModeloVocacionalService();

  final Map<String, Color> _coloresRiasec = {
    'R': Colors.redAccent, 'I': Colors.blueAccent, 'A': Colors.pinkAccent,
    'S': Colors.orangeAccent, 'E': Colors.purpleAccent, 'C': Colors.tealAccent,
  };

  final Map<String, String> _nombresCompletos = {
    'R': 'Realista', 'I': 'Investigador', 'A': 'Artístico',
    'S': 'Social', 'E': 'Emprendedor', 'C': 'Convencional'
  };

  @override
  void initState() {
    super.initState();
    _analisisIA = widget.analisisPreviamenteGenerado ?? "Hemos analizado tus talentos. ¡Mira tus resultados detallados abajo!";
    _procesarTodo();
  }

  Future<void> _procesarTodo() async {
    _calcularPuntajesRiasec();
    _top4CarrerasPredichas = await _modeloService.predecirTop4Carreras(widget.respuestasUsuario);

    final user = _authService.currentUser;
    if (user != null && widget.explicacionesCarrerasIA != null && widget.explicacionesCarrerasIA!.isNotEmpty) {
      try {
        await _dbService.guardarResultadoIA(
          uid: user.uid,
          carreraPrincipal: _top4CarrerasPredichas[0],
          top4Recommendaciones: _top4CarrerasPredichas,
          codigoHolland: _top3Riasec.map((e) => e.key).toList(),
          analisisIA: _analisisIA,
          explicacionesIA: widget.explicacionesCarrerasIA,
        );
      } catch (_) {
        // Silencioso en producción
      }
    }

    if (mounted) {
      setState(() => _cargando = false);
    }
  }

  void _calcularPuntajesRiasec() {
    _puntajesRiasec = {'R': 0, 'I': 0, 'A': 0, 'S': 0, 'E': 0, 'C': 0};
    widget.respuestasUsuario.forEach((key, value) {
      String letra = key.substring(0, 1);
      if (_puntajesRiasec.containsKey(letra)) {
        _puntajesRiasec[letra] = _puntajesRiasec[letra]! + value;
      }
    });
    var sortedEntries = _puntajesRiasec.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    _top3Riasec = sortedEntries.take(3).toList();
  }

  void _irAHome() {
    Rutas.irAHome(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _irAHome();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1F2937),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: _irAHome,
          ),
          title: const Text("Tus Resultados", style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: _cargando
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF22D3EE)))
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(height: 100, child: SvgPicture.asset('assets/delfin.svg')),
              const SizedBox(height: 20),

              _buildCard(child: Column(children: [
                const Text("✨ TU CÓDIGO", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _top3Riasec.map((e) => Text(
                        "${e.key} ",
                        style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: _coloresRiasec[e.key])
                    )).toList()
                ),
              ])),

              const SizedBox(height: 20),

              _buildCard(child: Column(children: [
                const Text("📊 Análisis RIASEC", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                WidgetRadarHolland(
                    puntajes: ['R', 'I', 'A', 'S', 'E', 'C'].map((l) => (_puntajesRiasec[l] ?? 0).toDouble()).toList(),
                    valorMaximo: 40
                ),
              ])),

              const SizedBox(height: 20),

              _buildCard(
                color: const Color(0xFF22D3EE).withValues(alpha: 0.05),
                borderColor: const Color(0xFF22D3EE).withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.auto_awesome, color: Color(0xFF22D3EE), size: 18),
                      SizedBox(width: 8),
                      Text("PERFIL INTEGRAL", style: TextStyle(color: Color(0xFF22D3EE), fontWeight: FontWeight.bold))
                    ]),
                    const SizedBox(height: 12),
                    Text(_analisisIA, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.auto_awesome_outlined, color: Color(0xFF22D3EE), size: 22),
                      SizedBox(width: 10),
                      Text("Tus porcentajes", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 20),
                    ..._puntajesRiasec.entries.map((entry) {
                      double porcentaje = (entry.value / 40).clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Icon(_getIconoPorLetra(entry.key), color: Colors.white70, size: 18),
                                  const SizedBox(width: 10),
                                  Text(_nombresCompletos[entry.key]!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                                ]),
                                Text("${(porcentaje * 100).toInt()}%", style: const TextStyle(color: Color(0xFF22D3EE), fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                  value: porcentaje,
                                  backgroundColor: Colors.white10,
                                  color: porcentaje >= 0.8 ? const Color(0xFF10B981) : const Color(0xFF22D3EE),
                                  minHeight: 10
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              const Align(alignment: Alignment.centerLeft, child: Text("🤖 Carreras recomendadas:", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
              const SizedBox(height: 15),

              // 🔥 AQUI ESTÁ EL CAMBIO: Reemplazamos el GridView por un Column
              Column(
                children: _top4CarrerasPredichas.map((carrera) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _cardCarreraDetallada(carrera),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () => Rutas.irAChatbot(context, _top4CarrerasPredichas, _top3Riasec.map((e) => e.key).toList()),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text("Preguntar al Asistente IA"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22D3EE),
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child, Color? color, Color? borderColor}) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: color ?? const Color(0xFF2D3748),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor ?? Colors.white10)
        ),
        child: child
    );
  }

  String _obtenerExplicacionParaCarrera(String carrera) {
    final mapa = widget.explicacionesCarrerasIA;
    if (mapa == null || mapa.isEmpty) {
      return "Analizando cómo esta carrera potencia tus talentos únicos según tu perfil Holland...";
    }
    final carreraLimpia = carrera.trim().toLowerCase();

    for (final e in mapa.entries) {
      if (e.key.trim().toLowerCase() == carreraLimpia) return e.value;
    }

    for (final e in mapa.entries) {
      final clave = e.key.trim().toLowerCase();
      if (clave.contains(carreraLimpia) || carreraLimpia.contains(clave)) return e.value;
    }
    return "Analizando cómo esta carrera potencia tus talentos únicos según tu perfil Holland...";
  }

  Widget _cardCarreraDetallada(String carrera) {
    final motivoIA = _obtenerExplicacionParaCarrera(carrera);

    return Container(
      padding: const EdgeInsets.all(20), // Un poco más de padding
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        // 🔥 IMPORTANTE: Alineamos al inicio (top) para que el ícono no se baje al crecer el texto
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_getIconoPorCarrera(carrera), size: 40, color: const Color(0xFF22D3EE)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // Eliminamos el mainAxisAlignment para que la columna no force alturas
              children: [
                Text(carrera, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                // 🔥 ELIMINAMOS EL EXPANDED Y EL SCROLLVIEW: El texto dicta la altura
                Text(
                  motivoIA,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13, // Un poco más grande para mejor lectura
                      height: 1.5,  // Mayor interlineado
                      fontStyle: FontStyle.italic
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconoPorCarrera(String c) {
    if (c.contains('Ingeniería')) return Icons.precision_manufacturing_outlined;
    if (c.contains('computación') || c.contains('informática')) return Icons.terminal_rounded;
    if (c.contains('Psicología')) return Icons.psychology_outlined;
    if (c.contains('Arte') || c.contains('Diseño')) return Icons.auto_fix_high_rounded;
    if (c.contains('Medicina') || c.contains('Enfermería')) return Icons.medical_services_outlined;
    return Icons.school_outlined;
  }

  IconData _getIconoPorLetra(String letra) {
    switch (letra) {
      case 'R': return Icons.build_outlined;
      case 'I': return Icons.science_outlined;
      case 'A': return Icons.palette_outlined;
      case 'S': return Icons.front_hand_outlined;
      case 'E': return Icons.work_outline;
      case 'C': return Icons.assignment_outlined;
      default: return Icons.star_border;
    }
  }
}

class WidgetRadarHolland extends StatelessWidget {
  final List<double> puntajes;
  final double valorMaximo;
  const WidgetRadarHolland({super.key, required this.puntajes, required this.valorMaximo});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
        aspectRatio: 1.3,
        child: RadarChart(
            RadarChartData(
              dataSets: [
                RadarDataSet(
                    dataEntries: puntajes.map((e) => RadarEntry(value: e)).toList(),
                    borderColor: const Color(0xFF22D3EE),
                    fillColor: const Color(0xFF22D3EE).withValues(alpha: 0.4),
                    borderWidth: 2,
                    entryRadius: 2
                )
              ],
              getTitle: (i, a) => RadarChartTitle(text: ['R', 'I', 'A', 'S', 'E', 'C'][i], angle: 0),
              titleTextStyle: const TextStyle(color: Colors.white70, fontSize: 12),
              tickCount: 4,
              gridBorderData: const BorderSide(color: Colors.white10),
              tickBorderData: const BorderSide(color: Colors.white10),
              ticksTextStyle: const TextStyle(color: Colors.transparent),
            )
        )
    );
  }
}