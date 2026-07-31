// Model data profil user yang login.
class AppUser {
  final String id;
  final String email;
  final String? fullName;
  final String? phone;

  AppUser({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
  });

  factory AppUser.fromSupabase({
    required String id,
    required String email,
    Map<String, dynamic>? profileData,
  }) {
    return AppUser(
      id: id,
      email: email,
      fullName: profileData?['full_name'],
      phone: profileData?['phone'],
    );
  }
}