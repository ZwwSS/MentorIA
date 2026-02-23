import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Usuario actual (null si no hay sesión).
  User? get currentUser => _auth.currentUser;

  /// Cierra la sesión actual.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Lógica pura de registro, sin saber nada de la interfaz gráfica
  Future<void> registrarNuevoUsuario({
    required String email,
    required String password,
    required String parentEmail,
    String? nombre,
    String? dni,
    String? fechaNacimiento,
  }) async {
    try {
      // 1. Crear usuario en Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Guardar datos iniciales en Firestore
      String uid = userCredential.user!.uid;

      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'datos_personales': {
          'nombre_completo': nombre ?? "Usuario Nuevo",
          'dni': dni ?? "",
          'fecha_nacimiento': fechaNacimiento ?? "",
        },
        'contacto': {
          'email_estudiante': email,
          'email_apoderado': parentEmail,
        },
        'metadata': {
          'fecha_registro': DateTime.now().toIso8601String(),
          'test_completado': false,
        }
      });

    } on FirebaseAuthException catch (e) {
      // Traducimos los errores de Firebase a mensajes amigables
      if (e.code == 'email-already-in-use') {
        throw 'El correo ya está registrado. Intenta iniciar sesión.';
      } else if (e.code == 'weak-password') {
        throw 'La contraseña es muy débil (mínimo 6 caracteres).';
      } else {
        throw 'Error de autenticación: ${e.message}';
      }
    } catch (e) {
      throw 'Ocurrió un error inesperado al registrar los datos.';
    }
  }

  /// Inicia sesión con email y contraseña. Retorna el nombre del usuario desde Firestore.
  Future<String> iniciarSesion({required String email, required String password}) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;
      DocumentSnapshot userDoc = await _db.collection('users').doc(uid).get();

      String nombreUsuario = "Estudiante";
      if (userDoc.exists) {
        var data = userDoc.data() as Map<String, dynamic>;
        if (data.containsKey('datos_personales')) {
          nombreUsuario = data['datos_personales']['nombre_completo'] ?? "Estudiante";
        }
      }
      return nombreUsuario;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-email') {
        throw 'Usuario o correo no encontrado.';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Credenciales o contraseña incorrectas.';
      } else {
        throw 'Error de autenticación: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado al conectar con el servidor.';
    }
  }

  /// Envía correo de recuperación de contraseña.
  Future<void> recuperarContrasena(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw 'No se pudo enviar el correo. Verifica que esté bien escrito.';
    }
  }
}