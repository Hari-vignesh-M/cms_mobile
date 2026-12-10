import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/meta_lead/follow_up_history/follow_up_history_screen.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_follow_up_viewmodel.dart';

void main() {
  testWidgets('follow-up cards render', (tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 2;
    await setupLocator();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MetaLeadFollowUpViewModel(),
        child: const MaterialApp(home: Scaffold(body: FollowUpHistoryScreen())),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Mark done'), findsWidgets);
  });
}
