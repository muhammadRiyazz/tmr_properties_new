import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final dynamic statusId;
  final Color? customColor;
  final Color? customBgColor;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    this.statusId,
    this.customColor,
    this.customBgColor,
    this.showDot = true,
  });

  factory StatusBadge.attendance({required bool isPresent}) {
    return StatusBadge(
      label: isPresent ? 'Present' : 'Absent',
      customColor: isPresent ? AppColors.success : AppColors.danger,
      customBgColor: isPresent ? AppColors.successLight : AppColors.dangerLight,
    );
  }

  factory StatusBadge.overdue({required bool isOverdue, String? daysText}) {
    if (isOverdue) {
      return StatusBadge(
        label: daysText != null ? 'Overdue • $daysText' : 'Overdue',
        customColor: AppColors.danger,
        customBgColor: AppColors.dangerLight,
      );
    }
    return StatusBadge(
      label: daysText ?? 'On Track',
      customColor: AppColors.info,
      customBgColor: AppColors.infoLight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color textColor = customColor ?? AppColors.getStatusColor(statusId);
    final Color bgColor = customBgColor ?? AppColors.getStatusBgColor(statusId);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
