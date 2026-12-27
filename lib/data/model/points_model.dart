class PointsModel {
  final int points;
  final int totalReferrals;
  final List<Map<String, dynamic>> recentHistory;

  PointsModel({
    required this.points,
    required this.totalReferrals,
    required this.recentHistory,
  });

  factory PointsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return PointsModel(
      points: _toInt(data['points']),
      totalReferrals: _toInt(data['total_referrals']),
      recentHistory: (data['recent_history'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [],
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }
}
