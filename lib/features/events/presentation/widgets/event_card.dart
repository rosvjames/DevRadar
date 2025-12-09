import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart'; // Para formatear fechas
import '../../data/models/event_model.dart';
import '../screens/event_detail_screen.dart';

class EventCard extends StatelessWidget {
  final EventModel event;

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    // Formato de fecha bonito (Ej: "Dec 5")
    final dateStr = DateFormat('MMM d').format(event.date);
    final theme = Theme.of(context);

    return Card(
      // Si es local, le damos un borde cian brillante; si es global, transparente
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: event.isLocal
            ? BorderSide(color: theme.colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      clipBehavior:
          Clip.antiAlias, // Recorta la imagen para que siga el borde redondeado
      child: InkWell(
        onTap: () {
          // Navegación simple estilo Flutter
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EventDetailScreen(event: event),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Imagen de portada con efecto Stack
            Stack(
              children: [
                // La imagen de fondo
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    event.imageUrl,
                    fit: BoxFit.cover,
                    // Si falla la carga, muestra un color sólido
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.grey[900]),
                  ),
                ),
                // Gradiente oscuro para que el texto se lea bien encima
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // Badge de "Quito" o "Global"
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: event.isLocal
                          ? theme.colorScheme.primary
                          : Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      event.isLocal ? '📍 QUITO' : '🌐 GLOBAL',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),

            // 2. Información del evento
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fecha y Tags
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 12, color: theme.colorScheme.secondary),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: TextStyle(
                            color: theme.colorScheme.secondary, fontSize: 12),
                      ),
                      const Spacer(),
                      // Mostramos solo el primer tag para no saturar
                      if (event.tags.isNotEmpty)
                        Text(
                          '#${event.tags.first}',
                          style:
                              TextStyle(color: Colors.grey[400], fontSize: 10),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Título grande
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Ubicación pequeña
                  Text(
                    event.location,
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn()
        .slideY(begin: 0.1, end: 0); // Animación de entrada suave
  }
}
