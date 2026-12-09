import 'dart:math';

import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';

/// Placeholder data used until the Meta Lead API is available.
///
/// Dates are generated relative to "now" so the dashboard filters (Today /
/// This Week / This Month) and the overdue / upcoming sections always have
/// something meaningful to show. Delete this file once the real API is wired.
class DummyLeadStore {
  DummyLeadStore({
    required this.leads,
    required this.followUps,
    required this.demos,
    required this.history,
    required this.sequence,
  });

  final List<MetaLead> leads;
  final List<LeadFollowUp> followUps;
  final List<LeadDemo> demos;
  final List<LeadStatusHistory> history;
  final int sequence;
}

class MetaLeadDummyData {
  MetaLeadDummyData._();

  static const List<String> team = [
    'Priya Sharma',
    'Arun Kumar',
    'Divya Nair',
    'Karthik Raj',
    'CMS Admin',
  ];

  static const _firstNames = [
    'Rahul',
    'Ananya',
    'Vikram',
    'Sneha',
    'Aditya',
    'Meera',
    'Rohan',
    'Kavya',
    'Siddharth',
    'Pooja',
    'Manoj',
    'Lakshmi',
    'Imran',
    'Neha',
    'Suresh',
    'Deepa',
    'Faisal',
    'Ritu',
    'Gopal',
    'Tanvi',
    'Naveen',
    'Isha',
    'Harish',
    'Shruti',
  ];
  static const _lastNames = [
    'Mehta',
    'Iyer',
    'Singh',
    'Reddy',
    'Kapoor',
    'Nair',
    'Gupta',
    'Menon',
    'Sharma',
    'Patel',
    'Verma',
    'Pillai',
    'Khan',
    'Joshi',
    'Rao',
    'Bose',
    'Das',
    'Malhotra',
  ];
  static const _hotelDomains = [
    'grandvista.in',
    'seaview-resorts.com',
    'hotelsunrise.co.in',
    'palmgrove.in',
    'heritageinns.com',
    'lakeside-stay.in',
    'urbannest.co',
    'royalorchid.in',
    'bluelagoon.stays',
    'hilltopretreat.in',
  ];
  static const _locations = [
    'Chennai',
    'Bengaluru',
    'Mumbai',
    'Delhi',
    'Hyderabad',
    'Kochi',
    'Pune',
    'Goa',
    'Jaipur',
    'Kolkata',
    'Coimbatore',
    'Ahmedabad',
  ];
  static const _campaigns = [
    (
      'Hotel PMS – Summer Launch',
      ['Hoteliers 25-55 IN', 'Boutique Stays Lookalike'],
      ['Video Walkthrough', 'Carousel Features'],
    ),
    (
      'Channel Manager Demo Drive',
      ['OTA Dependent Properties', 'Resort Owners'],
      ['Static Offer', 'Customer Story'],
    ),
    (
      'Front Desk Automation',
      ['Front Office Managers', 'Chain Hotels'],
      ['Reel – Check-in in 30s', 'Carousel Features'],
    ),
    (
      'Resort Revenue Booster',
      ['Revenue Managers', 'Homestay Owners'],
      ['Video Walkthrough', 'Static Offer'],
    ),
  ];
  static const _sources = ['Facebook', 'Instagram'];

  static const _followUpNotes = [
    'Called, asked to ring back after lunch.',
    'Shared brochure and pricing on WhatsApp.',
    'Wants to discuss with the owner before the demo.',
    'Interested in channel manager integration, sent details.',
    'Requested a quote for multiple properties.',
    'Left a voicemail, will retry tomorrow.',
    'Confirmed interest, needs a weekend slot.',
  ];

  static const _statusWeights = <LeadStatus, int>{
    LeadStatus.newLead: 14,
    LeadStatus.contacted: 18,
    LeadStatus.followUpRequired: 17,
    LeadStatus.demoScheduled: 12,
    LeadStatus.demoCompleted: 12,
    LeadStatus.converted: 15,
    LeadStatus.lost: 12,
  };

