import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/api_service.dart';
import '../data/repositories/event_repository.dart';
import '../data/models/event_model.dart';

// 1. Provider de Dependencias (Instancias únicas)
// Crea una instancia de ApiService para toda la app
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// Obtiene la instancia de Firestore
final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

// 2. Provider del Repositorio
// Aquí inyectamos las dependencias automáticamente (Dependency Injection)
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepository(
    apiService: ref.watch(apiServiceProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

// 3. Provider de la Lista de Eventos (ESTE es el que usa la UI)
// FutureProvider es perfecto para datos que vienen de internet:
// Maneja automáticamente los estados: Loading, Error y Data.
final eventsListProvider = FutureProvider<List<EventModel>>((ref) async {
  // Obtenemos el repositorio
  final repository = ref.watch(eventRepositoryProvider);

  // Pedimos los datos (mezcla de API + Firebase)
  return repository.getAllEvents();
});
