/// CMS "Customer" (web: Sales > CRM > Customer). Field names follow
/// `/api/Customer/...`. A customer usually comes from a converted lead.
library;

import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/services/api/api_client.dart';

String? _s(dynamic v) {
  final t = v?.toString().trim();
  return (t == null || t.isEmpty || t == 'null') ? null : t;
}

DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

int? _n(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

/// The web sends customer dates as UTC ISO strings (`toISOString()`).
String _iso(DateTime? d) => d == null ? '' : d.toUtc().toIso8601String();

class CustomerAddress {
  const CustomerAddress({
    this.id = 0,
    this.type,
    this.address1,
    this.address2,
    this.city,
    this.state,
    this.country,
    this.pinCode,
  });

  final int id;
  final String? type;
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;
  final String? pinCode;

  String get oneLine => [
    address1,
    address2,
    city,
    state,
    country,
    pinCode,
  ].whereType<String>().join(', ');

  factory CustomerAddress.fromJson(Map<String, dynamic> j) => CustomerAddress(
    id: _n(j['customerAddressId']) ?? 0,
    type: _s(j['addressType']),
    address1: _s(j['address1']),
    address2: _s(j['address2']),
    city: _s(j['city']),
    state: _s(j['state']),
    country: _s(j['country']),
    pinCode: _s(j['pinCode']),
  );
}

/// A product the customer has bought (`customerProduct[]`).
class CustomerProduct {
  const CustomerProduct({
    this.id = 0,
    required this.productId,
    this.productName,
    this.planId,
    this.status,
    this.stageId,
    this.stageName,
    this.startDate,
    this.endDate,
    this.renewalDate,
    this.renewalAmount,
    this.billingCycle,
    this.version,
    this.deviceId,
    this.discontinuedDate,
    this.discontinuedReason,
  });

  final int id;
  final int productId;
  final String? productName;
  final int? planId;
  final String? status;
  final int? stageId;
  final String? stageName;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? renewalDate;
  final num? renewalAmount;
  final String? billingCycle;
  final String? version;
  final String? deviceId;
  final DateTime? discontinuedDate;
  final String? discontinuedReason;

  CustomerProduct copyWith({
    int? productId,
    String? productName,
    int? stageId,
    String? stageName,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    bool clearDates = false,
    String? billingCycle,
    String? version,
    String? deviceId,
    DateTime? renewalDate,
    num? renewalAmount,
    DateTime? discontinuedDate,
    String? discontinuedReason,
  }) => CustomerProduct(
    id: id,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    planId: planId,
    status: status ?? this.status,
    stageId: stageId ?? this.stageId,
    stageName: stageName ?? this.stageName,
    startDate: clearDates ? null : startDate ?? this.startDate,
    endDate: clearDates ? null : endDate ?? this.endDate,
    renewalDate: renewalDate ?? this.renewalDate,
    renewalAmount: renewalAmount ?? this.renewalAmount,
    billingCycle: billingCycle ?? this.billingCycle,
    version: version ?? this.version,
    deviceId: deviceId ?? this.deviceId,
    discontinuedDate: discontinuedDate ?? this.discontinuedDate,
    discontinuedReason: discontinuedReason ?? this.discontinuedReason,
  );

  factory CustomerProduct.fromJson(Map<String, dynamic> j) => CustomerProduct(
    id: _n(j['customerProductmapId']) ?? 0,
    productId: _n(j['productId']) ?? 0,
    productName: _s(j['productName']),
    planId: _n(j['planId']),
    status: _s(j['customerStatus']),
    stageId: _n(j['lifeCycleStageId']),
    stageName: _s(j['lifeCycleStageName']) ?? _s(j['lifeCycleStage']),
    startDate: _d(j['startDate']),
    endDate: _d(j['endDate']),
    renewalDate: _d(j['renewalDate']),
    renewalAmount: j['renewalAmount'] is num ? j['renewalAmount'] as num : null,
    billingCycle: _s(j['billingCycle']),
    version: _s(j['productVersion']),
    deviceId: _s(j['deviceId']),
    discontinuedDate: _d(j['discontinuedDate']),
    discontinuedReason: _s(j['discontinuedReason']),
  );
}

/// A document already attached on the web (shown read-only; kept on update).
class CustomerDocument {
  const CustomerDocument({
    this.id = 0,
    this.productId,
    this.type,
    this.fileName,
    this.filePath,
    this.expiryDate,
  });

  final int id;
  final int? productId;
  final String? type;
  final String? fileName;
  final String? filePath;
  final DateTime? expiryDate;

  factory CustomerDocument.fromJson(Map<String, dynamic> j) => CustomerDocument(
    id: _n(j['documentMapId']) ?? 0,
    productId: _n(j['productId']),
    type: _s(j['documentType']),
    fileName: _s(j['fileName']),
    filePath: _s(j['filePath']),
    expiryDate: _d(j['expiryDate']),
  );
}

/// A communication / follow-up on the customer (`customerFollowUp[]`).
class CustomerFollowUp {
  const CustomerFollowUp({
    this.id,
    this.communicationDate,
    this.communicationType,
    this.communicationTypeName,
    this.communicationNotes,
    this.subStage,
    this.subStageName,
    this.stageId,
    this.stageStartDate,
    this.stageEndDate,
    this.nextFollowUpDate,
    this.followUpStatus,
    this.followUpNotes,
    this.salesPersonId,
    this.createdByName,
  });

  final int? id;
  final DateTime? communicationDate;
  final int? communicationType;
  final String? communicationTypeName;
  final String? communicationNotes;
  final int? subStage;
  final String? subStageName;
  final int? stageId;
  final DateTime? stageStartDate;
  final DateTime? stageEndDate;
  final DateTime? nextFollowUpDate;
  final String? followUpStatus;
  final String? followUpNotes;
  final int? salesPersonId;
  final String? createdByName;

  factory CustomerFollowUp.fromJson(Map<String, dynamic> j) => CustomerFollowUp(
    id: _n(j['customerFollowUpId']),
    communicationDate: _d(j['communicationDate']),
    communicationType: _n(j['communicationType']),
    communicationTypeName: _s(j['communicationTypeName']),
    communicationNotes: _s(j['communicationNotes']),
    subStage: _n(j['subStage']),
    subStageName: _s(j['customerSubStageName']),
    stageId: _n(j['lifeCycleStageId']),
    stageStartDate: _d(j['stageStartDate']),
    stageEndDate: _d(j['stageEndDate']),
    nextFollowUpDate: _d(j['nextFollowUpDate']),
    followUpStatus: _s(j['followUpStatus']),
    followUpNotes: _s(j['followUpNotes']),
    salesPersonId: _n(j['salesPersonId']),
    createdByName: _s(j['createdByName']),
  );
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.code = '',
    this.email,
    this.phone,
    this.altPhone,
    this.companyName,
    this.companyType,
    this.panNo,
    this.aadharNo,
    this.gstNo,
    this.leadId,
    this.leadCode,
    this.leadGeneratedBy,
    this.convertedByUserId,
    this.convertedByName,
    this.active = true,
    this.createdDate,
    this.updatedDate,
    this.addresses = const [],
    this.products = const [],
    this.documents = const [],
    this.followUps = const [],
  });

  final int id;
  final String name;
  final String code;
  final String? email;
  final String? phone;
  final String? altPhone;
  final String? companyName;
  final String? companyType;
  final String? panNo;
  final String? aadharNo;
  final String? gstNo;
  final int? leadId;
  final String? leadCode;
  final String? leadGeneratedBy;
  final int? convertedByUserId;
  final String? convertedByName;
  final bool active;
  final DateTime? createdDate;
  final DateTime? updatedDate;
  final List<CustomerAddress> addresses;
  final List<CustomerProduct> products;
  final List<CustomerDocument> documents;
  final List<CustomerFollowUp> followUps;

  CustomerAddress? get address => addresses.isEmpty ? null : addresses.first;
  String? get city => address?.city;

  /// Latest stage the customer is in (web uses the last follow-up's stage,
  /// falling back to the product's).
  int? get stageId {
    for (final f in followUps.reversed) {
      if (f.stageId != null) return f.stageId;
    }
    for (final p in products.reversed) {
      if (p.stageId != null) return p.stageId;
    }
    return null;
  }

  /// Most recent communication that has notes (what the web list shows).
  CustomerFollowUp? get lastCommunication {
    final withNotes = followUps
        .where((f) => (f.communicationNotes ?? '').isNotEmpty)
        .toList();
    if (withNotes.isEmpty) return null;
    withNotes.sort(
      (a, b) => (b.communicationDate ?? DateTime(0)).compareTo(
        a.communicationDate ?? DateTime(0),
      ),
    );
    return withNotes.first;
  }

  factory Customer.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String k, T Function(Map<String, dynamic>) f) => [
      for (final e in (j[k] as List?) ?? const [])
        if (e is Map<String, dynamic> && e['isDelete'] != true) f(e),
    ];
    return Customer(
      id: _n(j['customerId']) ?? 0,
      name: _s(j['customerName']) ?? 'Customer',
      code: _s(j['customerCodeNo']) ?? '',
      email: _s(j['customerMailId']),
      phone: _s(j['customerPhoneNo']),
      altPhone: _s(j['customerAltPhoneNo']),
      companyName: _s(j['companyName']),
      companyType: _s(j['companyType']),
      panNo: _s(j['panNo']),
      aadharNo: _s(j['aadharNo']),
      gstNo: _s(j['gstNo']),
      leadId: _n(j['leadId']),
      leadCode: _s(j['leadCode']),
      leadGeneratedBy: _s(j['leadGeneratedBy']),
      convertedByUserId: _n(j['convertedByUserId']),
      convertedByName: _s(j['convertedByName']),
      active: j['status'] != false,
      // sic: the API spells it `cretedDate`.
      createdDate: _d(j['cretedDate'] ?? j['createdDate']),
      updatedDate: _d(j['updatedDate']),
      addresses: list('customerAddress', CustomerAddress.fromJson),
      products: list('customerProduct', CustomerProduct.fromJson),
      documents: list('customerDocument', CustomerDocument.fromJson),
      followUps: list('customerFollowUp', CustomerFollowUp.fromJson),
    );
  }
}

