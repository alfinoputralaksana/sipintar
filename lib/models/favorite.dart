class Favorite {
  final int id;
  final String userId;
  final int foodId;
  final String foodName;
  final String? imageUrl;
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.userId,
    required this.foodId,
    required this.foodName,
    this.imageUrl,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'],
      userId: json['user_id'],
      foodId: json['food_id'],
      foodName: json['food_name'],
      imageUrl: json['image_url'],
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
      'created_at': createdAt.toIso8601String(),
    };
  }
}