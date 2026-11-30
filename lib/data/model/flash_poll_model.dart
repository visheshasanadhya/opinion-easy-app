class FlashPollModel {
  final int id;
  final int? categoryId;
  final int? subcategoryId;
  final String question;
  final int points;
  final String? bannerImage;
  final String? bannerLink;
  final String? answerStatus;
  final DateTime? expiryDate;
  final DateTime? visibleTime;
  final String? categoryName;
  final String? subcategoryName;
  final bool hasAnswered;
  final bool isFlash;
  final String flashTag;

  FlashPollModel({
    required this.id,
    this.categoryId,
    this.subcategoryId,
    required this.question,
    required this.points,
    this.bannerImage,
    this.bannerLink,
    this.answerStatus,
    this.expiryDate,
    this.visibleTime,
    this.categoryName,
    this.subcategoryName,
    this.hasAnswered = false,
    this.isFlash = true,
    this.flashTag = '⚡ Flash Poll',
  });

  factory FlashPollModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedExpiry;
    if (json['expiry_date'] != null) {
      parsedExpiry = DateTime.tryParse(json['expiry_date'].toString());
    }

    DateTime? parsedVisible;
    if (json['visible_time'] != null) {
      parsedVisible = DateTime.tryParse(json['visible_time'].toString());
    }

    return FlashPollModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      categoryId: json['category_id'] is int ? json['category_id'] as int : int.tryParse(json['category_id']?.toString() ?? ''),
      subcategoryId: json['subcategory_id'] is int ? json['subcategory_id'] as int : int.tryParse(json['subcategory_id']?.toString() ?? ''),
      question: json['question']?.toString() ?? '',
      points: json['points'] is int ? json['points'] as int : int.tryParse(json['points']?.toString() ?? '10') ?? 10,
      bannerImage: (json['banner_image'] == null || json['banner_image'].toString() == 'null') ? null : json['banner_image'].toString(),
      bannerLink: (json['banner_link'] == null || json['banner_link'].toString() == 'null') ? null : json['banner_link'].toString(),
      answerStatus: json['answer_status']?.toString(),
      expiryDate: parsedExpiry,
      visibleTime: parsedVisible,
      categoryName: json['category_name']?.toString() ?? (json['category'] != null ? json['category']['name']?.toString() : null),
      subcategoryName: json['subcategory_name']?.toString() ?? (json['subcategory'] != null ? json['subcategory']['name']?.toString() : null),
      hasAnswered: json['has_answered'] == true || json['has_answered'] == 1,
      isFlash: json['is_flash'] != false,
      flashTag: json['flash_tag']?.toString() ?? '⚡ Flash Poll',
    );
  }

  /// Calculates remaining duration until expiry
  Duration get remainingDuration {
    if (expiryDate == null) return Duration.zero;
    final diff = expiryDate!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isExpired => remainingDuration == Duration.zero;
}
