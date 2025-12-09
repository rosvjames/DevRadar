import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flip_card/flip_card.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/user_profile_model.dart';
import '../../logic/profile_provider.dart';

class ProfileCardScreen extends ConsumerWidget {
  const ProfileCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(
          "ID HOLOGRÁFICA",
          style: GoogleFonts.orbitron(
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.cyanAccent),
        actions: [
          // Botón de Editar
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar Perfil',
            onPressed: () {
              profileAsync.whenData((profile) {
                _showEditDialog(context, ref, profile);
              });
            },
          )
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: profileAsync.when(
              loading: () =>
                  const CircularProgressIndicator(color: Colors.cyanAccent),
              error: (err, stack) => Text('Error: $err',
                  style: const TextStyle(color: Colors.redAccent)),
              data: (profile) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tarjeta Giratoria
                  FlipCard(
                    direction: FlipDirection.HORIZONTAL,
                    speed: 1000,
                    front: _FrontCard(profile: profile),
                    back: _BackCard(profile: profile),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    "Toca la tarjeta para girar",
                    style: GoogleFonts.rajdhani(
                      color: Colors.white54,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Diálogo de Edición
  void _showEditDialog(
      BuildContext context, WidgetRef ref, UserProfile profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    final titleCtrl = TextEditingController(text: profile.title);
    final githubCtrl = TextEditingController(text: profile.githubHandle);
    final skillsCtrl = TextEditingController(text: profile.skills.join(', '));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          title: Text('Actualizar Datos',
              style: GoogleFonts.orbitron(color: Colors.cyanAccent)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameCtrl, 'Nombre'),
                const SizedBox(height: 12),
                _buildTextField(titleCtrl, 'Título Profesional'),
                const SizedBox(height: 12),
                _buildTextField(githubCtrl, 'Usuario GitHub (sin @)'),
                const SizedBox(height: 12),
                _buildTextField(skillsCtrl, 'Skills (separadas por coma)'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
              onPressed: () async {
                // Guardar Cambios
                final skillsList = skillsCtrl.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();

                await ref.read(profileControllerProvider).updateProfile(
                      name: nameCtrl.text,
                      title: titleCtrl.text,
                      githubHandle: githubCtrl.text,
                      skills: skillsList,
                    );

                if (context.mounted) Navigator.pop(context);
              },
              child:
                  const Text('Guardar', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white24)),
        focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.cyanAccent)),
      ),
    );
  }
}

// --- FRONT OF THE CARD ---
class _FrontCard extends StatelessWidget {
  final UserProfile profile;

  const _FrontCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 500,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2A2A), Color(0xFF1A1A1A)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 0),
          ),
        ],
        border: Border.all(
          color: Colors.cyanAccent.withValues(alpha: 0.3), // Borde tenue
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: 20,
            right: 20,
            child: Icon(Icons.nfc, color: Colors.white24, size: 50),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.center, // <-- FIX: Centrar horizontalmente
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.cyanAccent.withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2),
                    ],
                    // Eliminado el border blanco explícito, el boxShadow hace el "brillo"
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(
                        "https://ui-avatars.com/api/?name=${profile.name}&background=0D8ABC&color=fff&size=256"),
                    backgroundColor: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  profile.name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.orbitron(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  profile.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.rajdhani(
                    fontSize: 18,
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: profile.skills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.purpleAccent.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        skill,
                        style: GoogleFonts.robotoMono(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- BACK OF THE CARD ---
class _BackCard extends StatelessWidget {
  final UserProfile profile;

  const _BackCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 500,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF2A2A2A), Color(0xFF151515)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
        border: Border.all(
          color: Colors.purpleAccent.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "ESCANEAR PARA CONECTAR",
            style: GoogleFonts.orbitron(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                // <-- RE-ADD: boxShadow para efecto neon
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.2),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: QrImageView(
              data: profile.githubUrl,
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "@${profile.githubHandle}",
            style: GoogleFonts.robotoMono(color: Colors.grey, fontSize: 16),
          ),
          const SizedBox(height: 32),
          const Icon(Icons.sync_alt, color: Colors.white24, size: 30),
        ],
      ),
    );
  }
}
