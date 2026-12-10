import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cms/app.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/routes/router_pages.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_mobile_menu.dart';
import 'package:cms/utils/config/di/locator.dart';

Future<void> _settle(WidgetTester tester, [int ms = 1200]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('side menu on ${size.width.toInt()}px, no overflow', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await setupLocator();
      await locator<SessionService>().signIn(SessionService.placeholder);
      await tester.pumpWidget(const MyApp());
      AppRouter.router.go(RouterNames.metaLeads);
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await _settle(tester, 600);
      expect(find.byType(MetaLeadMobileMenu), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.text('Search and manage leads'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Navigate from the menu.
      await tester.tap(find.text('Demo Schedule').last);
      await _settle(tester);
      expect(tester.takeException(), isNull);

      await locator<SessionService>().signOut();
      await locator.reset();
    });
  }
}
