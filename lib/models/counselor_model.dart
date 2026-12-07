import '../core/utils/helpers.dart';

class CounselorModel {
  final int userId;
  final int staffId;
  final String name;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String phone;
  final String empId;
  final String? joiningDate;
  final int status;
  final bool isPresent;
  final String? attendanceStatus;
  final String? punchInTime;
  final String? lastPunchOut;
  final int totalLeads;
  final int closedLeads;
  final int todayCalls;
  final int activeLeads;

  CounselorModel({
    required this.userId,
    required this.staffId,
    required this.name,
    this.firstName,
    this.lastName,
    this.email,
    required this.phone,
    required this.empId,
    this.joiningDate,
    this.status = 1,
    this.isPresent = false,
    this.attendanceStatus,
    this.punchInTime,
    this.lastPunchOut,
    this.totalLeads = 0,
    this.closedLeads = 0,
    this.todayCalls = 0,
    this.activeLeads = 0,
  });

  factory CounselorModel.fromJson(Map<String, dynamic> json) {
    final isPres = json['is_present_today'] == true ||
        json['is_present_today'] == 1 ||
        json['is_present_today'] == '1' ||
        json['is_present'] == true ||
        json['is_present'] == 1 ||
        json['is_present'] == '1' ||
        (json['attendance_status']?.toString().toUpperCase() == 'PRESENT');

    final punchIn = Helpers.formatTo12Hour((json['first_punch_in'] ?? json['punch_in_time'])?.toString());
    final punchOut = Helpers.formatTo12Hour((json['last_punch_out'] ?? json['punch_out_time'])?.toString());

    final total = _parseInt(json['total_leads_count'] ?? json['total_leads']);
    final active = _parseInt(json['active_leads_count'] ?? json['active_leads'] ?? total);
    final closed = _parseInt(json['converted_leads_count'] ?? json['closed_leads']);

    return CounselorModel(
      userId: _parseInt(json['id'] ?? json['userId'] ?? json['user_id']),
      staffId: _parseInt(json['staff_id'] ?? json['staffId'] ?? json['id'] ?? json['userId']),
      name: json['name']?.toString() ??
          '${json['firstName'] ?? json['firstname'] ?? ''} ${json['lastName'] ?? json['lastname'] ?? ''}'.trim(),
      firstName: (json['firstName'] ?? json['firstname'])?.toString(),
      lastName: (json['lastName'] ?? json['lastname'])?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString() ?? '',
      empId: (json['emp_id'] ?? json['empId'] ?? json['id'])?.toString() ?? '',
      joiningDate: json['joining_date']?.toString(),
      status: _parseInt(json['status'], defaultVal: 1),
      isPresent: isPres,
      attendanceStatus: json['attendance_status']?.toString() ?? (isPres ? 'PRESENT' : 'ABSENT'),
      punchInTime: punchIn,
      lastPunchOut: punchOut,
      totalLeads: total,
      closedLeads: closed,
      todayCalls: _parseInt(json['today_calls']),
      activeLeads: active,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': userId,
      'staff_id': staffId,
      'name': name,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'emp_id': empId,
      'joining_date': joiningDate,
      'status': status,
      'is_present': isPresent,
      'attendance_status': attendanceStatus,
      'punch_in_time': punchInTime,
      'last_punch_out': lastPunchOut,
      'total_leads': totalLeads,
      'closed_leads': closedLeads,
      'today_calls': todayCalls,
      'active_leads': activeLeads,
    };
  }

  static int _parseInt(dynamic val, {int defaultVal = 0}) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '$defaultVal') ?? defaultVal;
  }
}
