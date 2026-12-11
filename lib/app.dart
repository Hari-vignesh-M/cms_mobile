import 'package:cms/viewModel/crm_follow_up_view_model/crm_follow_up_viewmodel.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:cms/viewModel/crm_dashboard_view_model/crm_dashboard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/routes/router_pages.dart';
import 'package:cms/utils/components/theme/common_theme.dart';
import 'package:cms/utils/constants/app_constant.dart';
import 'package:cms/viewModel/meta_lead_view_model/lead_contact_viewmodel.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionViewModel>(
          create: (_) => SessionViewModel(),
        ),
        ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel()),
        ChangeNotifierProvider<AccessViewModel>(
          create: (_) => AccessViewModel(),
        ),
        ChangeNotifierProvider<CrmDashboardViewModel>(
          create: (_) => CrmDashboardViewModel(),
        ),
        ChangeNotifierProvider<CrmLeadViewModel>(
          create: (_) => CrmLeadViewModel(),
        ),
        ChangeNotifierProvider<CrmCustomerViewModel>(
          create: (_) => CrmCustomerViewModel(),
        ),
        ChangeNotifierProvider<CrmFollowUpViewModel>(
          create: (_) => CrmFollowUpViewModel(),
        ),
        ChangeNotifierProvider<LeadInboxViewModel>(
          create: (_) => LeadInboxViewModel(),
        ),
        ChangeNotifierProvider<LeadContactViewModel>(
          create: (_) => LeadContactViewModel(),
        ),
      ],
      child: MaterialApp.router(
        title: AppConstant.appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: AppRouter.router,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (mq.size.width >= 700) return child!;
          // Phones: no extra scaling (Inter is already roomy); the user's
          // own accessibility scale.
          return MediaQuery(
            data: mq.copyWith(
              textScaler: _ScaledTextScaler(mq.textScaler, 1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

/// Multiplies another [TextScaler] by a constant factor.
class _ScaledTextScaler extends TextScaler {
  const _ScaledTextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is _ScaledTextScaler &&
      other.base == base &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
