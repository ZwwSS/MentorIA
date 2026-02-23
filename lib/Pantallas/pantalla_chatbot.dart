import 'package:flutter/material.dart';
// 🔥 1. Cambiamos http y convert por cloud_functions
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PantallaChatbot extends StatefulWidget {
  final List<String> topCarreras;
  final List<String> codigoHolland;

  const PantallaChatbot({
    super.key,
    required this.topCarreras,
    required this.codigoHolland,
  });

  @override
  State<PantallaChatbot> createState() => _PantallaChatbotState();
}

class _PantallaChatbotState extends State<PantallaChatbot> {
  // 🛑 2. ¡ADIÓS API KEY! Ya no está expuesta en el código.

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _historialGPT = [];
  bool _cargando = false;

  final List<String> _sugerencias = [
    "¿Qué carreras van conmigo?",
    "¿Dónde puedo estudiar?",
    "¿Cuál es el sueldo promedio?",
    "Háblame de Ingeniería",
    "Consejos para elegir",
  ];

  @override
  void initState() {
    super.initState();
    _configurarPersonalidad();
  }

  void _configurarPersonalidad() {
    String promptSistema = """
    Actúa como un Orientador Vocacional experto y empático llamado "MentorIA".
    TU CONTEXTO ACTUAL:
    Estás hablando con un estudiante.
    Sus resultados son:
    - Código Holland: ${widget.codigoHolland.join('-')}
    - Carreras Recomendadas: ${widget.topCarreras.join(', ')}

    TUS REGLAS:
    1. Ayuda al estudiante a entender sus resultados.
    2. NO hables de temas fuera de lo educativo/profesional.
    3. Sé breve, motivador y usa emojis.
    """;

    _historialGPT.add({"role": "system", "content": promptSistema});
  }

  void _enviarSugerencia(String texto) {
    _textController.text = texto;
    _enviarMensaje();
  }

  Future<void> _enviarMensaje() async {
    if (_textController.text.trim().isEmpty) return;

    String pregunta = _textController.text.trim();

    setState(() {
      _historialGPT.add({"role": "user", "content": pregunta});
      _cargando = true;
      _textController.clear();
    });
    _scrollAbajo();

    try {
      // 🚀 3. Llamamos a nuestra nueva función en la nube
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('chatBotVocacional');

      // Le mandamos todo el historial para que la IA tenga memoria
      final response = await callable.call(<String, dynamic>{
        'mensajes': _historialGPT,
      });

      if (response.data['success'] == true) {
        String respuestaIA = response.data['resultado'];

        if (mounted) {
          setState(() {
            _historialGPT.add({"role": "assistant", "content": respuestaIA});
            _cargando = false;
          });
        }
      } else {
        throw Exception(response.data['error'] ?? 'Error desconocido');
      }
      _scrollAbajo();
    } catch (e) {
      if (mounted) {
        setState(() {
          _historialGPT.add({"role": "assistant", "content": "Error de conexión con el servidor. Intenta de nuevo."});
          _cargando = false;
        });
      }
    }
  }

  void _scrollAbajo() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mensajesVisibles = _historialGPT.where((m) => m['role'] != 'system').toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D3748),
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF22D3EE).withValues(alpha: 0.2),
              child: SvgPicture.asset('assets/delfin.svg', height: 24),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("MentorIA", style: TextStyle(color: Colors.white, fontSize: 16)),
                Text("Asistente Vocacional", style: TextStyle(color: Colors.greenAccent, fontSize: 10)),
              ],
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: mensajesVisibles.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.chat_bubble_outline, color: Colors.white24, size: 60),
                  const SizedBox(height: 16),
                  Text("¡Pregúntame sobre tus carreras! 👇",
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.4))),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: mensajesVisibles.length,
              itemBuilder: (context, index) {
                final msg = mensajesVisibles[index];
                return _burbujaMensaje(msg['content']!, msg['role'] == 'user');
              },
            ),
          ),

          if (_cargando)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text("MentorIA está pensando...", style: TextStyle(color: Colors.white54, fontSize: 12)),
            ),

          if (mensajesVisibles.isEmpty)
            Container(
              height: 50,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _sugerencias.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      backgroundColor: const Color(0xFF2D3748),
                      side: const BorderSide(color: Color(0xFF22D3EE), width: 0.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      label: Text(_sugerencias[index], style: const TextStyle(color: Colors.white, fontSize: 12)),
                      onPressed: () => _enviarSugerencia(_sugerencias[index]),
                    ),
                  );
                },
              ),
            ),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF2D3748),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Escribe aquí...",
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF1F2937),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    onSubmitted: (_) => _enviarMensaje(),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: const Color(0xFF22D3EE),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.black87),
                    onPressed: _enviarMensaje,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _burbujaMensaje(String texto, bool esUsuario) {
    return Align(
      alignment: esUsuario ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: esUsuario ? const Color(0xFF22D3EE) : const Color(0xFF374151),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: esUsuario ? const Radius.circular(16) : const Radius.circular(0),
            bottomRight: esUsuario ? const Radius.circular(0) : const Radius.circular(16),
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: esUsuario ? Colors.black87 : Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}