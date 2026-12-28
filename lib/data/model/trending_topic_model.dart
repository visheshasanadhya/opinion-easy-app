class TrendingTopicModel {
  final int id;
  final int? categoryId;
  final int? subcategoryId;
  final String? categoryName;
  final String? subcategoryName;
  final String question;
  final String? bannerImage;
  final String? bannerLink;
  final int points;
  final int attemptPoint;
  final int viewsCount;
  final int totalVotes;
  final int commentsCount;
  final bool hasAnswered;
  final bool isFlash;
  final DateTime? expiryDate;
  final DateTime? createdAt;

  TrendingTopicModel({
    required this.id,
    this.categoryId,
    this.subcategoryId,
    this.categoryName,
    this.subcategoryName,
    required this.question,
    this.bannerImage,
    this.bannerLink,
    this.points = 0,
    this.attemptPoint = 0,
    this.viewsCount = 0,
    this.totalVotes = 0,
    this.commentsCount = 0,
    this.hasAnswered = false,
    this.isFlash = false,
    this.expiryDate,
    this.createdAt,
  });

  factory TrendingTopicModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '0') ?? 0;

    return TrendingTopicModel(
      id: toInt(json['id']),
      categoryId: json['category_id'] != null ? toInt(json['category_id']) : null,
      subcategoryId:
          json['subcategory_id'] != null ? toInt(json['subcategory_id']) : null,
      categoryName: json['category_name']?.toString(),
      subcategoryName: json['subcategory_name']?.toString(),
      question: json['question']?.toString() ?? '',
      bannerImage: json['banner_image']?.toString(),
      bannerLink: json['banner_link']?.toString(),
      points: toInt(json['points']),
      attemptPoint: toInt(json['attempt_point']),
      viewsCount: toInt(json['views_count']),
      totalVotes: toInt(json['total_votes']),
      commentsCount: toInt(json['comments_count']),
      hasAnswered: json['has_answered'] == true || json['has_answered'] == 1,
      isFlash: json['is_flash'] == true || json['is_flash'] == 1,
      expiryDate: json['expiry_date'] != null
          ? DateTime.tryParse(json['expiry_date'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!.toLocal());
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
