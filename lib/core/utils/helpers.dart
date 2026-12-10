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

  /// Normalizes CRM/WhatsApp/Meta phone numbers for the device phone dialer.
  ///
  /// Converts Indian numbers carrying `91`, `+91`, `0091`, or leading `0`
  /// prefixes (e.g. `919947924959` from WhatsApp) into a clean 10-digit mobile
  /// number (`9947924959`) so carriers/dialers do not fail with "Number Error".
  /// Preserves international country codes with a leading `+` for non-Indian
  /// numbers, and returns `''` for invalid/placeholder values.
  static String normalizePhoneForDialer(String phoneNumber) {
    var raw = phoneNumber.trim();
    if (raw.isEmpty) return '';

    // Strip common URI/Meta prefixes like "tel:" or "p:"
    raw = raw.replaceFirst(RegExp(r'^(tel:|p:)', caseSensitive: false), '').trim();

    final hasLeadingPlus = raw.startsWith('+');
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';

    var isInternational = hasLeadingPlus;
    if (digits.startsWith('00') && digits.length > 4) {
      digits = digits.substring(2);
      isInternational = true;
    }

    // Reject obviously invalid or placeholder numbers (e.g., 00000000800)
    if (digits.length < 7 || RegExp(r'^0{5,}').hasMatch(digits)) {
      return '';
    }

    // Indian mobile numbers with country prefix (+91 / 91 / duplicate 91 / +910)
    final indiaMobileMatch = RegExp(r'^(?:91)+0?([6-9]\d{9})$').firstMatch(digits);
    if (indiaMobileMatch != null) {
      return indiaMobileMatch.group(1)!;
    }

    // Indian mobile number with trunk 0 (e.g. 09846123456)
    final trunkIndiaMatch = RegExp(r'^0([6-9]\d{9})$').firstMatch(digits);
    if (trunkIndiaMatch != null) {
      return trunkIndiaMatch.group(1)!;
    }

    // Plain 10-digit Indian mobile number
    if (RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return digits;
    }

    // Indian landline with 91 prefix (e.g. 914842345678 -> 04842345678)
    final indiaLandlineMatch = RegExp(r'^91([2-5]\d{9})$').firstMatch(digits);
    if (indiaLandlineMatch != null) {
      return '0${indiaLandlineMatch.group(1)!}';
    }

    // Non-Indian international numbers: ensure leading '+' when length >= 11
    if (isInternational || (digits.length >= 11 && !digits.startsWith('0'))) {
      return '+$digits';
    }

    return digits;
  }

  static Future<bool> makePhoneCall(
    String phoneNumber, {
    BuildContext? context,
  }) async {
    final dialNumber = normalizePhoneForDialer(phoneNumber);
    if (dialNumber.isEmpty) {
      if (context != null && context.mounted) {
        showSnackBar(
          context,
          message: 'Invalid phone number.',
          isError: true,
        );
      }
      return false;
    }

    final Uri uri = Uri(scheme: 'tel', path: dialNumber);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context != null && context.mounted) {
        showSnackBar(
          context,
          message: 'Could not open phone dialer.',
          isError: true,
        );
      }
      return launched;
    } catch (_) {
      if (context != null && context.mounted) {
        showSnackBar(
          context,
          message: 'Could not open phone dialer.',
          isError: true,
        );
      }
      return false;
    }
  }

  static Future<bool> openWhatsApp({
    required String phoneNumber,
    String text = '',
  }) async {
    var cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('00') && cleaned.length > 4) {
      cleaned = cleaned.substring(2);
    }
    if (cleaned.startsWith('0') && cleaned.length == 11) {
      cleaned = cleaned.substring(1);
    }
    if (!cleaned.startsWith('91') && cleaned.length == 10) {
      cleaned = '91$cleaned';
    }
    if (cleaned.length < 7) return false;
    final Uri uri = Uri.parse(
      'https://wa.me/$cleaned?text=${Uri.encodeComponent(text)}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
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
