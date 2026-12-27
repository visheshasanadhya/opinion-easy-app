class ReferralModel {
  final String referralCode;
  final String? referredBy;
  final int referralCount;
  final int rewardPerReferral;
  final int totalRewardsEarned;
  final List<String> rules;
  final List<ReferralUser> referralList;

  ReferralModel({
    required this.referralCode,
    this.referredBy,
    required this.referralCount,
    required this.rewardPerReferral,
    required this.totalRewardsEarned,
    required this.rules,
    required this.referralList,
  });

  factory ReferralModel.fromJson(Map<String, dynamic> json) {
    return ReferralModel(
      referralCode: json['referral_code']?.toString() ?? 'NA',
      referredBy: json['referred_by']?.toString(),
      referralCount: _toInt(json['referral_count']),
      rewardPerReferral: _toInt(json['reward_per_referral'], fallback: 500),
      totalRewardsEarned: _toInt(json['total_rewards_earned']),
      rules: (json['rules'] as List?)?.map((e) => e.toString()).toList() ?? [],
      referralList: (json['referral_list'] as List?)
              ?.map((e) => ReferralUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  static int _toInt(dynamic val, {int fallback = 0}) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }
}

class ReferralUser {
  final int id;
  final String name;
  final String? profilePic;
  final String? joinedAt;
  final int pointsEarned;

  ReferralUser({
    required this.id,
    required this.name,
    this.profilePic,
    this.joinedAt,
    required this.pointsEarned,
  });

  factory ReferralUser.fromJson(Map<String, dynamic> json) {
    return ReferralUser(
      id: ReferralModel._toInt(json['id']),
      name: json['name']?.toString() ?? 'User',
      profilePic: json['profile_pic']?.toString(),
      joinedAt: json['joined_at']?.toString(),
      pointsEarned: ReferralModel._toInt(json['points_earned']),
    );
  }
}
