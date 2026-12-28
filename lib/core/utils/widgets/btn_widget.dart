import 'package:flutter/material.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';

/// Primary Button — solid adaptive background, responsive text, with glow shadow
class PrimaryBtnWidget extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  final double? horizontalPadding;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  const PrimaryBtnWidget({
    super.key,
    required this.name,
    required this.onTap,
    this.horizontalPadding,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColor.isDark;
    final active = enabled && !isLoading;
    final bgColor = active
        ? (isDark ? AppColor.white : AppColor.primary)
        : AppColor.cardAlt;
    final fgColor = active
        ? (isDark ? AppColor.black : Colors.white)
        : AppColor.textGrey;

    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding ?? 20,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: active ? null : Border.all(color: AppColor.borderLight),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: isDark
                        ? AppColor.white.withValues(alpha: 0.15)
                        : AppColor.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          heightFactor: 1.0,
          child: isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: isDark ? AppColor.white : AppColor.primary,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: fgColor),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Secondary Button — transparent background, adaptive border, adaptive text
class SecondaryBtnWidget extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  final double? horizontalPadding;

  const SecondaryBtnWidget({
    super.key,
    required this.name,
    required this.onTap,
    this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding ?? 20,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColor.borderLight,
            width: 1.5,
          ),
        ),
        child: Center(
          heightFactor: 1.0,
          child: Text(
            name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColor.textWhite,
            ),
          ),
        ),
      ),
    );
  }
}
