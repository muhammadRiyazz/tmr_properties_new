import 'attendance_model.dart';

class UserModel {
  final int userId;
  final int staffId;
  final String userName;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String empId;
  final String role; // 'counselor_manager', 'counselor', 'Counselor Manager', 'Counselor'
  final dynamic userUnder; // 1912 for Counselor Manager, 510 for Counselor
  final String? joiningDate;
  final bool isPresent;
  final bool? isManagerFlag;
  final bool? isCounselorFlag;
  final int? assignedManagerId;
  final String? assignedManagerName;
  final ManagerInfo? managerInfo;
  final AttendanceStatusModel? attendanceStatus;
  final String? token;

  UserModel({
    required this.userId,
    required this.staffId,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.empId,
    required this.role,
    this.userUnder,
    this.joiningDate,
    this.isPresent = false,
    this.isManagerFlag,
    this.isCounselorFlag,
    this.assignedManagerId,
    this.assignedManagerName,
    this.managerInfo,
    this.attendanceStatus,
    this.token,
  });

  bool get isManager {
    if (isManagerFlag == true) return true;
    final code = _parseInt(userUnder);
    if (code == 1912) return true;
    final r = role.toLowerCase().replaceAll(' ', '_');
    return r == 'counselor_manager' || r == 'manager';
  }

  bool get isCounselor {
    if (isCounselorFlag == true) return true;
    final code = _parseInt(userUnder);
    if (code == 510) return true;
    final r = role.toLowerCase().replaceAll(' ', '_');
    return r == 'counselor';
  }

  String get fullName {
    final combined = '$firstName $lastName'.trim();
    if (combined.isNotEmpty) return combined;
    return userName;
  }

  factory UserModel.fromJson(Map<String, dynamic> json, {String? token}) {
    // If response wrapped user in 'user' object:
    final userMap = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : json;

    final tokenVal = token ?? json['token']?.toString() ?? userMap['token']?.toString();

    AttendanceStatusModel? attStatus;
    if (json['attendance_status'] != null && json['attendance_status'] is Map<String, dynamic>) {
      attStatus = AttendanceStatusModel.fromJson(json['attendance_status'] as Map<String, dynamic>);
    }

    final parsedUserUnder = userMap['user_under'] ?? json['user_under'];
    final parsedIsManager = userMap['is_manager'] ?? json['is_manager'];
    final parsedIsCounselor = userMap['is_counselor'] ?? json['is_counselor'];

    return UserModel(
      userId: _parseInt(userMap['userId'] ?? userMap['id'] ?? userMap['user_id']),
      staffId: _parseInt(userMap['staffId'] ?? userMap['staff_id'] ?? userMap['id'] ?? userMap['user_id']),
      userName: userMap['userName']?.toString() ?? userMap['username']?.toString() ?? '',
      firstName: userMap['firstName']?.toString() ?? userMap['firstname']?.toString() ?? '',
      lastName: userMap['lastName']?.toString() ?? userMap['lastname']?.toString() ?? '',
      email: userMap['email']?.toString() ?? '',
      phone: userMap['phone']?.toString() ?? '',
      empId: (userMap['emp_id'] ?? userMap['empId'])?.toString() ?? '',
      role: userMap['role_name']?.toString() ?? userMap['role']?.toString() ?? 'counselor',
      userUnder: parsedUserUnder,
      joiningDate: userMap['joining_date']?.toString(),
      isPresent: userMap['is_present'] == true ||
          userMap['is_present'] == 1 ||
          userMap['is_present'] == '1' ||
          (attStatus?.isPunchedIn ?? false),
      isManagerFlag: parsedIsManager is bool
          ? parsedIsManager
          : (parsedIsManager == 1 || parsedIsManager == '1'),
      isCounselorFlag: parsedIsCounselor is bool
          ? parsedIsCounselor
          : (parsedIsCounselor == 1 || parsedIsCounselor == '1'),
      assignedManagerId: (userMap['assigned_manager_id'] ?? userMap['manager_id']) != null
          ? _parseInt(userMap['assigned_manager_id'] ?? userMap['manager_id'])
          : null,
      assignedManagerName: (userMap['assigned_manager_name'] ?? userMap['manager_name'])?.toString(),
      managerInfo: userMap['manager_info'] != null && userMap['manager_info'] is Map<String, dynamic>
          ? ManagerInfo.fromJson(userMap['manager_info'] as Map<String, dynamic>)
          : null,
      attendanceStatus: attStatus,
      token: tokenVal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'staffId': staffId,
      'userName': userName,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'emp_id': empId,
      'role': role,
      'user_under': userUnder,
      'joining_date': joiningDate,
      'is_present': isPresent,
      'is_manager': isManager,
      'is_counselor': isCounselor,
      'assigned_manager_id': assignedManagerId,
      'assigned_manager_name': assignedManagerName,
      'manager_info': managerInfo?.toJson(),
      'token': token,
    };
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class ManagerInfo {
  final int managerId;
  final String managerName;
  final String managerPhone;
  final String managerEmail;

  ManagerInfo({
    required this.managerId,
    required this.managerName,
    required this.managerPhone,
    required this.managerEmail,
  });

  factory ManagerInfo.fromJson(Map<String, dynamic> json) {
    return ManagerInfo(
      managerId: json['manager_id'] is int
          ? json['manager_id']
          : int.tryParse(json['manager_id']?.toString() ?? '0') ?? 0,
      managerName: json['manager_name']?.toString() ?? '',
      managerPhone: json['manager_phone']?.toString() ?? '',
      managerEmail: json['manager_email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'manager_id': managerId,
      'manager_name': managerName,
      'manager_phone': managerPhone,
      'manager_email': managerEmail,
    };
  }
}
