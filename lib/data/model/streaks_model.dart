class StreaksModel {
  final int dailyStreak;
  final int answerStreak;
  final int longestStreak;
  final String? lastDailyPoints;
  final String? lastAnswerDate;

  StreaksModel({
    required this.dailyStreak,
    required this.answerStreak,
    required this.longestStreak,
    this.lastDailyPoints,
    this.lastAnswerDate,
  });

  factory StreaksModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return StreaksModel(
      dailyStreak: _toInt(data['daily_streak']),
      answerStreak: _toInt(data['answer_streak']),
      longestStreak: _toInt(data['longest_streak']),
      lastDailyPoints: data['last_daily_points']?.toString(),
      lastAnswerDate: data['last_answer_date']?.toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }
}
