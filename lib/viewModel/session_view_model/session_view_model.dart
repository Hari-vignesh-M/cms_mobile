import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Exposes the signed-in user to screens (menu, greeting, default assignee)
/// so the UI never reads the session service directly.
class SessionViewModel extends BaseViewModel {
  SessionViewModel({SessionService? session})
    : _session = session ?? locator<SessionService>();

  final SessionService _session;

  String get userName => _session.user.name;
  String get role => _session.user.role;
  String get username => _session.user.username;
  String get initials => AppFormat.initials(_session.user.name);
  bool get isSignedIn => _session.isSignedIn;

  /// Loads the session saved on the device. Returns true when someone is
  /// still signed in (splash then goes straight to home).
  Future<bool> restoreSession() async {
    await _session.restore();
    notify();
    return _session.isSignedIn;
  }

  /// Re-reads the user after login so menus show the new name.
  void refresh() => notify();

  /// Clears the saved session. The caller then routes to the login screen.
  Future<void> signOut() async {
    await _session.signOut();
    notify();
  }
}
