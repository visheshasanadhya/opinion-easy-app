class QuestionComment {
  final int id;
  final int questionId;
  final int customerId;
  final int? parentId;
  final String userName;
  final String? userAvatar;
  final String body;
  final String? image;
  final int upvotesCount;
  final int downvotesCount;
  final int score;
  final int userVote; // 1 = up, -1 = down, 0 = none
  final bool isOwner;
  final bool isEdited;
  final DateTime? createdAt;
  final int repliesCount;
  final List<QuestionComment> replies;

  QuestionComment({
    required this.id,
    required this.questionId,
    required this.customerId,
    this.parentId,
    required this.userName,
    this.userAvatar,
    required this.body,
    this.image,
    this.upvotesCount = 0,
    this.downvotesCount = 0,
    this.score = 0,
    this.userVote = 0,
    this.isOwner = false,
    this.isEdited = false,
    this.createdAt,
    this.repliesCount = 0,
    this.replies = const [],
  });

  QuestionComment copyWith({
    String? body,
    int? upvotesCount,
    int? downvotesCount,
    int? score,
    int? userVote,
    bool? isEdited,
    int? repliesCount,
    List<QuestionComment>? replies,
  }) {
    return QuestionComment(
      id: id,
      questionId: questionId,
      customerId: customerId,
      parentId: parentId,
      userName: userName,
      userAvatar: userAvatar,
      body: body ?? this.body,
      image: image,
      upvotesCount: upvotesCount ?? this.upvotesCount,
      downvotesCount: downvotesCount ?? this.downvotesCount,
      score: score ?? this.score,
      userVote: userVote ?? this.userVote,
      isOwner: isOwner,
      isEdited: isEdited ?? this.isEdited,
      createdAt: createdAt,
      repliesCount: repliesCount ?? this.repliesCount,
      replies: replies ?? this.replies,
    );
  }

  factory QuestionComment.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '0') ?? 0;

    final rawReplies = json['replies'] as List? ?? [];
    return QuestionComment(
      id: toInt(json['id']),
      questionId: toInt(json['question_id']),
      customerId: toInt(json['customer_id']),
      parentId: json['parent_id'] != null ? toInt(json['parent_id']) : null,
      userName: json['user_name']?.toString() ?? 'User',
      userAvatar: json['user_avatar']?.toString(),
      body: json['body']?.toString() ?? '',
      image: json['image']?.toString(),
      upvotesCount: toInt(json['upvotes_count']),
      downvotesCount: toInt(json['downvotes_count']),
      score: toInt(json['score']),
      userVote: toInt(json['user_vote']),
      isOwner: json['is_owner'] == true || json['is_owner'] == 1,
      isEdited: json['is_edited'] == true || json['is_edited'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      repliesCount: toInt(json['replies_count']),
      replies: rawReplies
          .whereType<Map<String, dynamic>>()
          .map(QuestionComment.fromJson)
          .toList(),
    );
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!.toLocal());
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }
}
