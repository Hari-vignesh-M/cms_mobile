import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cms/data/models/auth/app_user_model.dart';

export 'package:cms/data/models/auth/app_user_model.dart';

/// Holds who is logged in plus the API tokens, and keeps both on the device
/// so the app opens straight to the home screen until the user logs out.
///
/// Repositories read [user] to stamp "created by" / "changed by"; view models
/// expose it to the UI. It notifies listeners when the session ends (log out
/// or an expired / rejected token) so the router can send the user to login.
///
/// Tokens live in shared preferences. Move them to the platform keystore
/// (flutter_secure_storage) before a production release.
class SessionService extends ChangeNotifier {
  SessionService({AppUser? initial}) : _user = initial;

  static const String _storageKey = 'cms.session.user';
  static const String _accessKey = 'cms.session.access';
  static const String _refreshKey = 'cms.session.refresh';

  /// Used for audit stamps when nobody is signed in (e.g. in tests).
  static const AppUser placeholder = AppUser(
    id: 'U0',
    name: 'CMS Admin',
    role: 'Administrator',
    username: 'cmsadmin',
  );

  AppUser? _user;
  String _accessToken = '';
  String _refreshToken = '';

  bool get isSignedIn => _user != null;

  String get accessToken => _accessToken;
  String get refreshToken => _refreshToken;

  /// The current user. Falls back to the placeholder so audit stamps are
  /// never empty.
  AppUser get user => _user ?? placeholder;

  /// Loads the saved user and tokens, if any. Called once from the splash.
  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      _user = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _accessToken = prefs.getString(_accessKey) ?? '';
      _refreshToken = prefs.getString(_refreshKey) ?? '';
    } catch (_) {
      // Storage unavailable or corrupt: start signed out.
      _user = null;
    }
  }

  /// Stores the user. Tokens set earlier by [setTokens] are kept.
  Future<void> signIn(AppUser user) async {
    _user = user;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(user.toJson()));
      await prefs.setString(_accessKey, _accessToken);
      await prefs.setString(_refreshKey, _refreshToken);
    } catch (_) {
      // Session still works for this run; it just won't survive a restart.
    }
  }

  Future<void> setTokens(String access, String refresh) async {
    _accessToken = access;
    _refreshToken = refresh;
    if (_user == null) return; // saved together with the user by signIn
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessKey, access);
      await prefs.setString(_refreshKey, refresh);
    } catch (_) {}
  }

  Future<void> signOut() async {
    _user = null;
    _accessToken = '';
    _refreshToken = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      await prefs.remove(_accessKey);
      await prefs.remove(_refreshKey);
    } catch (_) {}
    notifyListeners();
  }

  /// The server rejected our tokens: end the session. Listeners (the router)
  /// then show the login screen.
  Future<void> expire() => signOut();
}
