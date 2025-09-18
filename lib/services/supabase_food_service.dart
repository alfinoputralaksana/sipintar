import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../models/food.dart';
import 'supabase_core_service.dart';
import 'image_cache_service.dart';

class SupabaseFoodService {
  final SupabaseClient _supabase = SupabaseCoreService.client;

  /// Mendapatkan daftar makanan dengan preload gambar
  Future<List<Food>> getFoodDataList() async {
    try {
      final response = await _supabase
          .from('menu_makanan')
          .select()
          .order('nama_makanan');

      final List<Food> foods = (response as List)
          .map((data) => Food.fromJson(data))
          .toList();

      // Preload gambar untuk mempercepat loading
      _preloadFoodImages(foods);

      return foods;
    } catch (e) {
      print('Error getting food data: $e');
      return [];
    }
  }

  /// Preload gambar makanan untuk caching
  void _preloadFoodImages(List<Food> foods) {
    final imageUrls = foods
        .where((food) => food.foto != null && food.foto!.isNotEmpty)
        .map((food) => food.foto!)
        .toList();

    if (imageUrls.isNotEmpty) {
      // Preload gambar secara asynchronous
      ImageCacheService.preloadImages(imageUrls);
    }
  }

  /// Upload gambar makanan dengan optimasi
  Future<String> uploadFoodImage(File imageFile) async {
    try {
      final fileName = 'food_${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      final filePath = 'food_images/$fileName';

      // Upload file dengan optimasi
      await _supabase.storage
          .from('food-images')
          .upload(filePath, imageFile, fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: false,
          ));

      // Dapatkan URL publik
      final imageUrl = _supabase.storage
          .from('food-images')
          .getPublicUrl(filePath);

      // Preload gambar yang baru diupload
      ImageCacheService.preloadImage(imageUrl);

      return imageUrl;
    } catch (e) {
      print('Error uploading food image: $e');
      rethrow;
    }
  }

  /// Create makanan baru
  Future<String> createFood(Food food, [File? imageFile]) async {
    try {
      Map<String, dynamic> foodData = food.toJson();
      
      // Upload image if provided
      if (imageFile != null) {
        final imageUrl = await uploadFoodImage(imageFile);
        foodData['foto'] = imageUrl;
      }
      
      final response = await _supabase
          .from('menu_makanan')
          .insert(foodData)
          .select('id')
          .single();
      
      return response['id'];
    } catch (e) {
      print('Error creating food: $e');
      rethrow;
    }
  }

  /// Update makanan
  Future<void> updateFood(Food food, [File? imageFile]) async {
    try {
      Map<String, dynamic> foodData = food.toJson();
      
      // Upload image if provided
      if (imageFile != null) {
        final imageUrl = await uploadFoodImage(imageFile);
        foodData['foto'] = imageUrl;
      }
      
      await _supabase
          .from('menu_makanan')
          .update(foodData)
          .eq('id', food.id);

      // Preload gambar jika ada perubahan
      if (food.foto != null && food.foto!.isNotEmpty) {
        ImageCacheService.preloadImage(food.foto!);
      }
    } catch (e) {
      print('Error updating food: $e');
      rethrow;
    }
  }

  /// Hapus makanan
  Future<void> deleteFood(String id) async {
    try {
      // Dapatkan data makanan terlebih dahulu untuk menghapus gambar
      final foodData = await _supabase
          .from('menu_makanan')
          .select('foto')
          .eq('id', id)
          .single();

      // Hapus data makanan
      await _supabase
          .from('menu_makanan')
          .delete()
          .eq('id', id);

      // Hapus gambar dari storage jika ada
      if (foodData['foto'] != null && foodData['foto'].isNotEmpty) {
        try {
          final imageUrl = foodData['foto'];
          // Extract path from URL - handle both full URLs and relative paths
          String imagePath;
          if (imageUrl.contains('/storage/v1/object/public/food-images/')) {
            // Full Supabase URL format
            imagePath = imageUrl.split('/storage/v1/object/public/food-images/').last;
          } else if (imageUrl.contains('/food-images/')) {
            // Relative path format
            imagePath = imageUrl.split('/food-images/').last;
          } else {
            // Assume it's already just the filename
            imagePath = imageUrl.split('/').last;
          }
          
          print('Deleting image: $imagePath');
          await _supabase.storage
              .from('food-images')
              .remove([imagePath]);
        } catch (e) {
          print('Error deleting image from storage: $e');
        }
      }
    } catch (e) {
      print('Error deleting food: $e');
      rethrow;
    }
  }

  /// Hapus semua makanan
  Future<void> deleteAllFood() async {
    try {
      print('Starting delete all foods operation...');
      
      // Dapatkan semua data makanan terlebih dahulu untuk menghapus gambar
      final foodDataList = await _supabase
          .from('menu_makanan')
          .select('id, foto');
      
      print('Found ${foodDataList.length} foods to delete');

      // Hapus semua data makanan satu per satu untuk kompatibilitas dengan RLS
      int deletedCount = 0;
      for (final foodData in foodDataList) {
        try {
          await _supabase
              .from('menu_makanan')
              .delete()
              .eq('id', foodData['id']);
          deletedCount++;
          print('Deleted food ${deletedCount}/${foodDataList.length}: ${foodData['id']}');
        } catch (e) {
          print('Error deleting food with ID ${foodData['id']}: $e');
          // Continue with other foods even if one fails
        }
      }
      
      print('Successfully deleted $deletedCount out of ${foodDataList.length} food records from database');

      // Hapus gambar dari storage jika ada
      int deletedImages = 0;
      for (final foodData in foodDataList) {
        if (foodData['foto'] != null && foodData['foto'].isNotEmpty) {
          try {
            final imageUrl = foodData['foto'];
            // Extract path from URL - handle both full URLs and relative paths
            String imagePath;
            if (imageUrl.contains('/storage/v1/object/public/food-images/')) {
              // Full Supabase URL format
              imagePath = imageUrl.split('/storage/v1/object/public/food-images/').last;
            } else if (imageUrl.contains('/food-images/')) {
              // Relative path format
              imagePath = imageUrl.split('/food-images/').last;
            } else {
              // Assume it's already just the filename
              imagePath = imageUrl.split('/').last;
            }
            
            print('Deleting image: $imagePath');
            await _supabase.storage
                .from('food-images')
                .remove([imagePath]);
            deletedImages++;
          } catch (e) {
            print('Error deleting image from storage: $e');
            // Continue with other images even if one fails
          }
        }
      }
      
      print('Successfully deleted $deletedImages images from storage');
    } catch (e) {
      print('Error deleting all foods: $e');
      rethrow;
    }
  }

  /// Dapatkan makanan berdasarkan ID
  Future<Food?> getFoodById(String id) async {
    try {
      final response = await _supabase
          .from('menu_makanan')
          .select()
          .eq('id', id)
          .single();

      final food = Food.fromJson(response);

      // Preload gambar
      if (food.foto != null && food.foto!.isNotEmpty) {
        ImageCacheService.preloadImage(food.foto!);
      }

      return food;
    } catch (e) {
      print('Error getting food by ID: $e');
      return null;
    }
  }

  /// Cari makanan berdasarkan nama
  Future<List<Food>> searchFoods(String query) async {
    try {
      final response = await _supabase
          .from('menu_makanan')
          .select()
          .ilike('nama_makanan', '%$query%')
          .order('nama_makanan');

      final List<Food> foods = (response as List)
          .map((data) => Food.fromJson(data))
          .toList();

      // Preload gambar untuk hasil pencarian
      _preloadFoodImages(foods);

      return foods;
    } catch (e) {
      print('Error searching foods: $e');
      return [];
    }
  }

  /// Dapatkan makanan berdasarkan kategori
  Future<List<Food>> getFoodsByCategory(String category) async {
    try {
      final response = await _supabase
          .from('menu_makanan')
          .select()
          .eq('kategori', category)
          .order('nama_makanan');

      final List<Food> foods = (response as List)
          .map((data) => Food.fromJson(data))
          .toList();

      // Preload gambar untuk kategori
      _preloadFoodImages(foods);

      return foods;
    } catch (e) {
      print('Error getting foods by category: $e');
      return [];
    }
  }

  /// Import makanan dari CSV
  Future<void> importFoodsFromCsv(String csvData) async {
    try {
      // Parse CSV data
      final lines = csvData.split('\n');
      final headers = lines[0].split(',');
      
      for (int i = 1; i < lines.length; i++) {
        if (lines[i].trim().isEmpty) continue;
        
        // Parse CSV line dengan handling untuk quoted fields
        final values = _parseCsvLine(lines[i]);
        if (values.length < headers.length) continue;

        final foodData = <String, dynamic>{};
        
        // Map CSV columns to database columns
        for (int j = 0; j < headers.length; j++) {
          final header = headers[j].trim();
          final value = values[j].trim();
          
          // Handle different column names and data types
          switch (header) {
            case 'nama_makanan':
              foodData['nama_makanan'] = value;
              break;
            case 'kategori':
              foodData['kategori'] = value.toLowerCase();
              break;
            case 'foto':
              foodData['foto'] = value;
              break;
            case 'deskripsi_menu':
              foodData['deskripsi_menu'] = value;
              break;
            case 'komposisi':
              foodData['komposisi'] = value;
              break;
            case 'berat_g':
              foodData['berat_g'] = double.tryParse(value) ?? 0.0;
              break;
            case 'energi_kkal':
              foodData['energi_kkal'] = double.tryParse(value) ?? 0.0;
              break;
            case 'protein_gram':
              foodData['protein_gram'] = double.tryParse(value) ?? 0.0;
              break;
            case 'lemak_gram':
              foodData['lemak_gram'] = double.tryParse(value) ?? 0.0;
              break;
            case 'karbohidrat_gram':
              foodData['karbohidrat_gram'] = double.tryParse(value) ?? 0.0;
              break;
            case 'gula_gram':
              foodData['gula_gram'] = double.tryParse(value) ?? 0.0;
              break;
            case 'natrium_mg':
              foodData['natrium_mg'] = double.tryParse(value) ?? 0.0;
              break;
            case 'serat_gram':
              foodData['serat_gram'] = double.tryParse(value) ?? 0.0;
              break;
            case 'zat_besi_mg':
              foodData['zat_besi_mg'] = double.tryParse(value) ?? 0.0;
              break;
            case 'kalsium_mg':
              foodData['kalsium_mg'] = double.tryParse(value) ?? 0.0;
              break;
            case 'skor_zat_gizi':
              foodData['skor_zat_gizi'] = int.tryParse(value) ?? 0;
              break;
            case 'protein_persen':
              foodData['protein_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'lemak_persen':
              foodData['lemak_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'gula_persen':
              foodData['gula_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'garam_persen':
              foodData['garam_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'serat_persen':
              foodData['serat_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'zat_besi_persen':
              foodData['zat_besi_persen'] = int.tryParse(value) ?? 0;
              break;
            case 'kalsium_persen':
              foodData['kalsium_persen'] = int.tryParse(value) ?? 0;
              break;
          }
        }

        // Set default values
        foodData['is_active'] = true;
        foodData['created_at'] = DateTime.now().toIso8601String();
        foodData['updated_at'] = DateTime.now().toIso8601String();

        // Insert food data
        await _supabase
            .from('menu_makanan')
            .insert(foodData);
      }
    } catch (e) {
      print('Error importing foods from CSV: $e');
      rethrow;
    }
  }

  /// Parse CSV line dengan handling untuk quoted fields
  List<String> _parseCsvLine(String line) {
    final List<String> result = [];
    final StringBuffer currentField = StringBuffer();
    bool inQuotes = false;
    
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(currentField.toString().trim());
        currentField.clear();
      } else {
        currentField.write(char);
      }
    }
    
    // Add the last field
    result.add(currentField.toString().trim());
    
    return result;
  }
}