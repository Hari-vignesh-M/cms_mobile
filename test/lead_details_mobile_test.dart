import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cms/app.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/routes/router_pages.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_mobile_details.dart';
import 'package:cms/utils/config/di/locator.dart';

Future<void> _settle(WidgetTester tester, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('lead details on ${size.width.toInt()}px: tabs + actions, '
        'no overflow', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await setupLocator();
      await locator<SessionService>().signIn(SessionService.placeholder);
      // Check every lead: each status / follow-up / demo combination renders.
      final page = await tester.runAsync(
        () => locator<MetaLeadRepository>().fetchLeads(
          const LeadQuery(pageSize: 100),
        ),
      );
      final leads = page!.items;

      await tester.pumpWidget(const MyApp());
      for (final lead in leads.take(12)) {
        AppRouter.router.go(RouterNames.leadDetailsPath(lead.id));
        await _settle(tester);
        expect(find.byType(LeadMobileDetails), findsOneWidget);
        expect(find.text('UP NEXT'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'overview ${lead.id}');

        for (final tab in ['Activity', 'Demos']) {
          final t = find
              .descendant(
                of: find.byType(LeadMobileDetails),
                matching: find.textContaining(tab),
              )
              .first;
          await tester.ensureVisible(t);
          await tester.pump();
          await tester.tap(t);
          await _settle(tester, 500);
          expect(tester.takeException(), isNull, reason: '$tab ${lead.id}');
        }
        final o = find.descendant(
          of: find.byType(LeadMobileDetails),
          matching: find.text('Overview'),
        );
        await tester.ensureVisible(o);
        await tester.pump();
        await tester.tap(o);
        await _settle(tester, 500);
      }

      // Actions sheet.
      await tester.tap(find.text('Actions'));
      await _settle(tester, 600);
      expect(find.text('Update status'), findsOneWidget);
      expect(find.text('Schedule demo'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // All Leads list (lead cards + pagination) at the same size.
      Navigator.of(tester.element(find.text('Update status'))).pop();
      AppRouter.router.go(RouterNames.metaLeads);
      await _settle(tester);
      expect(tester.takeException(), isNull, reason: 'all leads');

      await locator<SessionService>().signOut();
      await locator.reset();
    });
  }
}
