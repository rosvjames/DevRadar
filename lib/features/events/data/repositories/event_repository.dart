import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/services/api_service.dart';
import '../models/event_model.dart';

class EventRepository {
  final ApiService apiService;
  final FirebaseFirestore firestore;

  EventRepository({required this.apiService, required this.firestore});

  Future<List<EventModel>> getAllEvents() async {
    try {
      // 1. Obtener eventos globales de la API
      final apiData = await apiService.fetchGlobalEvents();
      final globalEvents =
          apiData.map((e) => EventModel.fromDevToJson(e)).toList();

      // 2. Obtener eventos locales de Firebase
      final snapshot = await firestore.collection('featured_events').get();
      final localEvents =
          snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();

      // 3. Combinar ambas listas
      return [...localEvents, ...globalEvents];
    } catch (e) {
      debugPrint('Error en EventRepository: $e');
      // En caso de error, intentamos devolver aunque sea una lista vacía o lo que se haya podido cargar
      return [];
    }
  }
}
