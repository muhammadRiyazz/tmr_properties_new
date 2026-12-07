import 'package:flutter/material.dart';

/// Reusable TMR Realtors / TMR Properties brand logo widget.
class TmrBrandLogo extends StatelessWidget {
  static const String logoAssetPath = 'assets/images/tmr_logo.png';

  final double? width;
  final double? height;
  final double size;
  final bool isDarkSurface;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool showContainer;

  const TmrBrandLogo({
    super.key,
    this.width,
    this.height,
    this.size = 46,
    this.isDarkSurface = true,
    this.borderRadius = 12,
    this.padding = const EdgeInsets.all(4),
    this.showContainer = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoImage = Image.asset(
      logoAssetPath,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    if (!showContainer) {
      return SizedBox(
        width: width ?? size,
        height: height ?? size,
        child: logoImage,
      );
    }

    return Container(
      width: width ?? size,
      height: height ?? size,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDarkSurface
              ? Colors.white.withAlpha(230)
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: isDarkSurface
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(28),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          (borderRadius - 4).clamp(4.0, borderRadius),
        ),
        child: logoImage,
      ),
    );
  }
}
