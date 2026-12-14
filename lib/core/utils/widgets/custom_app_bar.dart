import 'package:flutter/material.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBackButtonPressed;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final double? leadingWidth;

  const CustomAppBar({
    super.key,
    this.title = "",
    this.titleWidget,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.onBackButtonPressed,
    this.centerTitle = true,
    this.bottom,
    this.backgroundColor,
    this.leadingWidth,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + 1 + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColor.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leadingWidth: leadingWidth,
      leading: showBackButton
          ? (leading ??
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: InkWell(
                    onTap: onBackButtonPressed ?? () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColor.cardAlt,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColor.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.isDark
                                ? Colors.black.withValues(alpha: 0.25)
                                : Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 26,
                        color: AppColor.textWhite,
                      ),
                    ),
                  ),
                ),
              ))
          : leading,
      actions: actions,
      title: titleWidget ??
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: AppColor.textWhite,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
      bottom: bottom ??
          PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: AppColor.borderFaint,
            ),
          ),
    );
  }
}
