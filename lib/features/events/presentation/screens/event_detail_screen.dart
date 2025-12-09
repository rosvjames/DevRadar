import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/event_model.dart';
import 'package:dev_radar/core/services/gemini_service.dart';
import '../widgets/skills_chart.dart';
import '../../logic/favorites_provider.dart';

// Creamos un "Provider de Futuro" (FutureProvider)
// Esto ejecuta la llamada a la IA automáticamente cuando entras a la pantalla
final geminiAnalysisProvider =
    FutureProvider.family<String, String>((ref, eventData) async {
  // Importante: Asegúrate de importar tu GeminiService arriba
  final service = GeminiService();
  // Separamos los datos por un guion o formato simple para pasarlos
  final parts = eventData.split('|');
  return service.analyzeEvent(parts[0], parts[1], parts[2]);
});

class EventDetailScreen extends ConsumerWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('EEEE, d MMMM • h:mm a').format(event.date);

    // Observamos el estado de favorito
    final isFavoriteAsync = ref.watch(isFavoriteProvider(event.id));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.colorScheme.primary,
        child: isFavoriteAsync.when(
          data: (isFav) => Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.red : Colors.black,
          ),
          loading: () => const CircularProgressIndicator(color: Colors.white),
          error: (_, __) => const Icon(Icons.error, color: Colors.white),
        ),
        onPressed: () {
          ref.read(favoritesControllerProvider).toggleFavorite(event);
        },
      ),
      body: CustomScrollView(
        slivers: [
          // 1. App Bar Elástica con la imagen
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    event.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  // Degradado para que se lea el botón de atrás
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Contenido del Evento
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges y Fecha
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: event.isLocal
                              ? theme.colorScheme.primary
                              : Colors.grey[800],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          event.isLocal ? '📍 Presencial' : '🌐 Online',
                          style: TextStyle(
                            color: event.isLocal ? Colors.black : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          dateStr,
                          style: TextStyle(color: Colors.grey[400]),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Título
                  Text(
                    event.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Ubicación
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: theme.colorScheme.secondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          event.location,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // --- SECCIÓN IA REAL ---
                  Consumer(
                    builder: (context, ref, child) {
                      // Construimos una "key" única con los datos del evento
                      final dataKey =
                          "${event.title}|${event.description}|${event.location}";
                      // "Observamos" el provider con esos datos
                      final analysisAsync =
                          ref.watch(geminiAnalysisProvider(dataKey));

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.5)),
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.auto_awesome,
                                    color: theme.colorScheme.primary),
                                const SizedBox(width: 8),
                                Text(
                                  "Análisis de Gemini IA",
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Aquí ocurre la magia: Manejo de estados (Carga / Error / Texto)
                            analysisAsync.when(
                              data: (text) => Text(
                                text,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              error: (err, stack) => Text(
                                "No pudimos conectar con la IA hoy. 😴",
                                style: TextStyle(
                                    color: Colors.red[300], fontSize: 12),
                              ),
                              loading: () => Row(
                                children: [
                                  SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.primary)),
                                  const SizedBox(width: 10),
                                  const Text("Analizando beneficios...",
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // -------------------------------------------

                  const SizedBox(height: 24),

                  // --- SECCIÓN GRÁFICO DE HABILIDADES ---
                  Text(
                    "Habilidades clave del evento",
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                          alpha: 0.05), // Glassmorphism-like background
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.cyanAccent.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purpleAccent.withValues(alpha: 0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: EventSkillsChart(tags: event.tags),
                  ),
                  const SizedBox(height: 32),
                  // -------------------------------------------

                  // Descripción
                  Text(
                    "Acerca del evento",
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.description,
                    style: TextStyle(color: Colors.grey[300], height: 1.5),
                  ),

                  const SizedBox(height: 32),

                  // Botón de Acción
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(event.url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      icon: const Icon(Icons.link),
                      label: const Text("Ver Sitio Oficial"),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
