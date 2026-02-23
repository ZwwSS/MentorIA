import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'firebase_options.dart';
import 'Pantallas/pantalla_bienvenida.dart';
import 'Pantallas/rutas.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLinks _appLinks;
  StreamSubscription? _sub;

  final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  // 🔥 BLOQUEADOR para evitar bucle
  bool _deepLinkProcesado = false;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
    _checkInitialLink();
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();

    _sub = _appLinks.uriLinkStream.listen((uri) {
      debugPrint("🔗 Link recibido: $uri");

      if (uri != null &&
          !_deepLinkProcesado &&
          uri.scheme == 'mentoria' &&
          uri.host == 'success') {

        _deepLinkProcesado = true;

        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/carga',
              (route) => false,
        );
      }
    });
  }

  Future<void> _checkInitialLink() async {
    final initialUri = await _appLinks.getInitialLink();

    if (initialUri != null &&
        !_deepLinkProcesado &&
        initialUri.scheme == 'mentoria' &&
        initialUri.host == 'success') {

      _deepLinkProcesado = true;

      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/carga',
            (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MentorIA',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1F2937),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0056D2),
          secondary: Color(0xFF22D3EE),
        ),
      ),
      initialRoute: '/',
      routes: Rutas.obtenerRutas(),
    );
  }
}