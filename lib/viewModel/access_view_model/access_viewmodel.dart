import 'package:cms/services/api/api_client.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Menu names exactly as the web's role settings call them.
abstract class AccessMenu {
  static const salesDashboard = 'Sales Dashboard';
  static const lead = 'Lead';
  static const customer = 'Customer';
  static const leadInbox = 'Lead Inbox';
  static const followUps = 'Upcoming Follow-ups';
}

/// What the signed-in user's role may do in the CMS app
/// (`UserType/GetMyAccess`: read / write / delete per menu).
///
/// Until the list has loaded (or if it cannot be loaded) everything is
/// allowed: the server still refuses what the role may not do.
class AccessViewModel extends BaseViewModel {
  AccessViewModel({ApiClient? api}) : _api = api;

  final ApiClient? _api;
  final Map<String, ({bool read, bool write, bool delete})> _menus = {};
  bool loaded = false;
  bool _loading = false;
  String _forUser = '';

  Future<void> ensureLoaded() async {
    // A different user signed in: drop the previous role's access.
    final who = locator.isRegistered<SessionService>()
        ? locator<SessionService>().user.id
        : '';
    if (who != _forUser) {
      _forUser = who;
      _menus.clear();
      loaded = false;
    }
    if (loaded || _loading) return;
    _loading = true;
    try {
      final json = await (_api ?? locator<ApiClient>()).get(
        'UserType/GetMyAccess',
      );
      parse(json);
    } catch (_) {
      // Keep the permissive default.
    }
    _loading = false;
  }

  /// Public so tests can feed a response.
  void parse(Map<String, dynamic> json) {
    _menus.clear();
    for (final app in (json['access'] as List?) ?? const []) {
      if (app is! Map || '${app['appName']}'.toUpperCase() != 'CMS') continue;
      for (final m in (app['menuSubmenu'] as List?) ?? const []) {
        if (m is! Map) continue;
        _menus['${m['menuName']}'] = (
          read: m['read'] == true,
          write: m['write'] == true,
          delete: m['delete'] == true,
        );
      }
    }
    loaded = _menus.isNotEmpty;
    notify();
  }

  void clear() {
    _menus.clear();
    loaded = false;
    notify();
  }

  bool canRead(String menu) =>
      !loaded ||
      (_menus[menu]?.read ?? false) ||
      (_menus[menu]?.write ?? false);
  bool canWrite(String menu) => !loaded || (_menus[menu]?.write ?? false);
  bool canDelete(String menu) => !loaded || (_menus[menu]?.delete ?? false);
}
