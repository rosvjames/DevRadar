import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final String imageUrl;
  final String url; // Link al evento original
  final List<String> tags;
  final bool isLocal; // True = Firebase (Quito), False = Dev.to (Global)
  final int rsvpCount; // Gente interesada

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.location,
    required this.imageUrl,
    required this.url,
    required this.tags,
    required this.isLocal,
    this.rsvpCount = 0,
  });

  // --- FABRICA 1: Para la API de Dev.to ---
  // Convierte el JSON "sucio" de la web en nuestro objeto limpio
  factory EventModel.fromDevToJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'].toString(),
      title: json['title'] ?? 'Evento sin título',
      description: json['description'] ?? 'Sin descripción disponible.',
      // Dev.to a veces da fechas en strings raros, usamos la fecha de publicación si no hay fecha de evento
      date: DateTime.tryParse(json['published_at'] ?? '') ?? DateTime.now(),
      location:
          'Online / Global', // La API de Dev.to es mayormente contenido online
      imageUrl: json['cover_image'] ??
          'https://i.imgur.com/8h7g9I4.png', // Imagen por defecto si viene null
      url: json['url'] ?? '',
      tags: List<String>.from(json['tag_list'] ?? []),
      isLocal: false, // ¡Importante! Viene de API
      rsvpCount: json['public_reactions_count'] ?? 0,
    );
  }

  // --- FABRICA 2: Para Firebase Firestore ---
  // Convierte los documentos de tu base de datos en el objeto
  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      // En Firebase guardamos Timestamp, hay que convertir a DateTime
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      location: data['location'] ?? 'Quito, Ecuador',
      imageUrl: data['imageUrl'] ?? 'https://i.imgur.com/8h7g9I4.png',
      url: data['url'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      isLocal: data['isLocal'] ?? true, // Leemos el valor guardado, por defecto true
      rsvpCount: data['rsvpCount'] ?? 0,
    );
  }

  // --- MÉTODO: Convertir a Mapa (Para guardar en Firebase) ---
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'location': location,
      'imageUrl': imageUrl,
      'url': url,
      'tags': tags,
      'isLocal': isLocal,
      'rsvpCount': rsvpCount,
    };
  }
}
