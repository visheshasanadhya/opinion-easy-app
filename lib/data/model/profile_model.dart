class ProfileModel {
  bool? status;
  String? message;
  Data? data;

  ProfileModel({this.status, this.message, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  int? id;
  String? name;
  String? phone;
  int? status;
  String? email;
  String? googleId;
  String? refferalCode;
  String? refferedBy;
  int? points;
  String? dob;
  String? profilePic;
  String? lastDailyPoints;
  String? themePreference;
  int? answerStreak;
  int? longestStreak;
  int? totalReferrals;
  String? lastAnswerDate;
  String? createdAt;
  String? updatedAt;
  Address? address;

  Data({
    this.id,
    this.name,
    this.phone,
    this.status,
    this.email,
    this.googleId,
    this.refferalCode,
    this.refferedBy,
    this.points,
    this.dob,
    this.profilePic,
    this.lastDailyPoints,
    this.themePreference,
    this.answerStreak,
    this.longestStreak,
    this.totalReferrals,
    this.lastAnswerDate,
    this.createdAt,
    this.updatedAt,
    this.address,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    points = json['points'];
    name = json['name']?.toString();
    phone = json['phone']?.toString();
    email = json['email']?.toString();
    googleId = json['google_id']?.toString();
    refferalCode =
        json['referral_code'] != null ? json['referral_code'].toString() : "NA";
    refferedBy = json['referred_by'] != null
        ? json['referred_by'].toString()
        : "Unknown";
    status = json['status'];
    dob = json['dob'] != null && json['dob'].toString() != "Enter DOB"
        ? json['dob'].toString()
        : null;
    profilePic = json['profile_pic']?.toString();
    lastDailyPoints = json['last_daily_points']?.toString();
    themePreference = json['theme_preference']?.toString();
    answerStreak = json['answer_streak'] is int
        ? json['answer_streak'] as int
        : (json['daily_streak'] is int ? json['daily_streak'] as int : int.tryParse(json['answer_streak']?.toString() ?? '0') ?? 0);
    longestStreak = json['longest_streak'] is int
        ? json['longest_streak'] as int
        : int.tryParse(json['longest_streak']?.toString() ?? '0') ?? 0;
    totalReferrals = json['total_referrals'] is int
        ? json['total_referrals'] as int
        : int.tryParse(json['total_referrals']?.toString() ?? '0') ?? 0;
    lastAnswerDate = json['last_answer_date']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    address =
        json['address'] != null ? Address.fromJson(json['address']) : null;
  }
}

class Address {
  int? id;
  int? customerId;
  String? state;
  String? district;
  String? city;
  String? pincode;
  String? address;
  bool isDefault = false;
  String? createdAt;
  String? updatedAt;

  Address({
    this.id,
    this.customerId,
    this.state,
    this.district,
    this.city,
    this.pincode,
    this.address,
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
  });

  Address.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customer_id'];
    state = json['state']?.toString();
    district = json['district']?.toString();
    city = json['city']?.toString();
    pincode = json['pincode']?.toString();
    address = json['address']?.toString();
    isDefault = json['is_default'] == true ||
        json['is_default'] == 1 ||
        json['is_default']?.toString() == '1';
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }
}