  static DummyLeadStore generate({DateTime? now, int count = 64}) {
    final n = now ?? DateTime.now();
    final rnd = Random(7);
    final today = DateTime(n.year, n.month, n.day);

    final leads = <MetaLead>[];
    final followUps = <LeadFollowUp>[];
    final demos = <LeadDemo>[];
    final history = <LeadStatusHistory>[];
    var seq = 1;
    String nextId(String p) => '$p${seq++}';

    T pick<T>(List<T> l) => l[rnd.nextInt(l.length)];

    LeadStatus pickStatus(int i, int ageDays) {
      // The newest leads cover every status so "Today / This Week / This
      // Month" always show a colourful, realistic mix.
      const recent = [
        LeadStatus.newLead,
        LeadStatus.newLead,
        LeadStatus.contacted,
        LeadStatus.followUpRequired,
        LeadStatus.demoScheduled,
        LeadStatus.contacted,
        LeadStatus.demoCompleted,
        LeadStatus.converted,
        LeadStatus.followUpRequired,
        LeadStatus.demoScheduled,
        LeadStatus.lost,
        LeadStatus.newLead,
      ];
      if (i < recent.length) return recent[i];
      final bag = <LeadStatus>[];
      _statusWeights.forEach((s, w) {
        if (s == LeadStatus.newLead && ageDays > 21) return;
        bag.addAll(List.filled(w, s));
      });
      return pick(bag);
    }

    for (var i = 0; i < count; i++) {
      // ---- created date --------------------------------------------------
      late DateTime created;
      if (i < 3) {
        final cap = max(1, n.hour * 60 + n.minute - 1);
        created = today.add(Duration(minutes: min(cap, 20 + i * 35)));
      } else if (i < 10) {
        created = today
            .subtract(Duration(days: 1 + rnd.nextInt(6)))
            .add(
              Duration(hours: 8 + rnd.nextInt(10), minutes: rnd.nextInt(60)),
            );
      } else {
        created = today
            .subtract(Duration(days: 7 + (i - 10) * 3 + rnd.nextInt(3)))
            .add(
              Duration(hours: 8 + rnd.nextInt(10), minutes: rnd.nextInt(60)),
            );
      }
      final ageDays = today
          .difference(DateTime(created.year, created.month, created.day))
          .inDays;
      final status = pickStatus(i, ageDays);

      // ---- lead ----------------------------------------------------------
      final first = pick(_firstNames);
      final last = pick(_lastNames);
      final campaign = pick(_campaigns);
      final needDemo = switch (status) {
        LeadStatus.demoScheduled ||
        LeadStatus.demoCompleted ||
        LeadStatus.converted => true,
        _ => rnd.nextInt(100) < 55,
      };
      final digits =
          '${6 + rnd.nextInt(4)}${List.generate(9, (_) => rnd.nextInt(10)).join()}';
      final lead = MetaLead(
        id: 'L${1000 + i}',
        name: '$first $last',
        email:
            '${first.toLowerCase()}.${last.toLowerCase()}@${pick(_hotelDomains)}',
        phone: '+91 ${digits.substring(0, 5)} ${digits.substring(5)}',
        rooms: 8 + rnd.nextInt(240),
        properties: 1 + rnd.nextInt(10),
        needDemo: needDemo,
        status: status,
        location: pick(_locations),
        source: pick(_sources),
        campaignName: campaign.$1,
        adSetName: pick(campaign.$2),
        adName: pick(campaign.$3),
        createdAt: created,
        assignedTo: pick(team),
      );
      leads.add(lead);

      // ---- status history ------------------------------------------------
      final path = _pathTo(status, rnd);
      final span = n.difference(created);
      history.add(
        LeadStatusHistory(
          id: nextId('H'),
          leadId: lead.id,
          fromStatus: null,
          toStatus: LeadStatus.newLead,
          changedAt: created,
          changedBy: 'Meta Lead Ads',
          remarks: 'Lead captured from ${lead.source} lead form.',
        ),
      );
      for (var s = 1; s < path.length; s++) {
        final at = created.add(span * (s / path.length) * 0.9);
        history.add(
          LeadStatusHistory(
            id: nextId('H'),
            leadId: lead.id,
            fromStatus: path[s - 1],
            toStatus: path[s],
            changedAt: at,
            changedBy: lead.assignedTo ?? team.first,
            remarks: _transitionNote(path[s]),
          ),
        );
      }

      // ---- follow-ups ----------------------------------------------------
      DateTime offset(int days) => today.add(Duration(days: days));
      LeadFollowUp fu({
        required DateTime? next,
        required bool done,
        int hoursAfterCreate = 3,
      }) {
        final at = created.add(
          Duration(hours: hoursAfterCreate + rnd.nextInt(20)),
        );
        final createdAt = at.isAfter(n) ? created : at;
        return LeadFollowUp(
          id: nextId('F'),
          leadId: lead.id,
          leadName: lead.name,
          remarks: pick(_followUpNotes),
          createdAt: createdAt,
          createdBy: lead.assignedTo ?? team.first,
          assignedTo: lead.assignedTo ?? team.first,
          nextFollowUpDate: next,
          isCompleted: done,
          completedAt: done ? createdAt.add(const Duration(days: 1)) : null,
          completionRemarks: done
              ? 'Spoke to the contact, outcome noted.'
              : null,
        );
      }

      switch (status) {
        case LeadStatus.followUpRequired:
          if (ageDays > 5) {
            followUps.add(fu(next: offset(-(ageDays ~/ 3)), done: true));
          }
          followUps.add(
            fu(
              next: offset(rnd.nextInt(11) - 4),
              done: false,
              hoursAfterCreate: 30,
            ),
          );
        case LeadStatus.contacted:
          if (rnd.nextBool()) {
            followUps.add(fu(next: offset(1 + rnd.nextInt(5)), done: false));
          }
        case LeadStatus.demoCompleted:
          followUps.add(fu(next: offset(-(1 + rnd.nextInt(3))), done: true));
          if (rnd.nextInt(100) < 40) {
            followUps.add(
              fu(
                next: offset(rnd.nextInt(4)),
                done: false,
                hoursAfterCreate: 48,
              ),
            );
          }
        case LeadStatus.converted || LeadStatus.lost:
          followUps.add(fu(next: null, done: true));
        default:
          break;
      }

      // ---- demos ---------------------------------------------------------
      LeadDemo demo(
        DemoStatus st,
        DateTime at, {
        int resched = 0,
        String remarks = '',
      }) => LeadDemo(
        id: nextId('D'),
        leadId: lead.id,
        leadName: lead.name,
        leadLocation: lead.location,
        scheduledAt: at,
        status: st,
        assignedTo: lead.assignedTo ?? team.first,
        createdAt: created.add(const Duration(hours: 2)),
        remarks: remarks,
        rescheduleCount: resched,
      );

      DateTime slot(int dayOffset) => DateTime(
        today.year,
        today.month,
        today.day + dayOffset,
        10 + rnd.nextInt(8),
        rnd.nextBool() ? 0 : 30,
      );

      switch (status) {
        case LeadStatus.demoScheduled:
          // Always in the future so it shows up under "Upcoming".
          var at = slot(rnd.nextInt(10));
          if (!at.isAfter(n)) at = slot(1);
          demos.add(
            demo(
              DemoStatus.scheduled,
              at,
              resched: rnd.nextInt(4) == 0 ? 1 : 0,
              remarks: 'Walkthrough of PMS, booking engine and reports.',
            ),
          );
        case LeadStatus.demoCompleted || LeadStatus.converted:
          if (status == LeadStatus.demoCompleted || rnd.nextInt(100) < 75) {
            final hours = (n.difference(created).inHours * 0.5).floor().clamp(
              1,
              72,
            );
            demos.add(
              demo(
                DemoStatus.completed,
                created.add(Duration(hours: hours)),
                remarks: 'Demo completed, contact liked the reporting module.',
              ),
            );
          }
        case LeadStatus.lost:
          if (rnd.nextInt(100) < 25) {
            demos.add(
              demo(
                DemoStatus.cancelled,
                created.add(const Duration(days: 2)),
                remarks: 'Cancelled – went with another vendor.',
              ),
            );
          }
        default:
          break;
      }
    }

    leads.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return DummyLeadStore(
      leads: leads,
      followUps: followUps,
      demos: demos,
      history: history,
      sequence: seq,
    );
  }

