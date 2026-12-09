import 'package:cms/data/models/meta_lead/lead_status.dart';

class MetaLead {
  const MetaLead({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.rooms,
    required this.properties,
    required this.needDemo,
    required this.status,
    required this.location,
    required this.source,
    required this.campaignName,
    required this.adSetName,
    required this.adName,
    required this.createdAt,
    this.assignedTo,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final int rooms;
  final int properties;
  final bool needDemo;
  final LeadStatus status;
  final String location;
  final String source;
  final String campaignName;
  final String adSetName;
  final String adName;
  final DateTime createdAt;
  final String? assignedTo;

  MetaLead copyWith({
    String? name,
    String? email,
    String? phone,
    int? rooms,
    int? properties,
    bool? needDemo,
    LeadStatus? status,
    String? location,
    String? assignedTo,
  }) => MetaLead(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    rooms: rooms ?? this.rooms,
    properties: properties ?? this.properties,
    needDemo: needDemo ?? this.needDemo,
    status: status ?? this.status,
    location: location ?? this.location,
    source: source,
    campaignName: campaignName,
    adSetName: adSetName,
    adName: adName,
    createdAt: createdAt,
    assignedTo: assignedTo ?? this.assignedTo,
  );

  factory MetaLead.fromJson(Map<String, dynamic> json) => MetaLead(
    id: json['id'].toString(),
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    rooms: (json['rooms'] as num?)?.toInt() ?? 0,
    properties: (json['properties'] as num?)?.toInt() ?? 0,
    needDemo: json['needDemo'] as bool? ?? false,
    status: LeadStatus.fromName(json['status'] as String?),
    location: json['location'] as String? ?? '',
    source: json['source'] as String? ?? '',
    campaignName: json['campaignName'] as String? ?? '',
    adSetName: json['adSetName'] as String? ?? '',
    adName: json['adName'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    assignedTo: json['assignedTo'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'rooms': rooms,
    'properties': properties,
    'needDemo': needDemo,
    'status': status.name,
    'location': location,
    'source': source,
    'campaignName': campaignName,
    'adSetName': adSetName,
    'adName': adName,
    'createdAt': createdAt.toIso8601String(),
    'assignedTo': assignedTo,
  };
}
