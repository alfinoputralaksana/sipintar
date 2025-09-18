class History {
  final int id;
  final String userId;
  final int foodId;
  final String foodName;
  final String? imageUrl;
  final String activityType; // 'view', 'favorite', etc.
  final DateTime createdAt;

  History({
    required this.id,
    required this.userId,
    required this.foodId,
    required this.foodName,
    this.imageUrl,
    required this.activityType,
    required this.createdAt,
  });

  factory History.fromJson(Map<String, dynamic> json) {
    return History(
      id: json['id'],
      userId: json['user_id'],
      foodId: json['food_id'],
      foodName: json['food_name'],
      imageUrl: json['image_url'],
      activityType: json['activity_type'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'food_id': foodId,
      'food_name': foodName,
      'image_url': imageUrl,
      'activity_type': activityType,
      'created_at': createdAt.toIso8601String(),
    };
  }
}