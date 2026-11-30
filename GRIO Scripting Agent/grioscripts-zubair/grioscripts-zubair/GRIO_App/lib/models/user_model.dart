/// User and authentication session models matching Prisma `User` and `src/lib/auth.ts`.
class GrioUser {
  const GrioUser({
    required this.id,
    this.email,
    this.name,
    this.image,
    this.provider = 'dev',
    this.isDevSession = false,
  });

  final String id;
  final String? email;
  final String? name;
  final String? image;
  final String provider; // 'google' | 'github' | 'dev'
  final bool isDevSession;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name!.trim() : 'GRIO Founder';

  String get displayEmail =>
      (email != null && email!.trim().isNotEmpty) ? email!.trim() : 'dev@grio.local';

  String get providerLabel {
    switch (provider.toLowerCase()) {
      case 'google':
        return 'Google OAuth';
      case 'github':
        return 'GitHub OAuth';
      default:
        return 'Workspace Dev Session';
    }
  }

  String get initials {
    final parts = displayName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory GrioUser.fromJson(Map<String, dynamic> json) {
    return GrioUser(
      id: (json['id'] ?? 'dev-user-001').toString(),
      email: json['email']?.toString(),
      name: json['name']?.toString(),
      image: json['image']?.toString(),
      provider: (json['provider'] ?? 'dev').toString(),
      isDevSession: json['isDevSession'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'image': image,
        'provider': provider,
        'isDevSession': isDevSession,
      };
}
