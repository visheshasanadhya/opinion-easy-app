class SubCategModel {
  final int? id;
  final int? categoryId;
  final String? name;
  final String? description;
  final bool? status;
  final int? leftQuestionCount;
  final String? createdAt;
  final String? updatedAt;

  SubCategModel({
    this.id,
    this.categoryId,
    this.name,
    this.description,
    this.status,
    this.leftQuestionCount,
    this.createdAt,
    this.updatedAt,
  });

  factory SubCategModel.fromJson(Map<String, dynamic> json) {
    return SubCategModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      categoryId: json['category_id'] is int
          ? json['category_id'] as int
          : int.tryParse(json['category_id']?.toString() ?? ''),
      name: json['name']?.toString(),
      description: json['description']?.toString(),
      status: json['status'] == true ||
          json['status'] == 1 ||
          json['status'] == '1',
      leftQuestionCount: json['left_question_count'] != null
          ? (json['left_question_count'] is int
              ? json['left_question_count'] as int
              : int.tryParse(json['left_question_count'].toString()) ?? 0)
          : 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'status': status,
      'left_question_count': leftQuestionCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