/// One comment in the customer's discussion thread.
class CustomerComment {
  const CustomerComment({
    required this.id,
    required this.text,
    this.author,
    this.date,
    this.ticketNo,
  });

  final int id;
  final String text;
  final String? author;
  final DateTime? date;
  final String? ticketNo;

  /// Tolerant: staging had no comments, so key names beyond `comment` are
  /// best guesses.
  factory CustomerComment.fromJson(Map<String, dynamic> j) => CustomerComment(
    id: _n(j['customerDiscussionId'] ?? j['discussionId'] ?? j['id']) ?? 0,
    text: _s(j['comment']) ?? '',
    author: _s(j['createdByName'] ?? j['userName'] ?? j['createdBy']),
    date: _d(j['createdDate'] ?? j['createdAt']),
    ticketNo: _s(j['ticketNo']),
  );
}

/// Pick-lists for the Customer screens.
class CustomerLookups {
  const CustomerLookups({
    this.stages = const [],
    this.products = const [],
    this.salesPeople = const [],
    this.companyTypes = const [],
    this.communicationTypes = const [],
    this.subStages = const [],
  });

  /// Life-cycle stages that apply to customers.
  final List<Lookup> stages;
  final List<Lookup> products;
  final List<SalesPerson> salesPeople;
  final List<Lookup> companyTypes;
  final List<Lookup> communicationTypes;
  final List<Lookup> subStages;

