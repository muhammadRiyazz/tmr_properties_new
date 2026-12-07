import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? icon;
  final IconData? iconData;
  final Color? accentColor;
  final String? actionText;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;
  final bool scrollable;
  final bool compact;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.iconData,
    this.accentColor,
    this.actionText,
    this.actionIcon,
    this.onAction,
    this.secondaryActionText,
    this.onSecondaryAction,
    this.scrollable = false,
    this.compact = false,
  });

  factory EmptyState.networkError({
    Key? key,
    String? message,
    required VoidCallback onRetry,
    bool scrollable = true,
  }) {
    return EmptyState(
      key: key,
      title: 'Connection Interrupted',
      message: message ??
          'Unable to reach TMR Properties servers. Please check your Wi-Fi or mobile data and try again.',
      iconData: Icons.wifi_off_rounded,
      accentColor: AppColors.warning,
      actionText: 'Retry Connection',
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
      scrollable: scrollable,
    );
  }

  factory EmptyState.apiError({
    Key? key,
    String title = 'Unable to Load Data',
    required String message,
    required VoidCallback onRetry,
    bool isNetworkError = false,
    bool scrollable = true,
  }) {
    if (isNetworkError) {
      return EmptyState.networkError(
        key: key,
        message: message,
        onRetry: onRetry,
        scrollable: scrollable,
      );
    }
    return EmptyState(
      key: key,
      title: title,
      message: message,
      iconData: Icons.cloud_off_rounded,
      accentColor: AppColors.danger,
      actionText: 'Try Again',
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
      scrollable: scrollable,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor ?? AppColors.accent;
    final haloSize = compact ? 84.0 : 112.0;
    final innerSize = compact ? 58.0 : 76.0;
    final iconSize = compact ? 28.0 : 36.0;

    final content = Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 20 : 28,
          vertical: compact ? 20 : 32,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 20 : 24,
              vertical: compact ? 24 : 30,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Layered Decorative Icon Halo
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: haloSize,
                      height: haloSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            effectiveAccent.withAlpha(30),
                            effectiveAccent.withAlpha(6),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: effectiveAccent.withAlpha(22),
                        border: Border.all(
                          color: effectiveAccent.withAlpha(45),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: icon ??
                            Icon(
                              iconData ?? Icons.home_work_outlined,
                              size: iconSize,
                              color: effectiveAccent,
                            ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 6,
                      child: Container(
                        width: compact ? 16 : 20,
                        height: compact ? 16 : 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: effectiveAccent.withAlpha(60),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: effectiveAccent.withAlpha(30),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: compact ? 6 : 8,
                            height: compact ? 6 : 8,
                            decoration: BoxDecoration(
                              color: effectiveAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 16 : 22),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 15.5 : 17.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 12.5 : 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                if (actionText != null && onAction != null) ...[
                  SizedBox(height: compact ? 18 : 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onAction,
                      icon: Icon(
                        actionIcon ?? Icons.arrow_forward_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                      label: Text(
                        actionText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
                if (secondaryActionText != null && onSecondaryAction != null) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: onSecondaryAction,
                    child: Text(
                      secondaryActionText!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: effectiveAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (!scrollable) return content;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: content,
          ),
        );
      },
    );
  }
}

/// Inline compact error/network retry banner for screens that already have partial/cached content.
class NetworkErrorBanner extends StatelessWidget {
  final String message;
  final bool isNetworkError;
  final VoidCallback onRetry;

  const NetworkErrorBanner({
    super.key,
    required this.message,
    this.isNetworkError = false,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final color = isNetworkError ? AppColors.warning : AppColors.danger;
    final bgColor = isNetworkError ? AppColors.warningLight : AppColors.dangerLight;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Icon(
            isNetworkError ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
