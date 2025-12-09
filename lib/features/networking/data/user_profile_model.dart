class UserProfile {
  final String uid;
  final String name;
  final String title;
  final String githubHandle;
  final List<String> skills;

  UserProfile({
    required this.uid,
    required this.name,
    required this.title,
    required this.githubHandle,
    required this.skills,
  });

  // Datos por defecto si el perfil está vacío
  factory UserProfile.empty(String uid) {
    return UserProfile(
      uid: uid,
      name: "Usuario Dev",
      title: "Flutter Enthusiast",
      githubHandle: "flutter",
      skills: ["Dart", "Flutter", "Firebase"],
    );
  }

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      name: data['name'] ?? 'Usuario Dev',
      title: data['title'] ?? 'Flutter Enthusiast',
      githubHandle: data['githubHandle'] ?? 'flutter',
      skills: List<String>.from(data['skills'] ?? ['Dart', 'Flutter']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'title': title,
      'githubHandle': githubHandle,
      'skills': skills,
    };
  }
  
  String get githubUrl => 'https://github.com/$githubHandle';
}
