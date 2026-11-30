class DailyRewardModel {
  final bool status;
  final String? message;
  final DailyRewardData? data;

  DailyRewardModel({
    required this.status,
    this.message,
    this.data,
  });

  factory DailyRewardModel.fromJson(Map<String, dynamic> json) {
    return DailyRewardModel(
      status: json['status'] == true,
      message: json['message'] as String?,
      data:
          json['data'] != null ? DailyRewardData.fromJson(json['data']) : null,
    );
  }
}

class DailyRewardData {
  final bool canClaim;
  final bool todayClaimed;
  final int currentStreak;
  final int todayDay;
  final int todayPoints;
  final int? claimedPoints;
  final int? totalPoints;
  final List<DailyRewardDay> days;

  DailyRewardData({
    required this.canClaim,
    required this.todayClaimed,
    required this.currentStreak,
    required this.todayDay,
    required this.todayPoints,
    this.claimedPoints,
    this.totalPoints,
    required this.days,
  });

  factory DailyRewardData.fromJson(Map<String, dynamic> json) {
    return DailyRewardData(
      canClaim: json['can_claim'] == true,
      todayClaimed: json['today_claimed'] == true,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      todayDay: (json['today_day'] as num?)?.toInt() ?? 1,
      todayPoints: (json['today_points'] as num?)?.toInt() ?? 10,
      claimedPoints: (json['claimed_points'] as num?)?.toInt(),
      totalPoints: (json['total_points'] as num?)?.toInt(),
      days:
          (json['days'] as List<dynamic>?)
              ?.map((item) => DailyRewardDay.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class DailyRewardDay {
  final int day;
  final int points;
  final bool isClaimed;
  final bool isToday;

  DailyRewardDay({
    required this.day,
    required this.points,
    required this.isClaimed,
    required this.isToday,
  });

  factory DailyRewardDay.fromJson(Map<String, dynamic> json) {
    return DailyRewardDay(
      day: (json['day'] as num?)?.toInt() ?? 1,
      points: (json['points'] as num?)?.toInt() ?? 0,
      isClaimed: json['is_claimed'] == true,
      isToday: json['is_today'] == true,
    );
  }
}
