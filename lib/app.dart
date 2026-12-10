import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/routes/router_pages.dart';
import 'package:cms/utils/components/theme/common_theme.dart';
import 'package:cms/utils/constants/app_constant.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_dashboard_viewmodel.dart';
import 'package:cms/viewModel/meta_lead_view_model/lead_contact_viewmodel.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_demo_viewmodel.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_detail_viewmodel.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_follow_up_viewmodel.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_list_viewmodel.dart';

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
        ChangeNotifierProvider<LeadContactViewModel>(
          create: (_) => LeadContactViewModel(),
        ),
        ChangeNotifierProvider<MetaLeadDashboardViewModel>(
          create: (_) => MetaLeadDashboardViewModel(),
        ),
        ChangeNotifierProvider<MetaLeadListViewModel>(
          create: (_) => MetaLeadListViewModel(),
        ),
        ChangeNotifierProvider<MetaLeadDetailViewModel>(
          create: (_) => MetaLeadDetailViewModel(),
        ),
        ChangeNotifierProvider<MetaLeadDemoViewModel>(
          create: (_) => MetaLeadDemoViewModel(),
        ),
        ChangeNotifierProvider<MetaLeadFollowUpViewModel>(
          create: (_) => MetaLeadFollowUpViewModel(),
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
          // Phones: Hanken Grotesk renders small, so nudge text up slightly on top of the user's
          // own accessibility scale.
          return MediaQuery(
            data: mq.copyWith(
              textScaler: _ScaledTextScaler(mq.textScaler, 1.05),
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
