import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';

class Helpers {
  static void showSnackBar(
    BuildContext context, {
    required String message,
    bool isError = false,
    bool isSuccess = false,
    bool isWarning = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : isWarning
                      ? Icons.warning_amber_rounded
                      : isSuccess
                          ? Icons.check_circle_outline_rounded
                          : Icons.info_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? AppColors.danger
            : isWarning
                ? AppColors.warning
                : isSuccess
                    ? AppColors.success
                    : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: Duration(seconds: isWarning ? 5 : 3),
      ),
    );
  }

  static Future<bool> makePhoneCall(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri);
    }
    return false;
  }

  static Future<bool> openWhatsApp({
    required String phoneNumber,
    String text = '',
  }) async {
    var cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (!cleaned.startsWith('91') && cleaned.length == 10) {
      cleaned = '91$cleaned';
    }
    final Uri uri = Uri.parse(
      'https://wa.me/$cleaned?text=${Uri.encodeComponent(text)}',
    );
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static String getInitials(String name) {
    if (name.trim().isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Converts 24-hour time or datetime strings (e.g. '14:24:06', '2026-11-23 14:16:54')
  /// into 12-hour format with AM/PM (e.g. '02:24 PM', '2026-11-23 02:16 PM').
  static String formatTo12Hour(String? timeStr, {bool includeDate = false}) {
    if (timeStr == null || timeStr.trim().isEmpty) return '';
    final s = timeStr.trim();

    // If already in 12-hour format containing AM or PM
    if (RegExp(r'[apAP][mM]').hasMatch(s)) {
      return s;
    }

    // Match 'YYYY-MM-DD HH:mm:ss' or 'YYYY-MM-DD HH:mm'
    final dtMatch = RegExp(r'^(\d{4}-\d{2}-\d{2})\s+(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(s);
    if (dtMatch != null) {
      final datePart = dtMatch.group(1)!;
      final hr = int.tryParse(dtMatch.group(2)!) ?? 0;
      final mn = dtMatch.group(3)!;
      final amPm = hr >= 12 ? 'PM' : 'AM';
      final hr12 = hr % 12 == 0 ? 12 : hr % 12;
      final hrStr = hr12.toString().padLeft(2, '0');
      return includeDate ? '$datePart $hrStr:$mn $amPm' : '$hrStr:$mn $amPm';
    }

    // Match 'HH:mm:ss' or 'HH:mm'
    final tMatch = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(s);
    if (tMatch != null) {
      final hr = int.tryParse(tMatch.group(1)!) ?? 0;
      final mn = tMatch.group(2)!;
      final amPm = hr >= 12 ? 'PM' : 'AM';
      final hr12 = hr % 12 == 0 ? 12 : hr % 12;
      final hrStr = hr12.toString().padLeft(2, '0');
      return '$hrStr:$mn $amPm';
    }

    return s;
  }
}
