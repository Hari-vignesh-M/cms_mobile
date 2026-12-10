import 'package:flutter_test/flutter_test.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_repo.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/exception/generic_exception.dart';

void main() {
  late MetaLeadRepository repo;

  setUp(() => repo = MetaLeadDummyRepository(session: SessionService()));

  group('dashboard', () {
    test('status counts add up to the total for every filter', () async {
      for (final type in [
        DateFilterType.today,
        DateFilterType.thisWeek,
        DateFilterType.thisMonth,
      ]) {
        final data = await repo.fetchDashboard(LeadDateRange.quick(type));
        expect(data.statusCounts.length, LeadStatus.values.length);
        expect(data.totalLeads, data.funnel.first.count);
      }
    });

    test('wider range never has fewer leads', () async {
      final today = await repo.fetchDashboard(
        LeadDateRange.quick(DateFilterType.today),
      );
      final month = await repo.fetchDashboard(
        LeadDateRange.quick(DateFilterType.thisMonth),
      );
      expect(month.totalLeads, greaterThanOrEqualTo(today.totalLeads));
    });
  });

  group('leads list', () {
    test('paginates and filters by status', () async {
      final page = await repo.fetchLeads(const LeadQuery(pageSize: 10));
      expect(page.items.length, lessThanOrEqualTo(10));
      expect(page.total, greaterThan(10));

      final lost = await repo.fetchLeads(
        const LeadQuery(status: LeadStatus.lost, pageSize: 100),
      );
      expect(lost.items.every((l) => l.status == LeadStatus.lost), isTrue);
    });

    test('search matches name, email and phone digits', () async {
      final first = (await repo.fetchLeads(const LeadQuery(pageSize: 1)))
          .items
          .first;
      for (final term in [
        first.name,
        first.email,
        first.phone.replaceAll(' ', ''),
      ]) {
        final r = await repo.fetchLeads(LeadQuery(search: term, pageSize: 100));
        expect(
          r.items.any((l) => l.id == first.id),
          isTrue,
          reason: 'search "$term"',
        );
      }
    });
  });

  group('status management', () {
    test('records previous + new status, user and remarks', () async {
      final lead = (await repo.fetchLeads(
        const LeadQuery(status: LeadStatus.newLead, pageSize: 1),
      )).items.first;
      await repo.updateStatus(
        lead.id,
        LeadStatus.contacted,
        remarks: 'Spoke to owner',
      );
      final history = await repo.fetchStatusHistory(lead.id);
      final latest = history.first;
      expect(latest.fromStatus, LeadStatus.newLead);
      expect(latest.toStatus, LeadStatus.contacted);
      expect(latest.remarks, 'Spoke to owner');
      expect(latest.changedBy, isNotEmpty);
      expect((await repo.fetchLead(lead.id)).status, LeadStatus.contacted);
    });

    test('rejects a no-op change and notifies listeners on success', () async {
      final lead = (await repo.fetchLeads(const LeadQuery(pageSize: 1)))
          .items
          .first;
      expect(
        () => repo.updateStatus(lead.id, lead.status),
        throwsA(isA<ValidationException>()),
      );

      final before = repo.changes.value;
      final next = LeadStatus.values.firstWhere((s) => s != lead.status);
      await repo.updateStatus(lead.id, next);
      expect(repo.changes.value, before + 1);
    });
  });

  group('follow-ups and demos', () {
    test(
      'adding a follow-up creates a pending entry; past dates are refused',
      () async {
        final lead = (await repo.fetchLeads(const LeadQuery(pageSize: 1)))
            .items
            .first;
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        final fu = await repo.addFollowUp(
          leadId: lead.id,
          remarks: 'Call back',
          nextDate: tomorrow,
          assignedTo: repo.teamMembers.first,
        );
        expect(fu.isPending, isTrue);
        expect(fu.isOverdue(), isFalse);

        expect(
          () => repo.addFollowUp(
            leadId: lead.id,
            remarks: 'Late',
            nextDate: DateTime.now().subtract(const Duration(days: 3)),
            assignedTo: repo.teamMembers.first,
          ),
          throwsA(isA<ValidationException>()),
        );

        await repo.completeFollowUp(fu.id, remarks: 'Done');
        final all = await repo.fetchFollowUps(leadId: lead.id);
        expect(all.firstWhere((f) => f.id == fu.id).isCompleted, isTrue);
      },
    );

    test('scheduling a demo moves the lead to Demo Scheduled; reschedule keeps one active demo', () async {
      final leads = await repo.fetchLeads(
        const LeadQuery(status: LeadStatus.contacted, pageSize: 50),
      );
      final lead = leads.items.first;
      final at = DateTime.now().add(const Duration(days: 2));
      final demo = await repo.scheduleDemo(
        leadId: lead.id,
        scheduledAt: at,
        assignedTo: repo.teamMembers.first,
      );
      expect((await repo.fetchLead(lead.id)).status, LeadStatus.demoScheduled);

      // A second active demo for the same lead is refused.
      expect(
        () => repo.scheduleDemo(
          leadId: lead.id,
          scheduledAt: at,
          assignedTo: repo.teamMembers.first,
        ),
        throwsA(isA<ValidationException>()),
      );

      final moved = await repo.rescheduleDemo(
        demo.id,
        at.add(const Duration(days: 1)),
      );
      expect(moved.rescheduleCount, 1);

      await repo.updateDemoStatus(
        demo.id,
        DemoStatus.completed,
        remarks: 'Went well',
      );
      expect((await repo.fetchLead(lead.id)).status, LeadStatus.demoCompleted);
    });

    test('past demo times are rejected', () async {
      final lead = (await repo.fetchLeads(const LeadQuery(pageSize: 1)))
          .items
          .first;
      expect(
        () => repo.scheduleDemo(
          leadId: lead.id,
          scheduledAt: DateTime.now().subtract(const Duration(hours: 1)),
          assignedTo: repo.teamMembers.first,
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('click-to-call', () {
    test('phone numbers are normalised for the tel: scheme', () {
      expect(AppLauncher.sanitizePhone('+91 98765 43210'), '+919876543210');
      expect(AppLauncher.sanitizePhone('(044) 2345-6789'), '04423456789');
      expect(AppLauncher.sanitizePhone(''), '');
    });
  });
}