  String? stageName(int? id) {
    for (final s in stages) {
      if (s.id == id) return s.name;
    }
    return null;
  }
}

/// List filter, same keys as the web's Customer page.
/// A ready-made customer view the Sales Dashboard opens (the web passes the
/// same values in the route state).
class CustomerPreset {
  const CustomerPreset({
    required this.label,
    this.lifeCycleStages,
    this.paymentStatusIds,
    this.matchPaymentOrStage = false,
  });

  final String label;

  /// Comma-separated life cycle stage ids, e.g. "1,10".
  final String? lifeCycleStages;
  final List<int>? paymentStatusIds;
  final bool matchPaymentOrStage;
}

class CustomerFilter {
  const CustomerFilter({
    this.search = '',
    this.stageId,
    this.productId,
    this.city,
    this.convertedByUserId,
    this.from,
    this.to,
    this.preset,
  });

  final String search;
  final int? stageId;
  final int? productId;
  final String? city;
  final int? convertedByUserId;
  final DateTime? from;
  final DateTime? to;
  final CustomerPreset? preset;

  int get activeCount => [
    stageId,
    productId,
    city,
    convertedByUserId,
    from,
    preset,
  ].where((e) => e != null).length;

  CustomerFilter copyWith({
    String? search,
    Object? stageId = _keep,
    Object? productId = _keep,
    Object? city = _keep,
    Object? convertedByUserId = _keep,
    Object? from = _keep,
    Object? to = _keep,
    Object? preset = _keep,
  }) => CustomerFilter(
    search: search ?? this.search,
    stageId: identical(stageId, _keep) ? this.stageId : stageId as int?,
    productId: identical(productId, _keep) ? this.productId : productId as int?,
    city: identical(city, _keep) ? this.city : city as String?,
    convertedByUserId: identical(convertedByUserId, _keep)
        ? this.convertedByUserId
        : convertedByUserId as int?,
    from: identical(from, _keep) ? this.from : from as DateTime?,
    to: identical(to, _keep) ? this.to : to as DateTime?,
    preset: identical(preset, _keep) ? this.preset : preset as CustomerPreset?,
  );

