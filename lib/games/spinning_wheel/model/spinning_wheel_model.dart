import 'package:flutter/material.dart';

class SpinWheelModel {
  final bool status;
  final String? message;
  final SpinWheelData? data;

  SpinWheelModel({required this.status, this.message, this.data});

  factory SpinWheelModel.fromJson(Map<String, dynamic> json) {
    return SpinWheelModel(
      status: json['status'] == true,
      message: json['message'] as String?,
      data: json['data'] != null ? SpinWheelData.fromJson(json['data']) : null,
    );
  }
}

class SpinWheelData {
  final bool isEnabled;
  final bool canSpin;
  final int maxDailySpins;
  final int spinsUsedToday;
  final int spinsRemaining;
  final List<SpinSegmentModel> segments;

  SpinWheelData({
    required this.isEnabled,
    required this.canSpin,
    required this.maxDailySpins,
    required this.spinsUsedToday,
    required this.spinsRemaining,
    required this.segments,
  });

  factory SpinWheelData.fromJson(Map<String, dynamic> json) {
    return SpinWheelData(
      isEnabled: json['is_enabled'] ?? true,
      canSpin: json['can_spin'] ?? false,
      maxDailySpins: (json['max_daily_spins'] as num?)?.toInt() ?? 3,
      spinsUsedToday: (json['spins_used_today'] as num?)?.toInt() ?? 0,
      spinsRemaining: (json['spins_remaining'] as num?)?.toInt() ?? 0,
      segments:
          (json['segments'] as List<dynamic>?)
              ?.map((item) => SpinSegmentModel.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class SpinSegmentModel {
  final int id;
  final int segmentIndex;
  final String label;
  final int points;
  final Color color;
  final Color textColor;
  final bool isActive;

  SpinSegmentModel({
    required this.id,
    required this.segmentIndex,
    required this.label,
    required this.points,
    required this.color,
    required this.textColor,
    required this.isActive,
  });

  factory SpinSegmentModel.fromJson(Map<String, dynamic> json) {
    return SpinSegmentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      segmentIndex: (json['segment_index'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? '').toString(),
      points: (json['points'] as num?)?.toInt() ?? 0,
      color: _parseColor(json['color']),
      textColor: _parseColor(json['text_color']),
      isActive: json['is_active'] ?? true,
    );
  }

  static Color _parseColor(dynamic colorValue) {
    if (colorValue == null) return const Color(0xFF7C3AED);
    String hex = colorValue.toString().replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.tryParse(hex, radix: 16) ?? 0xFF7C3AED);
  }
}

class SpinResultModel {
  final bool status;
  final String? message;
  final SpinResultData? data;

  SpinResultModel({required this.status, this.message, this.data});

  factory SpinResultModel.fromJson(Map<String, dynamic> json) {
    return SpinResultModel(
      status: json['status'] == true,
      message: json['message'] as String?,
      data: json['data'] != null ? SpinResultData.fromJson(json['data']) : null,
    );
  }
}

class SpinResultData {
  final int wonIndex;
  final int pointsWon;
  final String label;
  final int totalPoints;
  final int spinsRemaining;
  final bool canSpin;

  SpinResultData({
    required this.wonIndex,
    required this.pointsWon,
    required this.label,
    required this.totalPoints,
    required this.spinsRemaining,
    required this.canSpin,
  });

  factory SpinResultData.fromJson(Map<String, dynamic> json) {
    return SpinResultData(
      wonIndex: (json['won_index'] as num?)?.toInt() ?? 0,
      pointsWon: (json['points_won'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? '').toString(),
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      spinsRemaining: (json['spins_remaining'] as num?)?.toInt() ?? 0,
      canSpin: json['can_spin'] ?? false,
    );
  }
}
