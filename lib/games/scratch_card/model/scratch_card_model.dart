class ScratchCardModel {
  final bool status;
  final String? message;
  final ScratchCardData? data;

  ScratchCardModel({required this.status, this.message, this.data});

  factory ScratchCardModel.fromJson(Map<String, dynamic> json) {
    return ScratchCardModel(
      status: json['status'] == true,
      message: json['message'] as String?,
      data:
          json['data'] != null ? ScratchCardData.fromJson(json['data']) : null,
    );
  }
}

class ScratchCardData {
  final bool isEnabled;
  final bool canClaim;
  final int points;
  final int dailyLimit;
  final int claimsUsedToday;
  final int claimsRemaining;

  ScratchCardData({
    required this.isEnabled,
    required this.canClaim,
    required this.points,
    required this.dailyLimit,
    required this.claimsUsedToday,
    required this.claimsRemaining,
  });

  factory ScratchCardData.fromJson(Map<String, dynamic> json) {
    return ScratchCardData(
      isEnabled: json['is_enabled'] ?? true,
      canClaim: json['can_claim'] ?? false,
      points: (json['points'] as num?)?.toInt() ?? 50,
      dailyLimit: (json['daily_limit'] as num?)?.toInt() ?? 5,
      claimsUsedToday: (json['claims_used_today'] as num?)?.toInt() ?? 0,
      claimsRemaining: (json['claims_remaining'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScratchCardClaimResult {
  final bool status;
  final String? message;
  final int pointsWon;
  final int newBalance;
  final int claimsRemaining;
  final bool canClaim;

  ScratchCardClaimResult({
    required this.status,
    this.message,
    required this.pointsWon,
    required this.newBalance,
    required this.claimsRemaining,
    required this.canClaim,
  });

  factory ScratchCardClaimResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return ScratchCardClaimResult(
      status: json['status'] == true,
      message: json['message'] as String?,
      pointsWon: (data?['points_won'] as num?)?.toInt() ?? 0,
      newBalance: (data?['new_balance'] as num?)?.toInt() ?? 0,
      claimsRemaining: (data?['claims_remaining'] as num?)?.toInt() ?? 0,
      canClaim: data?['can_claim'] ?? false,
    );
  }
}
