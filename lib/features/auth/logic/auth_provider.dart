import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Provider que nos da el usuario actual (o null)
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener ID actual
  String? get currentUserId => _auth.currentUser?.uid;

  // Login con Email y Password
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // Registro con Email y Password
  Future<void> signUp(String email, String password) async {
    try {
      // 1. Crear usuario en Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );

      // 2. Crear documento de usuario en Firestore
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'developer', // Rol por defecto
        });
      }

    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // Cerrar Sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Login Anónimo (Opcional, por si quieres mantenerlo como fallback)
  Future<String?> ensureLoggedIn() async {
    User? user = _auth.currentUser;
    if (user == null) {
      try {
        final cred = await _auth.signInAnonymously();
        user = cred.user;
      } catch (e) {
        return null;
      }
    }
    return user?.uid;
  }

  // Helper para errores legibles
  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe cuenta con este email.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'Este email ya está registrado.';
      case 'invalid-email':
        return 'Email inválido.';
      case 'weak-password':
        return 'La contraseña es muy débil.';
      default:
        return 'Error de autenticación: ${e.message}';
    }
  }
}

final authControllerProvider = Provider((ref) => AuthController());
