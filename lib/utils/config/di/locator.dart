import 'package:get_it/get_it.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_repo.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/services/session/session_service.dart';

final locator = GetIt.instance;

/// Registers the app-wide singletons.
///
/// To go live, register an API-backed implementation of
/// [MetaLeadRepository] instead of [MetaLeadDummyRepository] below, then
/// delete the dummy repository and `meta_lead_dummy_data.dart`.
Future<void> setupLocator() async {
  if (!locator.isRegistered<SessionService>()) {
    locator.registerLazySingleton<SessionService>(() => SessionService());
  }
  if (!locator.isRegistered<MetaLeadRepository>()) {
    locator.registerLazySingleton<MetaLeadRepository>(
      () => MetaLeadDummyRepository(session: locator<SessionService>()),
    );
  }
}
