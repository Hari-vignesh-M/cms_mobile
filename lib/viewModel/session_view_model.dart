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

  /// Clears the session. The router should redirect to login afterwards once
  /// a login screen exists.
  void signOut() {
    _session.signOut();
    notify();
  }
}
