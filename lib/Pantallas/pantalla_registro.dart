import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../servicios/auth_service.dart';
import 'rutas.dart';

class PantallaRegistro extends StatefulWidget {
  final String? nombre;
  final String? dni;
  final String? fechaNacimiento;

  const PantallaRegistro({
    super.key,
    this.nombre,
    this.dni,
    this.fechaNacimiento
  });

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _parentEmailController = TextEditingController();

  // Instanciamos el servicio (El "Chef")
  final AuthService _authService = AuthService();

  bool _obscureText = true;
  bool _isLoading = false;

  // --- LÓGICA DELEGADA AL SERVICIO ---
  Future<void> _registrarUsuario() async {
    // 1. Validaciones básicas locales (El "Mesero" revisa la orden)
    if (_emailController.text.isEmpty || _passController.text.length < 6 || _parentEmailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Completa todo (Pass mín. 6 caracteres)'), backgroundColor: Colors.orange)
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Pasamos los datos al servicio limpio
      await _authService.registrarNuevoUsuario(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
        parentEmail: _parentEmailController.text.trim(),
        nombre: widget.nombre,
        dni: widget.dni,
        fechaNacimiento: widget.fechaNacimiento,
      );

      // 3. Si todo sale bien, navegamos usando nuestra clase Rutas
      if (mounted) {
        Rutas.irAHome(context); // 🔥 Navegación limpia
      }
    } catch (errorMensaje) {
      // 4. Atrapamos el error "traducido" por el servicio
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ $errorMensaje'), backgroundColor: Colors.red)
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
        // 🔥 Navegación limpia para retroceder
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Rutas.volver(context)
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HEADER
              Column(
                children: [
                  SizedBox(height: size.height * 0.10, width: 100, child: SvgPicture.asset('assets/delfin.svg', fit: BoxFit.contain)),
                  const SizedBox(height: 10),
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Transform.translate(
                          offset: const Offset(0, -8),
                          child: RotationTransition(turns: const AlwaysStoppedAnimation(45 / 360), child: Container(width: 20, height: 20, color: const Color(0xFF163A4A)))
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFF163A4A),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.cyan.withValues(alpha: 0.3)) // 🔥 Warning de opacidad corregido
                        ),
                        child: Text("¡Perfecto, ${widget.nombre ?? 'Futuro profesional'}! 🎯 Ahora necesito los correos para mantenernos en contacto.", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3)),
                      ),
                    ],
                  ),
                ],
              ),

              const Spacer(),

              // FORMULARIO
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("✉️ Tu correo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white), decoration: _inputDecoration(hint: 'estudiante@gmail.com', icon: Icons.email_outlined)),
                  const SizedBox(height: 15),
                  const Text("🔒 Crea tu contraseña", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _passController,
                    obscureText: _obscureText,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration(
                      hint: 'Mínimo 6 caracteres',
                      icon: Icons.lock_outline,
                      suffixIcon: IconButton(icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: () => setState(() => _obscureText = !_obscureText)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text("👨‍👩‍👧 Correo apoderado", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(controller: _parentEmailController, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white), decoration: _inputDecoration(hint: 'padre@gmail.com', icon: Icons.family_restroom)),
                ],
              ),

              const Spacer(),

              // BOTÓN FINAL
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registrarUsuario,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0056D2), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('COMPLETAR REGISTRO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("Verifica que ambos correos sean correctos", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon, Widget? suffixIcon}) {
    return InputDecoration(
      filled: true, fillColor: const Color(0xFF374151), hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)), // 🔥 Warning corregido
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), prefixIcon: Icon(icon, color: Colors.grey, size: 20), suffixIcon: suffixIcon,
    );
  }
}