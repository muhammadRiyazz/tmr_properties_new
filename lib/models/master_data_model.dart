class MasterDataModel {
  final List<StatusMasterModel> statuses;
  final List<SourceMasterModel> sources;
  final List<CounselorMasterModel> counselors;

  MasterDataModel({
    this.statuses = const [],
    this.sources = const [],
    this.counselors = const [],
  });

  factory MasterDataModel.fromJson(Map<String, dynamic> json) {
    return MasterDataModel(
      statuses: (json['statuses'] as List<dynamic>?)
              ?.map((e) => StatusMasterModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      sources: (json['sources'] as List<dynamic>?)
              ?.map((e) => SourceMasterModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      counselors: (json['counselors'] as List<dynamic>?)
              ?.map((e) => CounselorMasterModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class StatusMasterModel {
  final String id;
  final String name;
  final String? counselorView;

  StatusMasterModel({
    required this.id,
    required this.name,
    this.counselorView,
  });

  factory StatusMasterModel.fromJson(Map<String, dynamic> json) {
    return StatusMasterModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      counselorView: json['councellor_view']?.toString() ?? json['counselor_view']?.toString(),
    );
  }
}

class SourceMasterModel {
  final String id;
  final String leadSource;

  SourceMasterModel({
    required this.id,
    required this.leadSource,
  });

  factory SourceMasterModel.fromJson(Map<String, dynamic> json) {
    return SourceMasterModel(
      id: json['id']?.toString() ?? '',
      leadSource: json['lead_source']?.toString() ?? '',
    );
  }
}

class CounselorMasterModel {
  final String id;
  final String staffId;
  final String username;
  final String firstName;
  final String lastName;
  final String empId;
  final bool isPresent;

  CounselorMasterModel({
    required this.id,
    required this.staffId,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.empId,
    this.isPresent = false,
  });

  String get displayName => '$firstName $lastName'.trim().isNotEmpty ? '$firstName $lastName'.trim() : username;

  factory CounselorMasterModel.fromJson(Map<String, dynamic> json) {
    return CounselorMasterModel(
      id: json['id']?.toString() ?? '',
      staffId: json['staff_id']?.toString() ?? json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      firstName: json['firstname']?.toString() ?? '',
      lastName: json['lastname']?.toString() ?? '',
      empId: json['emp_id']?.toString() ?? '',
      isPresent: json['is_present'] == true || json['is_present'] == 1 || json['is_present'] == '1',
    );
  }
}
