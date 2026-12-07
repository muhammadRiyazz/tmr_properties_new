import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../providers/attendance_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final int _selectedMonth = DateTime.now().month;
  final int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final att = context.read<AttendanceProvider>();
    await Future.wait([
      att.fetchStatus(),
      att.fetchHistory(month: _selectedMonth, year: _selectedYear),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final att = context.watch<AttendanceProvider>();
    final status = att.status;
    final isPunchedIn = att.isPunchedIn;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Attendance & Punch',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (att.errorMessage != null && status != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: NetworkErrorBanner(
                    message: att.errorMessage!,
                    isNetworkError: att.isNetworkError,
                    onRetry: _loadData,
                  ),
                ),

              // Main Punch Card (with Shimmer & Error states)
              if (att.isLoadingStatus && status == null)
                const ShimmerAttendanceCard()
              else if (att.errorMessage != null && status == null)
                EmptyState.apiError(
                  message: att.errorMessage!,
                  isNetworkError: att.isNetworkError,
                  onRetry: _loadData,
                  scrollable: false,
                )
              else
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isPunchedIn ? AppColors.successLight : AppColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: isPunchedIn ? AppColors.success : AppColors.textTertiary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      status?.attendanceStatusText ??
                                          (isPunchedIn ? 'Present' : 'Not Punched In'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        color: isPunchedIn ? AppColors.success : AppColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Shift Timer',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Working Hours Display
                      Text(
                        status?.todayWorkingHours ?? '00 : 00 hrs',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Worked Today',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Times Strip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSecondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Punch In Time',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    (status?.punchInTime != null && status!.punchInTime!.isNotEmpty)
                                        ? status.punchInTime!
                                        : '--:-- --',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 28, color: AppColors.border),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Punch Out Time',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    (status?.punchOutTime != null && status!.punchOutTime!.isNotEmpty)
                                        ? status.punchOutTime!
                                        : '--:-- --',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Punch Button
                      CustomButton(
                        text: isPunchedIn ? 'Punch Out' : 'Punch In',
                        backgroundColor: isPunchedIn ? AppColors.danger : AppColors.primary,
                        isLoading: att.isPunching,
                        icon: Icon(
                          isPunchedIn ? Icons.logout_rounded : Icons.login_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          final res = isPunchedIn ? await att.punchOut() : await att.punchIn();
                          if (!context.mounted) return;
                          Helpers.showSnackBar(
                            context,
                            message: res.message,
                            isSuccess: res.success,
                            isError: !res.success,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),

              // Attendance History Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Monthly Attendance Records',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${_selectedMonth.toString().padLeft(2, '0')} / $_selectedYear',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Logs List
              if (att.isLoadingHistory && (att.history == null || att.history!.logs.isEmpty))
                const ShimmerLeadList(count: 3)
              else if (att.historyError != null && (att.history == null || att.history!.logs.isEmpty))
                EmptyState.apiError(
                  message: att.historyError!,
                  isNetworkError: att.isNetworkError,
                  onRetry: _loadData,
                  scrollable: false,
                )
              else if (att.history != null && att.history!.logs.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: att.history!.logs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final log = att.history!.logs[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: log.isPresent ? AppColors.successLight : AppColors.dangerLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              log.isPresent ? Iconex.filled.calendar : Iconex.filled.danger,
                              size: 20,
                              color: log.isPresent ? AppColors.success : AppColors.danger,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.formattedDate,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'In: ${(log.punchInTime?.isNotEmpty ?? false) ? log.punchInTime : '--'}  •  Out: ${(log.punchOutTime?.isNotEmpty ?? false) ? log.punchOutTime : '--'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              StatusBadge.attendance(isPresent: log.isPresent),
                              const SizedBox(height: 4),
                              Text(
                                log.totalHours,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                )
              else
                EmptyState(
                  compact: true,
                  iconData: Icons.event_busy_rounded,
                  accentColor: AppColors.accent,
                  title: 'No Attendance Logs Yet',
                  message:
                      'Your daily punch-in and punch-out logs for this month will appear here once recorded.',
                  actionText: 'Refresh Logs',
                  actionIcon: Icons.refresh_rounded,
                  onAction: _loadData,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
