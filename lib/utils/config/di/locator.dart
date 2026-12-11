import 'package:cms/data/repositories/crm_follow_up/crm_follow_up_api_repo.dart';
import 'package:cms/data/repositories/crm_follow_up/crm_follow_up_repo.dart';
import 'package:cms/data/repositories/crm_customer/crm_customer_api_repo.dart';
import 'package:cms/data/repositories/crm_customer/crm_customer_repo.dart';
import 'package:cms/data/repositories/crm_dashboard/crm_dashboard_api_repo.dart';
import 'package:cms/data/repositories/crm_dashboard/crm_dashboard_repo.dart';
import 'package:get_it/get_it.dart';
import 'package:cms/data/repositories/auth/auth_api_repo.dart';
import 'package:cms/data/repositories/auth/auth_repo.dart';
import 'package:cms/data/repositories/crm_lead/crm_lead_api_repo.dart';
import 'package:cms/data/repositories/crm_lead/crm_lead_repo.dart';
import 'package:cms/data/repositories/lead_inbox/lead_inbox_api_repo.dart';
import 'package:cms/data/repositories/lead_inbox/lead_inbox_repo.dart';
import 'package:cms/services/api/api_client.dart';
import 'package:cms/services/call_log/call_log_service.dart';
import 'package:cms/services/session/session_service.dart';

final locator = GetIt.instance;

/// Registers the app-wide singletons.
///
/// Auth, Lead Inbox, Lead, Customer and Follow-up repositories all use the real
/// API (see [ApiConfig] for the base URL).
Future<void> setupLocator() async {
  if (!locator.isRegistered<SessionService>()) {
    locator.registerLazySingleton<SessionService>(() => SessionService());
  }
  if (!locator.isRegistered<ApiClient>()) {
    locator.registerLazySingleton<ApiClient>(
      () => ApiClient(session: locator<SessionService>()),
    );
  }
  if (!locator.isRegistered<AuthRepository>()) {
    locator.registerLazySingleton<AuthRepository>(
      () => AuthApiRepository(
        api: locator<ApiClient>(),
        session: locator<SessionService>(),
      ),
    );
  }
  if (!locator.isRegistered<CallLogService>()) {
    locator.registerLazySingleton<CallLogService>(() => CallLogService());
  }
  if (!locator.isRegistered<CrmFollowUpRepository>()) {
    locator.registerLazySingleton<CrmFollowUpRepository>(
      () => CrmFollowUpApiRepository(locator<ApiClient>()),
    );
  }
  if (!locator.isRegistered<CrmDashboardRepository>()) {
    locator.registerLazySingleton<CrmDashboardRepository>(
      () => CrmDashboardApiRepository(locator<ApiClient>()),
    );
  }
  if (!locator.isRegistered<CrmCustomerRepository>()) {
    locator.registerLazySingleton<CrmCustomerRepository>(
      () => CrmCustomerApiRepository(locator<ApiClient>()),
    );
  }
  if (!locator.isRegistered<CrmLeadRepository>()) {
    locator.registerLazySingleton<CrmLeadRepository>(
      () => CrmLeadApiRepository(locator<ApiClient>()),
    );
  }
  if (!locator.isRegistered<LeadInboxRepository>()) {
    locator.registerLazySingleton<LeadInboxRepository>(
      () => LeadInboxApiRepository(locator<ApiClient>()),
    );
  }
}
