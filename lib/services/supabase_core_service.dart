import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';

/// Layanan inti untuk mengelola koneksi Supabase
class SupabaseCoreService {
  // Private constructor untuk mencegah instantiasi
  SupabaseCoreService._();
  
  // Supabase client
  static SupabaseClient? _supabase;
  static bool _isInitialized = false;
  
  // Initialize Supabase
  static Future<void> initialize() async {
    try {
      if (_isInitialized) {
        print('Supabase already initialized');
        return;
      }
      
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        // Supabase Flutter secara default sudah menyimpan sesi pengguna
        // menggunakan Shared Preferences atau Hive
      );
      _supabase = Supabase.instance.client;
      _isInitialized = true;
      print('Supabase initialized successfully');
    } catch (e) {
      print('Failed to initialize Supabase: $e');
      _isInitialized = false;
      rethrow;
    }
  }
  
  static SupabaseClient get client {
    if (!_isInitialized || _supabase == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }
    return _supabase!;
  }
  
  static bool get isInitialized => _isInitialized;
  
  // Convert Google Drive URL to direct access URL
  static String convertGoogleDriveUrl(String? driveUrl) {
    try {
      if (driveUrl == null || driveUrl.isEmpty) {
        return '';
      }
      
      // Check if it's a Google Drive URL
      if (driveUrl.contains('drive.google.com/file/d/')) {
        // Extract file ID from Google Drive URL
        final regex = RegExp(r'/file/d/([a-zA-Z0-9_-]+)');
        final match = regex.firstMatch(driveUrl);
        
        if (match != null) {
          final fileId = match.group(1);
          // Convert to direct access URL
          return 'https://drive.google.com/uc?export=view&id=$fileId';
        }
      } else if (driveUrl.contains('drive.google.com/uc?')) {
        // Already in direct format
        return driveUrl;
      }
      
      // If not a Google Drive URL, return as is
      return driveUrl;
    } catch (e) {
      print('Error converting Google Drive URL: $e');
      return driveUrl ?? '';
    }
  }
  
  // Mendapatkan pengguna saat ini
  static User? getCurrentUser() {
    try {
      if (!_isInitialized || _supabase == null) {
        return null;
      }
      return _supabase!.auth.currentUser;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }
  
  // Mendapatkan perubahan status otentikasi
  static Stream<AuthState>? getAuthStateChanges() {
    try {
      if (!_isInitialized || _supabase == null) {
        return null;
      }
      return _supabase!.auth.onAuthStateChange;
    } catch (e) {
      print('Error getting auth state changes: $e');
      return null;
    }
  }
  
  // Reset initialization state (for testing or re-initialization)
  static void reset() {
    _supabase = null;
    _isInitialized = false;
  }
}