import '../core/utils/helpers.dart';

class PunchLogItem {
  final int id;
  final String type; // PUNCH_IN or PUNCH_OUT
  final String time;
  final String? location;
  final String? latitude;
  final String? longitude;

  PunchLogItem({
    required this.id,
    required this.type,
    required this.time,
    this.location,
    this.latitude,
    this.longitude,
  });

  factory PunchLogItem.fromJson(Map<String, dynamic> json) {
    return PunchLogItem(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      type: json['type']?.toString() ?? 'PUNCH_IN',
      time: Helpers.formatTo12Hour(json['time']?.toString() ?? ''),
      location: json['location']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'time': time,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class AttendanceStatusModel {
  final int staffId;
  final bool isPunchedIn;
  final int punchStatusId;
  final String? punchInTime;
  final String? punchOutTime;
  final String? firstPunchIn;
  final String? lastPunchOut;
  final int totalSeconds;
  final String todayWorkingHours;
  final String attendanceStatusText;
  final List<PunchLogItem> todayPunches;

  AttendanceStatusModel({
    this.staffId = 0,
    required this.isPunchedIn,
    this.punchStatusId = 0,
    this.punchInTime,
    this.punchOutTime,
    this.firstPunchIn,
    this.lastPunchOut,
    this.totalSeconds = 0,
    required this.todayWorkingHours,
    required this.attendanceStatusText,
    this.todayPunches = const [],
  });

  factory AttendanceStatusModel.fromJson(Map<String, dynamic> json) {
    final isPunched = json['is_punched_in'] == true ||
        json['is_punched_in'] == 1 ||
        json['is_punched_in'] == '1';

    final firstIn = Helpers.formatTo12Hour((json['first_punch_in'] ?? json['punch_in_time'])?.toString());
    final lastOut = Helpers.formatTo12Hour((json['last_punch_out'] ?? json['punch_out_time'])?.toString());
    final workHours = (json['formatted_work_hours'] ?? json['today_working_hours'])?.toString() ??
        (isPunched ? 'Active' : '00 : 00 hrs');

    final punchesList = (json['today_punches'] as List<dynamic>?)
            ?.map((e) => PunchLogItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return AttendanceStatusModel(
      staffId: _parseInt(json['staffId'] ?? json['staff_id']),
      isPunchedIn: isPunched,
      punchStatusId: _parseInt(json['punch_status_id']),
      punchInTime: firstIn,
      punchOutTime: lastOut,
      firstPunchIn: firstIn,
      lastPunchOut: lastOut,
      totalSeconds: _parseInt(json['total_seconds']),
      todayWorkingHours: workHours,
      attendanceStatusText: json['attendance_status_text']?.toString() ??
          (isPunched ? 'Punched In (Present)' : 'Not Punched In'),
      todayPunches: punchesList,
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class PunchResultModel {
  final int? punchStatusId;
  final String? punchInTime;
  final String? punchOutTime;
  final String? todayWorkingHours;
  final bool isPunchedIn;

  PunchResultModel({
    this.punchStatusId,
    this.punchInTime,
    this.punchOutTime,
    this.todayWorkingHours,
    required this.isPunchedIn,
  });

  factory PunchResultModel.fromJson(Map<String, dynamic> json) {
    return PunchResultModel(
      punchStatusId: json['punch_status_id'] != null
          ? int.tryParse(json['punch_status_id'].toString())
          : null,
      punchInTime: Helpers.formatTo12Hour((json['first_punch_in'] ?? json['punch_in_time'])?.toString()),
      punchOutTime: Helpers.formatTo12Hour((json['last_punch_out'] ?? json['punch_out_time'])?.toString()),
      todayWorkingHours: (json['formatted_work_hours'] ?? json['today_working_hours'])?.toString(),
      isPunchedIn: json['is_punched_in'] == true ||
          json['is_punched_in'] == 1 ||
          json['is_punched_in'] == '1',
    );
  }
}

class AttendanceHistoryModel {
  final int staffId;
  final int month;
  final int year;
  final List<AttendanceLogItem> logs;

  AttendanceHistoryModel({
    required this.staffId,
    required this.month,
    required this.year,
    required this.logs,
  });

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    final list = json['logs'] as List<dynamic>? ?? [];
    return AttendanceHistoryModel(
      staffId: _parseInt(json['staffId'] ?? json['staff_id']),
      month: _parseInt(json['month']),
      year: _parseInt(json['year']),
      logs: list.map((e) => AttendanceLogItem.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class AttendanceLogItem {
  final String date;
  final String formattedDate;
  final String? punchInTime;
  final String? punchOutTime;
  final String totalHours;
  final String status;

  AttendanceLogItem({
    required this.date,
    required this.formattedDate,
    this.punchInTime,
    this.punchOutTime,
    required this.totalHours,
    required this.status,
  });

  bool get isPresent => status.toLowerCase() == 'present';

  factory AttendanceLogItem.fromJson(Map<String, dynamic> json) {
    return AttendanceLogItem(
      date: json['date']?.toString() ?? '',
      formattedDate: json['formatted_date']?.toString() ?? json['date']?.toString() ?? '',
      punchInTime: Helpers.formatTo12Hour((json['first_punch_in'] ?? json['punch_in_time'])?.toString()),
      punchOutTime: Helpers.formatTo12Hour((json['last_punch_out'] ?? json['punch_out_time'])?.toString()),
      totalHours: (json['formatted_work_hours'] ?? json['total_hours'])?.toString() ?? '00 : 00 hrs',
      status: json['status']?.toString() ?? 'Absent',
    );
  }
}
