import 'package:supabase_flutter/supabase_flutter.dart';

class Admin {
  final String id;
  final String name;
  final String email;
  final String username;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSuper; // Super admin memiliki akses penuh

  Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.createdAt,
    required this.updatedAt,
    this.isSuper = false,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isSuper: json['is_super'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_super': isSuper,
    };
  }
}