import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_keys.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    // Inicializamos el modelo (usamos gemini-pro que es rápido y gratis para texto)
    _model = GenerativeModel(
      model: 'gemini-1.5-flash', // Modelo actualizado y soportado
      apiKey: ApiKeys.geminiApiKey,
    );
  }

  Future<String> analyzeEvent(
      String title, String description, String location) async {
    try {
      // 1. Creamos un prompt experto
      final prompt = '''
        Actúa como un mentor senior de tecnología para estudiantes.
        Analiza este evento y dime en 2 o 3 frases cortas y motivadoras:
        ¿Por qué es valioso para mi carrera asistir?
        
        Evento: $title
        Descripción: $description
        Lugar: $location
        
        Responde en español, tono entusiasta pero profesional. Usa emojis.
      ''';

      // 2. Enviamos a la nube
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      // 3. Retornamos el texto limpio
      return response.text ??
          'No pude analizar este evento, ¡pero parece interesante!';
    } catch (e) {
      debugPrint('🔥 ERROR GEMINI: $e');
      return 'Error al consultar con la IA: Verifica tu conexión. $e';
    }
  }
}
