/// The signed-in person. Filled from the login response once the API exists.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.username,
  });

  final String id;
  final String name;
  final String role;
  final String username;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'].toString(),
    name: json['name'] as String? ?? '',
    role: json['role'] as String? ?? '',
    username: json['username'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'username': username,
  };
}

/// Holds who is logged in. Repositories read [user] to stamp "created by" /
/// "changed by"; view models expose it to the UI.
///
/// Until login is built it starts with a placeholder admin. Replace
/// [signIn] / [signOut] with real auth (token storage, refresh) later.
class SessionService {
  SessionService({AppUser? initial}) : _user = initial ?? placeholder;

  static const AppUser placeholder = AppUser(
    id: 'U0',
    name: 'CMS Admin',
    role: 'Administrator',
    username: 'cmsadmin',
  );

  AppUser? _user;

  bool get isSignedIn => _user != null;

  /// The current user. Falls back to the placeholder so audit stamps are
  /// never empty.
  AppUser get user => _user ?? placeholder;

  void signIn(AppUser user) => _user = user;

  void signOut() => _user = null;
}
