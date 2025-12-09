import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class FavoritesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Referencia a la colección de favoritos de un usuario
  CollectionReference _favoritesRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('favorites');
  }

  // Obtener stream de favoritos
  Stream<List<EventModel>> getFavorites(String userId) {
    return _favoritesRef(userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return EventModel.fromFirestore(doc);
      }).toList();
    });
  }

  // Verificar si es favorito
  Future<bool> isFavorite(String userId, String eventId) async {
    final doc = await _favoritesRef(userId).doc(eventId).get();
    return doc.exists;
  }

  // Alternar favorito (Toggle)
  Future<void> toggleFavorite(String userId, EventModel event) async {
    final docRef = _favoritesRef(userId).doc(event.id);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      // Si ya existe, lo borramos (Des-marcar)
      await docRef.delete();
    } else {
      // Si no existe, lo creamos (Marcar)
      await docRef.set(event.toMap());
    }
  }
}
