import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/logic/auth_provider.dart';
import '../data/user_profile_model.dart';

// Stream que escucha los cambios del perfil del usuario actual
final userProfileStreamProvider = StreamProvider.autoDispose<UserProfile>((ref) {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;

  if (user == null) {
    // Si no hay usuario, retornamos un perfil vacío dummy
    return Stream.value(UserProfile.empty('guest'));
  }

  final firestore = FirebaseFirestore.instance;
  
  return firestore
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) {
    if (!snapshot.exists || snapshot.data() == null) {
      return UserProfile.empty(user.uid);
    }
    return UserProfile.fromMap(user.uid, snapshot.data()!);
  });
});

// Controller para actualizar el perfil
class ProfileController {
  final Ref ref;

  ProfileController(this.ref);

  Future<void> updateProfile({
    required String name,
    required String title,
    required String githubHandle,
    required List<String> skills,
  }) async {
    final authController = ref.read(authControllerProvider);
    final userId = await authController.ensureLoggedIn();

    if (userId != null) {
      final firestore = FirebaseFirestore.instance;
      await firestore.collection('users').doc(userId).set({
        'name': name,
        'title': title,
        'githubHandle': githubHandle,
        'skills': skills,
      }, SetOptions(merge: true)); // Merge para no borrar otros datos como createdAt
    }
  }
}

final profileControllerProvider = Provider((ref) => ProfileController(ref));
