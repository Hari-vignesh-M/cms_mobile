import 'package:flutter_test/flutter_test.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_list_viewmodel.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';

void main() {
  late SessionService session;
  late MetaLeadDummyRepository repo;

  setUp(() {
    session = SessionService();
    repo = MetaLeadDummyRepository(session: session);
  });

  group('MetaLeadListViewModel', () {
    test('loads the first page and reaches success', () async {
      final vm = MetaLeadListViewModel(repository: repo);
      await vm.ensureLoaded();
      expect(vm.state, ViewState.success);
      expect(vm.leads, isNotEmpty);
      expect(vm.leads.length, lessThanOrEqualTo(vm.pageSize));
    });

    test(
      'status filter only returns that status and resets to page 1',
      () async {
        final vm = MetaLeadListViewModel(repository: repo);
        await vm.ensureLoaded();
        vm.setStatus(LeadStatus.converted);
        await Future<void>.delayed(const Duration(milliseconds: 600));
        expect(vm.page, 1);
        expect(vm.leads.every((l) => l.status == LeadStatus.converted), isTrue);
      },
    );

    test('status change is stamped with the signed-in user', () async {
      final vm = MetaLeadListViewModel(repository: repo);
      await vm.ensureLoaded();
      final lead = vm.leads.firstWhere((l) => l.status != LeadStatus.lost);
      final r = await vm.quickUpdateStatus(lead, LeadStatus.lost, 'test');
      expect(r.ok, isTrue);
      final history = await repo.fetchStatusHistory(lead.id);
      expect(history.first.changedBy, session.user.name);
    });
  });

  group('SessionViewModel', () {
    test('exposes the user and clears on sign out', () {
      final vm = SessionViewModel(session: session);
      expect(vm.userName, 'CMS Admin');
      expect(vm.initials, 'CA');
      vm.signOut();
      expect(vm.isSignedIn, isFalse);
    });
  });

  group('JSON mapping', () {
    test('demo, follow-up and history round-trip', () async {
      final demos = await repo.fetchDemos();
      final d = demos.first;
      expect(LeadDemo.fromJson(d.toJson()).toJson(), d.toJson());

      final fus = await repo.fetchFollowUps();
      final f = fus.first;
      expect(LeadFollowUp.fromJson(f.toJson()).toJson(), f.toJson());

      final lead = (await repo.fetchAllLeads()).first;
      final h = (await repo.fetchStatusHistory(lead.id)).first;
      expect(LeadStatusHistory.fromJson(h.toJson()).toJson(), h.toJson());
    });
  });
}
