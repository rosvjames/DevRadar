class ApiKeys {
  // La clave no va en el código. Se pasa al compilar o ejecutar:
  //   flutter run --dart-define=GEMINI_API_KEY=tu_clave
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
}
