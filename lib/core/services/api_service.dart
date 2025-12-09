import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  final Dio _dio = Dio();

  // Endpoint oficial de Dev.to para artículos
  final String _baseUrl = 'https://dev.to/api/articles';

  Future<List<dynamic>> fetchGlobalEvents() async {
    try {
      // TRUCO: Buscamos artículos con tags como 'discuss', 'watercooler' o 'events'
      // para simular eventos de comunidad, ya que siempre hay contenido.
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'tag': 'discuss', // O usa 'programming' para más variedad
          'top': 30, // Trae los mejores de los últimos 30 días
          'per_page': 15,
        },
      );

      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      } else {
        throw Exception(
            'Error al cargar eventos globales: ${response.statusCode}');
      }
    } catch (e) {
      // Si falla (ej. sin internet), retornamos lista vacía para no romper la app
      debugPrint('Error en ApiService: $e');
      return [];
    }
  }
}
