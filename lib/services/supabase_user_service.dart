import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as models;
import 'supabase_core_service.dart';

/// Layanan untuk mengelola profil pengguna
class SupabaseUserService {
  // Private constructor untuk mencegah instantiasi
  SupabaseUserService._();
  
  // Mendapatkan instance Supabase client
  static SupabaseClient get _supabase => SupabaseCoreService.client;
  
  // Mendapatkan profil pengguna berdasarkan ID
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }
  
  // Memperbarui profil pengguna
  static Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      data['updated_at'] = DateTime.now().toIso8601String();
      
      await _supabase
          .from('users')
          .update(data)
          .eq('id', userId);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }
  
  // Mendapatkan daftar pengguna
  static Future<List<models.AppUser>> getUserList() async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response)
          .map((userData) => models.AppUser.fromJson(userData))
          .toList();
    } catch (e) {
      print('Error getting user list: $e');
      return [];
    }
  }
  
  // Menambahkan riwayat makanan pengguna
  static Future<void> addToHistory({
    required String userId,
    required String foodId,
    required String foodName,
    required Map<String, dynamic> nutritionData,
    String? imageUrl,
  }) async {
    try {
      await _supabase.from('history').insert({
        'user_id': userId,
        'food_id': foodId,
        'food_name': foodName,
        'nutrition_data': nutritionData,
        'image_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error adding to history: $e');
      rethrow;
    }
  }
  
  // Mendapatkan riwayat makanan pengguna sebagai stream
  static Stream<List<Map<String, dynamic>>> streamUserHistory(String userId) {
    return _supabase
        .from('history')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }
  
  // Menghapus semua riwayat pengguna
  static Future<void> clearUserHistory(String userId) async {
    try {
      await _supabase
          .from('history')
          .delete()
          .eq('user_id', userId);
    } catch (e) {
      print('Error clearing user history: $e');
      rethrow;
    }
  }
  
  // Menghapus semua riwayat pengguna (alias untuk clearUserHistory)
  static Future<void> clearHistory(String userId) async {
    await clearUserHistory(userId);
  }
  
  // Menghapus item riwayat tertentu
  static Future<void> removeHistoryItem(int historyId) async {
    try {
      await _supabase
          .from('history')
          .delete()
          .eq('id', historyId);
    } catch (e) {
      print('Error removing history item: $e');
      rethrow;
    }
  }
  
  // Mendapatkan favorit pengguna
  static Future<List<Map<String, dynamic>>> getUserFavorites(String userId) async {
    try {
      final response = await _supabase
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
  
  // Menambahkan ke favorit
  static Future<void> addToFavorites({
    required String userId,
    required String foodId,
    required String foodName,
    String? imageUrl,
  }) async {
    try {
      await _supabase.from('favorites').insert({
        'user_id': userId,
        'food_id': foodId,
        'food_name': foodName,
        'image_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error adding to favorites: $e');
      rethrow;
    }
  }
  
  // Menghapus dari favorit
  static Future<void> removeFromFavorites({
    required String userId,
    required String foodId,
  }) async {
    try {
      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('food_id', foodId);
    } catch (e) {
      print('Error removing from favorites: $e');
      rethrow;
    }
  }
  
  // Memeriksa apakah makanan sudah difavoritkan
  static Future<bool> isFoodFavorited({
    required String userId,
    required String foodId,
  }) async {
    try {
      final response = await _supabase
          .from('favorites')
          .select('id')
          .eq('user_id', userId)
          .eq('food_id', foodId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking if food is favorited: $e');
      return false;
    }
  }
}