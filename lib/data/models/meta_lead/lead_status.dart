/// The seven stages a Meta lead moves through.
enum LeadStatus {
  newLead('New'),
  contacted('Contacted'),
  followUpRequired('Follow-up Required'),
  demoScheduled('Demo Scheduled'),
  demoCompleted('Demo Completed'),
  converted('Converted'),
  lost('Lost');

  const LeadStatus(this.label);
  final String label;

  static LeadStatus fromName(String? name) => LeadStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => LeadStatus.newLead,
  );
}

enum DemoStatus {
  scheduled('Scheduled'),
  completed('Completed'),
  cancelled('Cancelled');

  const DemoStatus(this.label);
  final String label;

  static DemoStatus fromName(String? name) => DemoStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => DemoStatus.scheduled,
  );
}
