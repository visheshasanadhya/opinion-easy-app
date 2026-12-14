import 'package:flutter/material.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';

class AppSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool isSearching;

  const AppSearchBar({
    super.key,
    required this.controller,
    this.hintText = "Search ...",
    this.onChanged,
    this.onClear,
    this.isSearching = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSearching ? AppColor.primary : AppColor.borderLight,
          width: isSearching ? 1.5 : 1.0,
        ),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppText.body.copyWith(fontSize: 14),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppText.captionSm.copyWith(
            color: AppColor.textMuted,
            fontSize: 13.5,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isSearching ? AppColor.primary : AppColor.textGrey,
            size: 20,
          ),
          suffixIcon: isSearching
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColor.textGrey,
                    size: 18,
                  ),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}

class ViewModeToggle extends StatelessWidget {
  final bool isGridView;
  final ValueChanged<bool> onSelect;

  const ViewModeToggle(
      {super.key, required this.isGridView, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: AppColor.cardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ViewModeButton(
            icon: Icons.list_rounded,
            label: 'List view',
            selected: !isGridView,
            onTap: () => onSelect(false),
          ),
          ViewModeButton(
            icon: Icons.grid_view_rounded,
            label: 'Grid view',
            selected: isGridView,
            onTap: () => onSelect(true),
          ),
        ],
      ),
    );
  }
}

class ViewModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ViewModeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = AppColor.primary.withValues(alpha: 0.15);
    final activeIconColor = AppColor.primary;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: AppColor.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            splashColor: activeIconColor.withValues(alpha: 0.14),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? activeBg : AppColor.transparent,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? activeIconColor : AppColor.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
