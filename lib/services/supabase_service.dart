// File ini mengekspor semua layanan Supabase untuk memudahkan penggunaan

export 'supabase_core_service.dart';
export 'supabase_auth_service.dart';
export 'supabase_user_service.dart';
export 'supabase_admin_service.dart';
export 'supabase_food_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../models/food.dart';
import 'supabase_core_service.dart';
import 'supabase_user_service.dart';
import 'supabase_food_service.dart';

// Kelas ini hanya untuk kompatibilitas dengan kode lama
// Gunakan layanan spesifik untuk fungsi yang lebih terorganisir
class SupabaseService {
  // Private constructor untuk mencegah instantiasi
  SupabaseService._();
  
  // Metode dari SupabaseCoreService
  static User? getCurrentUser() => SupabaseCoreService.getCurrentUser();
  static Stream<AuthState>? getAuthStateChanges() => SupabaseCoreService.getAuthStateChanges();
  static String convertGoogleDriveUrl(String? driveUrl) => SupabaseCoreService.convertGoogleDriveUrl(driveUrl);
  
  // Metode dari SupabaseUserService
  static Future<List<Map<String, dynamic>>> getUserHistory(String userId) async {
    try {
      final response = await SupabaseCoreService.client
          .from('history')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting user history: $e');
      return [];
    }
  }
  
  static Future<void> clearHistory(String userId) => SupabaseUserService.clearHistory(userId);
  static Future<void> removeHistoryItem(int historyId) => SupabaseUserService.removeHistoryItem(historyId);
  static Future<void> addToHistory({required String userId, required String foodId, required String foodName, String? imageUrl, String activityType = 'view'}) async {
    try {
      await SupabaseCoreService.client.from('history').insert({
        'user_id': userId,
        'food_id': foodId,
        'food_name': foodName,
        'image_url': imageUrl,
        'activity_type': activityType,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error adding to history: $e');
      rethrow;
    }
  }
  
  // Metode dari SupabaseUserService untuk favorit
  static Future<List<Map<String, dynamic>>> getUserFavorites(String userId) async {
    try {
      final response = await SupabaseCoreService.client
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting user favorites: $e');
      return [];
    }
  }
  
  static Future<void> addToFavorites({required String userId, required String foodId, required String foodName, String? imageUrl}) => 
      SupabaseUserService.addToFavorites(userId: userId, foodId: foodId, foodName: foodName, imageUrl: imageUrl);
  
  static Future<void> removeFromFavorites({required String userId, required String foodId}) => 
      SupabaseUserService.removeFromFavorites(userId: userId, foodId: foodId);
  
  static Future<bool> isFoodFavorited({required String userId, required String foodId}) => 
      SupabaseUserService.isFoodFavorited(userId: userId, foodId: foodId);
      
  // Metode dari SupabaseFoodService
  static Future<List<Food>> getFoodDataList() {
    final foodService = SupabaseFoodService();
    return foodService.getFoodDataList();
  }
  
  static Future<String> uploadFoodImage(File imageFile) {
    final foodService = SupabaseFoodService();
    return foodService.uploadFoodImage(imageFile);
  }
  
  static Future<void> updateFood(Food food) {
    final foodService = SupabaseFoodService();
    return foodService.updateFood(food);
  }
  
  static Future<void> deleteFood(String id) {
    final foodService = SupabaseFoodService();
    return foodService.deleteFood(id);
  }
  
  static Future<Food?> getFoodById(String id) {
    final foodService = SupabaseFoodService();
    return foodService.getFoodById(id);
  }
  
  // Metode dari SupabaseUserService untuk profil
  static Future<Map<String, dynamic>?> getUserProfile(String userId) => SupabaseUserService.getUserProfile(userId);
  static Future<void> updateUserProfile(String userId, Map<String, dynamic> data) => SupabaseUserService.updateUserProfile(userId, data);
}