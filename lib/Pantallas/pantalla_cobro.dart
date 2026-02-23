import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
// 🔥 1. Quitamos http y convert, agregamos cloud_functions
import 'package:cloud_functions/cloud_functions.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pantalla_carga.dart';
import '../servicios/database_service.dart';

class PantallaCobro extends StatefulWidget {
  final Map<String, int> respuestasUsuario;
  final Map<String, String> contextoExtra;

  const PantallaCobro({
    super.key,
    required this.respuestasUsuario,
    required this.contextoExtra,
  });

  @override
  State<PantallaCobro> createState() => _PantallaCobroState();
}

class _PantallaCobroState extends State<PantallaCobro> {
  bool _estaCargando = false;
  final DatabaseService _dbService = DatabaseService();

  // 🛑 2. ¡ADIÓS TOKEN EXPUESTO! Borramos _accessToken, ya está en la bóveda.

  Future<void> _crearPreferenciaYApagar() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: No se detectó sesión de usuario")),
      );
      return;
    }

    final String uid = user.uid;
    final String email = user.email ?? "usuario@mentoria.com";

    setState(() => _estaCargando = true);

    try {
      // 🚀 3. EL CAMBIO MAESTRO: Llamamos a la bóveda en lugar de a Mercado Pago
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('crearPreferenciaPago');

      // Solo le mandamos quién es el usuario. ¡La nube arma todo el JSON!
      final response = await callable.call(<String, dynamic>{
        'uid': uid,
        'email': email,
      });

      // 4. Recibimos la respuesta de nuestra nube
      if (response.data['success'] == true) {
        final String linkDePago = response.data['init_point'];

        if (await canLaunchUrl(Uri.parse(linkDePago))) {
          await launchUrl(
            Uri.parse(linkDePago),
            mode: LaunchMode.externalApplication,
          );
        }
      } else {
        throw Exception(response.data['error'] ?? "Error desconocido en el servidor");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al generar el cobro: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
  }

  Future<void> _confirmarPagoManual() async {
    setState(() => _estaCargando = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? "";
      final esPremium = await _dbService.streamEsPremium(uid).first;

      if (esPremium) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PantallaCarga(
                respuestasUsuario: widget.respuestasUsuario,
                contextoExtra: widget.contextoExtra,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Pago no detectado aún. Si ya pagaste, espera unos segundos."), backgroundColor: Colors.orange),
          );
        }
      }
    } catch (e) {
      debugPrint("Error validando pago: $e");
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Plan Premium", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: StreamBuilder<bool>(
        stream: _dbService.streamEsPremium(uid),
        builder: (context, snapshot) {
          final yaPago = snapshot.data ?? false;

          if (yaPago) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PantallaCarga(
                      respuestasUsuario: widget.respuestasUsuario,
                      contextoExtra: widget.contextoExtra,
                    ),
                  ),
                );
              }
            });
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF22D3EE).withOpacity(0.1),
                  child: SvgPicture.asset('assets/delfin.svg', height: 60),
                ),
                const SizedBox(height: 30),
                const Text(
                  "¡Tu futuro te espera!",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF374151),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _itemBeneficio("Análisis Holland Completo"),
                      _itemBeneficio("Top 4 Carreras Recomendadas"),
                      _itemBeneficio("Explicación de IA personalizada"),
                    ],
                  ),
                ),

                const Spacer(),

                if (!yaPago)
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _estaCargando ? null : _crearPreferenciaYApagar,
                      icon: _estaCargando
                          ? const SizedBox()
                          : const Icon(Icons.account_balance_wallet, color: Colors.white),
                      label: _estaCargando
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("PAGAR CON MERCADO PAGO", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009EE3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                if (!yaPago)
                  TextButton(
                    onPressed: _estaCargando ? null : _confirmarPagoManual,
                    child: const Text(
                      "¿Ya pagaste? Haz clic para continuar",
                      style: TextStyle(color: Color(0xFF22D3EE), fontSize: 14),
                    ),
                  ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _itemBeneficio(String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF22D3EE), size: 20),
          const SizedBox(width: 12),
          Text(texto, style: const TextStyle(color: Colors.white, fontSize: 15)),
        ],
      ),
    );
  }
}