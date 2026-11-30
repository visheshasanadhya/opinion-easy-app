import 'package:flutter/material.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';

class LiveIndicator extends StatefulWidget {
  const LiveIndicator({super.key});

  @override
  State<LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<LiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const liveRed = Color(0xFFEF4444);
    final isDark = AppColor.isDark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0x33EF4444) : const Color(0x18EF4444),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: liveRed.withValues(alpha: isDark ? 0.45 : 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The Blinking Dot
          FadeTransition(
            opacity: _controller,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: liveRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            'Live',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: liveRed,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
