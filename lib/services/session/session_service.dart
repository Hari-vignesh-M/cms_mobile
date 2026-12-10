import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:cms/data/models/auth/app_user_model.dart';

export 'package:cms/data/models/auth/app_user_model.dart';

/// Holds who is logged in and keeps it on the device, so the app opens
/// straight to the home screen until the user logs out.
///
/// Repositories read [user] to stamp "created by" / "changed by"; view models
/// expose it to the UI. When the real API arrives, store its auth token next
/// to the user in [signIn] and clear it in [signOut].
class SessionService {
  SessionService({AppUser? initial}) : _user = initial;

  static const String _storageKey = 'cms.session.user';

  /// Used for audit stamps when nobody is signed in (e.g. in tests).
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

  /// Loads the saved user, if any. Called once from the splash screen.
  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      _user = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Storage unavailable or corrupt: start signed out.
      _user = null;
    }
  }

  Future<void> signIn(AppUser user) async {
    _user = user;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(user.toJson()));
    } catch (_) {
      // Session still works for this run; it just won't survive a restart.
    }
  }

  Future<void> signOut() async {
    _user = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }
}
