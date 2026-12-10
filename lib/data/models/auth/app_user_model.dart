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
