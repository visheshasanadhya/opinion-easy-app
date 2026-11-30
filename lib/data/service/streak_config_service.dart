import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';

class StreakMilestone {
  final int day;
  final int bonus;

  const StreakMilestone({required this.day, required this.bonus});

  factory StreakMilestone.fromJson(Map<String, dynamic> json) {
    return StreakMilestone(
      day: (json['day'] as num).toInt(),
      bonus: (json['bonus'] as num).toInt(),
    );
  }
}

class StreakConfigService {
  /// Fallback defaults in case the API is unreachable
  static const List<StreakMilestone> fallbackMilestones = [
    StreakMilestone(day: 3, bonus: 10),
    StreakMilestone(day: 7, bonus: 30),
    StreakMilestone(day: 30, bonus: 100),
  ];

  static bool _enabled = true;
  static List<StreakMilestone> _milestones = fallbackMilestones;
  static bool _fetched = false;

  static bool get isEnabled => _enabled;
  static List<StreakMilestone> get milestones => _milestones;

  /// Fetch once per session; subsequent calls return cached values.
  static Future<void> fetch() async {
    if (_fetched) return;
    try {
      final uri = Uri.parse(ApiEndpoints.streakConfig);
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        _enabled = json['enabled'] == true;
        final List<dynamic> raw = json['milestones'] ?? [];
        _milestones = raw
            .map((m) => StreakMilestone.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        _fetched = true;
        debugPrint('✅ [StreakConfig] Loaded ${_milestones.length} milestones');
      }
    } catch (e) {
      debugPrint('⚠️ [StreakConfig] Using fallback milestones: $e');
    }
  }

  /// Returns the next unclaimed milestone for a given current streak
  static StreakMilestone? nextMilestone(int currentStreak) {
    for (final m in _milestones) {
      if (currentStreak < m.day) return m;
    }
    return null;
  }

  /// Returns the milestone that was just achieved (if any)
  static StreakMilestone? achievedMilestone(int currentStreak) {
    for (final m in _milestones) {
      if (m.day == currentStreak) return m;
    }
    return null;
  }

  /// Reset cache (useful for testing)
  static void reset() {
    _fetched = false;
    _milestones = fallbackMilestones;
    _enabled = true;
  }
}
