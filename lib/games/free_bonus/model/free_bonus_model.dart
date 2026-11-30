class FreeBonusModel {
  final bool status;
  final String? message;
  final FreeBonusData? data;

  FreeBonusModel({required this.status, this.message, this.data});

  factory FreeBonusModel.fromJson(Map<String, dynamic> json) {
    return FreeBonusModel(
      status: json['status'] == true,
      message: json['message'] as String?,
      data: json['data'] != null ? FreeBonusData.fromJson(json['data']) : null,
    );
  }
}

class FreeBonusData {
  final bool isEnabled;
  final bool canClaim;
  final int points;
  final int dailyLimit;
  final int claimsUsedToday;
  final int claimsRemaining;

  FreeBonusData({
    required this.isEnabled,
    required this.canClaim,
    required this.points,
    required this.dailyLimit,
    required this.claimsUsedToday,
    required this.claimsRemaining,
  });

  factory FreeBonusData.fromJson(Map<String, dynamic> json) {
    return FreeBonusData(
      isEnabled: json['is_enabled'] ?? true,
      canClaim: json['can_claim'] ?? false,
      points: (json['points'] as num?)?.toInt() ?? 25,
      dailyLimit: (json['daily_limit'] as num?)?.toInt() ?? 5,
      claimsUsedToday: (json['claims_used_today'] as num?)?.toInt() ?? 0,
      claimsRemaining: (json['claims_remaining'] as num?)?.toInt() ?? 0,
    );
  }
}

class FreeBonusClaimResult {
  final bool status;
  final String? message;
  final int pointsClaimed;
  final int totalPoints;
  final int claimsRemaining;
  final bool canClaim;

  FreeBonusClaimResult({
    required this.status,
    this.message,
    required this.pointsClaimed,
    required this.totalPoints,
    required this.claimsRemaining,
    required this.canClaim,
  });

  factory FreeBonusClaimResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return FreeBonusClaimResult(
      status: json['status'] == true,
      message: json['message'] as String?,
      pointsClaimed: (data?['points_claimed'] as num?)?.toInt() ?? 0,
      totalPoints: (data?['total_points'] as num?)?.toInt() ?? 0,
      claimsRemaining: (data?['claims_remaining'] as num?)?.toInt() ?? 0,
      canClaim: data?['can_claim'] ?? false,
    );
  }
}
