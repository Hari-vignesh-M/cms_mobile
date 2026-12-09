import 'package:get_it/get_it.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';

final locator = GetIt.instance;

/// Registers the singletons used across the app. Repositories that hold state
/// (the in-memory Meta Lead store) are lazy singletons so every screen shares
/// the same data.
Future<void> setupLocator() async {
  if (!locator.isRegistered<MetaLeadRepository>()) {
    locator.registerLazySingleton<MetaLeadRepository>(
      () => MetaLeadRepository(),
    );
  }
}
