import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/events_provider.dart';
import '../widgets/event_card.dart';
import '../../../networking/presentation/screens/profile_card_screen.dart';
import '../../../auth/logic/auth_provider.dart';
import 'favorites_screen.dart';

// Usamos ConsumerWidget para tener acceso al "ref" de Riverpod
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // "Observamos" el provider. Esto redibujará el widget si los datos cambian.
    final asyncEvents = ref.watch(eventsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DevRadar 📡'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: "Ver Favoritos",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileCardScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Cerrar Sesión",
            onPressed: () {
              ref.read(authControllerProvider).signOut();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            // Truco Pro: pull-to-refresh manual
            onPressed: () {
              ref.invalidate(eventsListProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Actualizando radar de eventos... 📡'),
                  duration: Duration(seconds: 1),
                  backgroundColor: Color(0xFF2A2A2A),
                ),
              );
            },
          ),
        ],
      ),
      // Riverpod maneja la magia de los estados aquí:
      body: asyncEvents.when(
        // 1. ESTADO: CARGANDO
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFF00E5FF)),
              SizedBox(height: 16),
              Text('Escaneando eventos...'),
            ],
          ),
        ),

        // 2. ESTADO: ERROR
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error de conexión:\n$err',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(eventsListProvider),
                  child: const Text('Reintentar'),
                )
              ],
            ),
          ),
        ),

        // 3. ESTADO: DATOS LISTOS (¡Éxito!)
        data: (events) {
          if (events.isEmpty) {
            return const Center(child: Text('No hay eventos próximos.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final event = events[index];
              return EventCard(event: event);
            },
          );
        },
      ),
    );
  }
}
