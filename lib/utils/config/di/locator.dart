import 'package:get_it/get_it.dart';
import 'package:cms/data/repositories/auth/auth_dummy_repo.dart';
import 'package:cms/data/repositories/auth/auth_repo.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_repo.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/services/call_log/call_log_service.dart';
import 'package:cms/services/session/session_service.dart';

final locator = GetIt.instance;

/// Registers the app-wide singletons.
///
/// To go live, register API-backed implementations of [AuthRepository] and
/// [MetaLeadRepository] instead of the dummy repositories below.
Future<void> setupLocator() async {
  if (!locator.isRegistered<SessionService>()) {
    locator.registerLazySingleton<SessionService>(() => SessionService());
  }
  if (!locator.isRegistered<AuthRepository>()) {
    locator.registerLazySingleton<AuthRepository>(() => AuthDummyRepository());
  }
  if (!locator.isRegistered<CallLogService>()) {
    locator.registerLazySingleton<CallLogService>(() => CallLogService());
  }
  if (!locator.isRegistered<MetaLeadRepository>()) {
    locator.registerLazySingleton<MetaLeadRepository>(
      () => MetaLeadDummyRepository(session: locator<SessionService>()),
    );
  }
}
