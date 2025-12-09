import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/logic/auth_provider.dart';
import '../data/models/event_model.dart';
import '../data/repositories/favorites_repository.dart';

// Instancia del repositorio
final favoritesRepositoryProvider = Provider((ref) => FavoritesRepository());

// Stream de la lista de favoritos del usuario actual
final favoritesStreamProvider = StreamProvider.autoDispose<List<EventModel>>((ref) {
  // Escuchamos el ESTADO de autenticación (Stream), no solo el controlador
  final authState = ref.watch(authStateProvider);
  
  // Obtenemos el usuario actual del estado
  final user = authState.valueOrNull;

  // Si no hay usuario logueado, retornamos lista vacía
  if (user == null) {
    return Stream.value([]);
  }

  final repo = ref.watch(favoritesRepositoryProvider);
  return repo.getFavorites(user.uid);
});

// Check if a specific event is favorite
final isFavoriteProvider = FutureProvider.autoDispose.family<bool, String>((ref, eventId) async {
  final authController = ref.read(authControllerProvider);
  // Nos aseguramos de estar logueados (al menos anónimamente)
  final userId = await authController.ensureLoggedIn();
  
  if (userId == null) return false;

  final repo = ref.read(favoritesRepositoryProvider);
  return repo.isFavorite(userId, eventId);
});

// Controller para manejar las acciones (Toggle)
class FavoritesController {
  final Ref ref;

  FavoritesController(this.ref);

  Future<void> toggleFavorite(EventModel event) async {
    final authController = ref.read(authControllerProvider);
    final repo = ref.read(favoritesRepositoryProvider);

    // Asegurar login
    final userId = await authController.ensureLoggedIn();
    if (userId != null) {
      await repo.toggleFavorite(userId, event);
      // Invalidamos el provider para que se refresque el icono
      ref.invalidate(isFavoriteProvider(event.id));
      ref.invalidate(favoritesStreamProvider); // Refrescamos la lista si la estamos viendo
    }
  }
}

final favoritesControllerProvider = Provider((ref) => FavoritesController(ref));