  static List<LeadStatus> _pathTo(LeadStatus target, Random rnd) {
    switch (target) {
      case LeadStatus.newLead:
        return [LeadStatus.newLead];
      case LeadStatus.contacted:
        return [LeadStatus.newLead, LeadStatus.contacted];
      case LeadStatus.followUpRequired:
        return [
          LeadStatus.newLead,
          LeadStatus.contacted,
          LeadStatus.followUpRequired,
        ];
      case LeadStatus.demoScheduled:
        return [
          LeadStatus.newLead,
          LeadStatus.contacted,
          LeadStatus.demoScheduled,
        ];
      case LeadStatus.demoCompleted:
        return [
          LeadStatus.newLead,
          LeadStatus.contacted,
          LeadStatus.demoScheduled,
          LeadStatus.demoCompleted,
        ];
      case LeadStatus.converted:
        return [
          LeadStatus.newLead,
          LeadStatus.contacted,
          LeadStatus.demoScheduled,
          LeadStatus.demoCompleted,
          LeadStatus.converted,
        ];
      case LeadStatus.lost:
        return [LeadStatus.newLead, LeadStatus.contacted, LeadStatus.lost];
    }
  }

  static String _transitionNote(LeadStatus to) {
    switch (to) {
      case LeadStatus.contacted:
        return 'Reached the contact over phone.';
      case LeadStatus.followUpRequired:
        return 'Needs another call to move forward.';
      case LeadStatus.demoScheduled:
        return 'Demo slot agreed with the contact.';
      case LeadStatus.demoCompleted:
        return 'Demo delivered successfully.';
      case LeadStatus.converted:
        return 'Contract signed.';
      case LeadStatus.lost:
        return 'Not interested at the moment.';
      case LeadStatus.newLead:
        return '';
    }
  }
}
