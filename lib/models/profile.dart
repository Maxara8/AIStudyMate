/// Korisnički profil (red iz tabele `profiles`).
class Profile {
  const Profile({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.avatarUrl,
    this.createdAt,
  });

  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? avatarUrl;
  final DateTime? createdAt;

  String get fullName =>
      [firstName, lastName].where((s) => s != null && s.isNotEmpty).join(' ');

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );
  }
}