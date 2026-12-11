/// The signed-in person, as returned by the login API.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.username,
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final String role;
  final String username;
  final String email;
  final String phone;

  /// The `user` object of `POST Login/Login`
  /// (`userId, userName, phone, mail, role, ...`).
  factory AppUser.fromApi(Map<String, dynamic> json) {
    final role = json['role'];
    final mail = json['mail'] as String? ?? '';
    return AppUser(
      id: json['userId'].toString(),
      name: json['userName'] as String? ?? '',
      role: role is String
          ? role
          : (role is Map ? (role['roleName'] ?? role['name'] ?? '') : '')
                .toString(),
      username: mail,
      email: mail,
      phone: (json['phone'] ?? '').toString(),
    );
  }
  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'].toString(),
    name: json['name'] as String? ?? '',
    role: json['role'] as String? ?? '',
    username: json['username'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'username': username,
    'email': email,
    'phone': phone,
  };
}