  static const Object _keep = Object();

  static String? _day(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'search': search.trim(),
    'productId': productId,
    'fromDate': _day(from),
    'toDate': _day(to ?? from),
    'orderBy': null,
    'order': null,
    'getAll': false,
    'lifeCycleStages': stageId?.toString() ?? preset?.lifeCycleStages,
    'city': city,
    'convertedByUserId': convertedByUserId,
    'paymentStatusIds': preset?.paymentStatusIds?.join(','),
    'excludePaymentStatusIds': null,
    'excludeLifeCycleStages': null,
    'matchPaymentOrStage': preset?.matchPaymentOrStage ?? false,
  };
}

class CustomerPage {
  const CustomerPage({
    required this.customers,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<Customer> customers;
  final int total;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

/// One address row on the form. The first is the primary address.
class DraftAddress {
  DraftAddress({
    this.id = 0,
    this.type = '',
    this.country = '',
    this.state = '',
    this.city = '',
    this.address1 = '',
    this.address2 = '',
  });

  factory DraftAddress.from(CustomerAddress a) => DraftAddress(
    id: a.id,
    type: a.type ?? '',
    country: a.country ?? '',
    state: a.state ?? '',
    city: a.city ?? '',
    address1: a.address1 ?? '',
    address2: a.address2 ?? '',
  );

  int id;
  String type;
  String country;
  String state;
  String city;
  String address1;
  String address2;
}

/// One document row on the form: either already on the server ([filePath])
/// or a file picked on this device ([localPath], uploaded on save).
class DraftDocument {
  DraftDocument({
    this.id = 0,
    this.productId,
    this.type = '',
    this.fileName = '',
    this.expiryDate,
    this.filePath,
    this.localPath,
  });

  factory DraftDocument.from(CustomerDocument d) => DraftDocument(
    id: d.id,
    productId: d.productId,
    type: d.type ?? '',
    fileName: d.fileName ?? '',
    expiryDate: d.expiryDate,
    filePath: d.filePath,
  );

  int id;
  int? productId;
  String type;
  String fileName;
  DateTime? expiryDate;
  String? filePath;
  String? localPath;

  bool get hasFile =>
      (localPath ?? '').isNotEmpty || (filePath ?? '').isNotEmpty;
}

/// Document types the web offers.
const customerDocumentTypes = [
  'GST Certificate',
  'NDA',
  'MCA',
  'PAN Copy',
  'Agreement Copy',
  'Invoice Copy',
];

const billingCycles = ['Monthly', 'Quarterly', 'Half Yearly', 'Yearly'];
const addressTypes = ['Primary', 'Billing'];

/// Form model for create / edit. [toFields] builds the multipart body the
/// web sends to `Customer/createCustomer` / `Customer/UpdateCustomer`.
class CustomerDraft {
  CustomerDraft({
    this.id,
    this.code,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.altPhone = '',
    this.companyName = '',
    this.companyType = '',
    this.panNo = '',
    this.aadharNo = '',
    this.gstNo = '',
    this.active = true,
    String address1 = '',
    String address2 = '',
    String city = '',
    String state = '',
    String country = '',
    int addressId = 0,
    String addressType = '',
    List<DraftAddress>? addresses,
    this.convertedBy,
    this.leadId,
    this.leadCode,
    List<CustomerProduct>? products,
    List<DraftDocument>? documents,
    List<CustomerFollowUp>? followUps,
  }) : addresses =
           addresses ??
           [
             DraftAddress(
               id: addressId,
               type: addressType,
               country: country,
               state: state,
               city: city,
               address1: address1,
               address2: address2,
             ),
           ],
       products = products ?? [],
       documents = documents ?? [],
       followUps = followUps ?? [];

  int? id;
  String? code;
  String name;
  String email;
  String phone;
  String altPhone;
  String companyName;
  String companyType;
  String panNo;
  String aadharNo;
  String gstNo;
  bool active;

  /// First entry is the primary address.
  final List<DraftAddress> addresses;
  DraftAddress get _primary => addresses.first;
  String get address1 => _primary.address1;
  set address1(String v) => _primary.address1 = v;
  String get address2 => _primary.address2;
  set address2(String v) => _primary.address2 = v;
  String get city => _primary.city;
  set city(String v) => _primary.city = v;
  String get state => _primary.state;
  set state(String v) => _primary.state = v;
  String get country => _primary.country;
  set country(String v) => _primary.country = v;
  String get addressType => _primary.type;
  set addressType(String v) => _primary.type = v;

  /// Who converted the lead; only sent on create.
  SalesPerson? convertedBy;

  /// Set when created from a lead ("Convert into customer").
  int? leadId;
  String? leadCode;

  final List<CustomerProduct> products;
  final List<DraftDocument> documents;
  final List<CustomerFollowUp> followUps;

  bool get isEdit => id != null;

  factory CustomerDraft.fromCustomer(Customer c) => CustomerDraft(
    id: c.id,
    code: c.code,
    name: c.name,
    email: c.email ?? '',
    phone: c.phone ?? '',
    altPhone: c.altPhone ?? '',
    companyName: c.companyName ?? '',
    companyType: c.companyType ?? '',
    panNo: c.panNo ?? '',
    aadharNo: c.aadharNo ?? '',
    gstNo: c.gstNo ?? '',
    active: c.active,
    addresses: c.addresses.isEmpty
        ? null
        : [for (final a in c.addresses) DraftAddress.from(a)],
    leadId: c.leadId,
    leadCode: c.leadCode,
    products: [...c.products],
    documents: [for (final d in c.documents) DraftDocument.from(d)],
    followUps: [...c.followUps],
  );

  /// "Convert into customer": prefill from the lead, as the web does
  /// (products, address, contact details; status Active).
  factory CustomerDraft.fromLead(CrmLead l, {SalesPerson? convertedBy}) =>
      CustomerDraft(
        name: l.contactPerson ?? l.name,
        email: l.email ?? '',
        phone: l.phone ?? '',
        companyName: l.name,
        companyType: l.companyType ?? '',
        city: l.city ?? '',
        state: l.state ?? '',
        country: l.country ?? '',
        leadId: l.id,
        leadCode: l.code,
        convertedBy: convertedBy,
        products: [
          for (final p in l.products)
            CustomerProduct(
              productId: p.productId,
              productName: p.name,
              status: 'Active',
            ),
        ],
      );

  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  String? get nameError =>
      name.trim().isEmpty ? 'Customer name is required' : null;

  String? get phoneError {
    final n = phone.replaceAll(RegExp(r'\D'), '');
    if (n.isEmpty) return 'Mobile number is required';
    return n.length < 10 ? 'Mobile number must be 10 digits' : null;
  }

  String? get emailError {
    final e = email.trim();
    if (e.isEmpty) return 'Email is required';
    return _emailRe.hasMatch(e) ? null : 'Enter a valid email';
  }

  String? get companyError =>
      companyName.trim().isEmpty ? 'Company name is required' : null;

  /// PAN: 5 letters, 4 digits, 1 letter. GST: 15 characters. Aadhaar: 12 digits.
  String? get panError {
    final v = panNo.trim();
    if (v.isEmpty) return null;
    return RegExp(r'^[A-Za-z]{5}[0-9]{4}[A-Za-z]$').hasMatch(v)
        ? null
        : 'PAN looks like ABCDE1234F';
  }

  String? get aadharError {
    final v = aadharNo.replaceAll(RegExp(r'\D'), '');
    return v.isEmpty || v.length == 12 ? null : 'Aadhaar must be 12 digits';
  }

  String? get gstError {
    final v = gstNo.trim();
    return v.isEmpty || v.length == 15 ? null : 'GST must be 15 characters';
  }

  String? get firstError =>
      nameError ??
      emailError ??
      phoneError ??
      companyError ??
      panError ??
      aadharError ??
      gstError;

  /// Files picked on this device, sent with the form.
  List<UploadFile> toFiles() => [
    for (var i = 0; i < documents.length; i++)
      if ((documents[i].localPath ?? '').isNotEmpty)
        UploadFile(
          // The web sends a new file as `.File` when editing and as
          // `.FilePath` when creating.
          isEdit
              ? 'customerDocument[$i].File'
              : 'customerDocument[$i].FilePath',
          documents[i].localPath!,
          fileName: documents[i].fileName.isEmpty
              ? null
              : documents[i].fileName,
        ),
  ];

  Map<String, String> toFields() {
    final f = <String, String>{
      'customerName': name.trim(),
      'customerMailId': email.trim(),
      'customerPhoneNo': phone.replaceAll(RegExp(r'\D'), ''),
      'customerAltPhoneNo': altPhone.replaceAll(RegExp(r'\D'), ''),
      'panNo': panNo.trim(),
      'aadharNo': aadharNo.replaceAll(RegExp(r'\D'), ''),
      'gstNo': gstNo.trim(),
      'companyType': companyType.trim(),
      'companyName': companyName.trim(),
      'status': '$active',
    };
    if (leadId != null || leadCode != null) {
      f['leadId'] = '${leadId ?? ''}';
      f['leadCode'] = leadCode ?? '';
    }
    if (!isEdit) {
      if (convertedBy != null) {
        f['convertedByUserId'] = '${convertedBy!.id}';
      }
      f['convertedByName'] = convertedBy?.userName ?? '';
    }
    for (var i = 0; i < addresses.length; i++) {
      final a = addresses[i];
      f['customerAddress[$i].addressType'] = a.type;
      f['customerAddress[$i].country'] = a.country.trim();
      f['customerAddress[$i].state'] = a.state.trim();
      f['customerAddress[$i].city'] = a.city.trim();
      f['customerAddress[$i].address1'] = a.address1.trim();
      f['customerAddress[$i].address2'] = a.address2.trim();
      f['customerAddress[$i].customerAddressId'] = '${a.id}';
    }

    // Existing documents are re-sent by path so an update does not drop them.
    for (var i = 0; i < documents.length; i++) {
      final d = documents[i];
      f['customerDocument[$i].productId'] = '${d.productId ?? ''}';
      f['customerDocument[$i].documentType'] = d.type;
      f['customerDocument[$i].fileName'] = d.fileName;
      f['customerDocument[$i].expiryDate'] = _iso(d.expiryDate);
      f['customerDocument[$i].documentMapId'] = '${d.id}';
      if ((d.localPath ?? '').isEmpty) {
        f['customerDocument[$i].FilePath'] = d.filePath ?? '';
      }
    }

    // Web: the product's stage is the latest follow-up stage when there is one.
    final latestStage = followUps.reversed
        .map((e) => e.stageId)
        .firstWhere((e) => e != null, orElse: () => null);
    for (var i = 0; i < products.length; i++) {
      final p = products[i];
      f['customerProduct[$i].productId'] = '${p.productId}';
      f['customerProduct[$i].planId'] = '${p.planId ?? ''}';
      f['customerProduct[$i].customerStatus'] = p.status ?? '';
      f['customerProduct[$i].lifeCycleStage'] = p.stageName ?? '';
      f['customerProduct[$i].lifeCycleStageId'] =
          '${latestStage ?? p.stageId ?? ''}';
      f['customerProduct[$i].startDate'] = _iso(p.startDate);
      f['customerProduct[$i].endDate'] = _iso(p.endDate);
      f['customerProduct[$i].billingCycle'] = p.billingCycle ?? '';
      f['customerProduct[$i].productVersion'] = p.version ?? '';
      f['customerProduct[$i].deviceId'] = p.deviceId ?? '';
      f['customerProduct[$i].renewalDate'] = _iso(p.renewalDate);
      f['customerProduct[$i].renewalAmount'] =
          p.renewalAmount?.toString() ?? '';
      f['customerProduct[$i].discontinuedDate'] = _iso(p.discontinuedDate);
      f['customerProduct[$i].discontinuedReason'] = p.discontinuedReason ?? '';
      f['customerProduct[$i].customerProductmapId'] = '${p.id}';
    }

    for (var i = 0; i < followUps.length; i++) {
      final u = followUps[i];
      if (isEdit && u.id != null) {
        f['customerFollowUp[$i].customerFollowUpId'] = '${u.id}';
      }
      f['customerFollowUp[$i].customerId'] = '${id ?? 0}';
      f['customerFollowUp[$i].communicationDate'] = _iso(u.communicationDate);
      f['customerFollowUp[$i].nextFollowUpDate'] = _iso(u.nextFollowUpDate);
      f['customerFollowUp[$i].lastFollowUpDate'] = _iso(DateTime.now());
      f['customerFollowUp[$i].communicationType'] =
          '${u.communicationType ?? ''}';
      f['customerFollowUp[$i].communicationNotes'] = u.communicationNotes ?? '';
      f['customerFollowUp[$i].subStage'] = '${u.subStage ?? ''}';
      f['customerFollowUp[$i].lifeCycleStageId'] = '${u.stageId ?? ''}';
      f['customerFollowUp[$i].stageStartDate'] = _iso(u.stageStartDate);
      f['customerFollowUp[$i].stageEndDate'] = _iso(u.stageEndDate);
      f['customerFollowUp[$i].followUpStatus'] = u.followUpStatus ?? '';
      f['customerFollowUp[$i].followUpNotes'] = u.followUpNotes ?? '';
      f['customerFollowUp[$i].salesPersonId'] = '${u.salesPersonId ?? ''}';
    }

    if (isEdit) f['customerId'] = '$id';
    return f;
  }
}

/// One audit-trail row from `Customer/History/{id}`.
class CustomerHistoryEntry {
  const CustomerHistoryEntry({
    required this.action,
    this.entityType,
    this.entityId,
    this.fieldName,
    this.oldValue,
    this.newValue,
    this.summary,
    this.changedDate,
    this.changedBy,
  });

  final String action;
  final String? entityType;
  final String? entityId;
  final String? fieldName;
  final String? oldValue;
  final String? newValue;
  final String? summary;
  final DateTime? changedDate;
  final String? changedBy;

  factory CustomerHistoryEntry.fromJson(Map<String, dynamic> j) =>
      CustomerHistoryEntry(
        action: _s(j['action']) ?? 'Change',
        entityType: _s(j['entityType']),
        entityId: _s(j['entityId']),
        fieldName: _s(j['fieldName']),
        oldValue: _s(j['oldValue']),
        newValue: _s(j['newValue']),
        summary: _s(j['summary']),
        changedDate: _d(j['changedDate']),
        changedBy: _s(j['changedByName']) ?? _s(j['changedBy']),
      );
}
