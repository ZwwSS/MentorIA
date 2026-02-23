import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../servicios/api_service.dart'; // Tu nuevo servicio
import 'rutas.dart'; // Tu gestor de navegación

class PantallaPersonalData extends StatefulWidget {
  const PantallaPersonalData({super.key});

  @override
  State<PantallaPersonalData> createState() => _PantallaPersonalDataState();
}

class _PantallaPersonalDataState extends State<PantallaPersonalData> {
  final TextEditingController _dniController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  // Instanciamos el servicio (El "Investigador")
  final ApiService _apiService = ApiService();

  String _nombreEncontrado = '';
  bool _mostrarNombre = false;
  bool _isLoading = false;

  // --- LÓGICA DE FECHA (Se queda aquí porque depende del Context/UI) ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2008),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF007AFF),
              onPrimary: Colors.white,
              surface: Color(0xFF1F2937),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  // --- LÓGICA DE BÚSQUEDA DNI DELEGADA ---
  Future<void> _buscarDni() async {
    FocusScope.of(context).unfocus(); // Ocultar teclado
    String dni = _dniController.text.trim();

    if (dni.length != 8) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ El DNI debe tener 8 dígitos'), backgroundColor: Colors.orange)
      );
      return;
    }

    setState(() { _isLoading = true; _mostrarNombre = false; _nombreEncontrado = ''; });

    try {
      // 1. Delegamos el trabajo pesado al servicio
      String nombre = await _apiService.buscarNombrePorDNI(dni);

      // 2. Si tiene éxito, actualizamos la UI
      if (mounted) {
        setState(() {
          _nombreEncontrado = nombre;
          _mostrarNombre = true;
          _isLoading = false;
        });
      }
    } catch (errorMensaje) {
      // 3. Atrapamos los errores traducidos
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ $errorMensaje'), backgroundColor: Colors.red)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Rutas.volver(context), // 🔥 Navegación limpia
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // --- SECCIÓN SUPERIOR ---
              Column(
                children: [
                  SizedBox(
                    height: size.height * 0.12,
                    width: 120,
                    child: SvgPicture.asset('assets/delfin.svg', fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 5),
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -8),
                        child: RotationTransition(
                          turns: const AlwaysStoppedAnimation(45 / 360),
                          child: Container(width: 20, height: 20, color: const Color(0xFF163A4A)),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF163A4A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.cyan.withValues(alpha: 0.3)), // 🔥 Warning corregido
                        ),
                        child: const Text(
                          "¡Empecemos! 🎉 Necesito algunos datos para conocerte mejor.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // --- SECCIÓN CENTRAL (INPUTS) ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text("Datos personales", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 5),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [Text("Tu información está segura ", style: TextStyle(color: Colors.grey, fontSize: 12)), Icon(Icons.lock, size: 12, color: Colors.orangeAccent)]
                  ),

                  const SizedBox(height: 20),

                  // INPUT DNI
                  const Text("DNI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _dniController,
                          keyboardType: TextInputType.number,
                          maxLength: 8,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            counterText: "",
                            filled: true,
                            fillColor: const Color(0xFF374151),
                            hintText: '12345678',
                            hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)), // 🔥 Warning corregido
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          ),
                          onChanged: (value) { if (_mostrarNombre) setState(() { _mostrarNombre = false; _nombreEncontrado = ''; }); },
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _isLoading ? null : _buscarDni,
                        child: Container(
                          height: 48, width: 48,
                          decoration: BoxDecoration(color: _isLoading ? Colors.grey : const Color(0xFF22D3EE), borderRadius: BorderRadius.circular(12)),
                          child: _isLoading
                              ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                              : const Icon(Icons.search, color: Colors.black),
                        ),
                      ),
                    ],
                  ),

                  // RESULTADO NOMBRE
                  if (_mostrarNombre) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: const Color(0xFF1C4E5F), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF22D3EE).withValues(alpha: 0.5))), // 🔥 Warning corregido
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_nombreEncontrado, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 15),

                  // INPUT FECHA
                  const Text("Fecha de nacimiento", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _dobController,
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF374151),
                      hintText: 'dd/mm/aaaa',
                      hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)), // 🔥 Warning corregido
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      suffixIcon: const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                    ),
                  ),
                ],
              ),

              // --- SECCIÓN INFERIOR: BOTÓN DE CONTINUAR ---
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // VERIFICACIÓN
                        if (_dniController.text.length == 8 && _dobController.text.isNotEmpty && _nombreEncontrado.isNotEmpty) {
                          // 🔥 Navegación limpia pasando los parámetros a la clase Rutas
                          Rutas.irARegistroConDatos(
                              context: context,
                              nombre: _nombreEncontrado,
                              dni: _dniController.text,
                              fecha: _dobController.text
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⚠️ Busca tu DNI y selecciona tu fecha'), backgroundColor: Colors.orange));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0056D2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('CONTINUAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("Verifica tus datos antes de continuar", style: TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }
}