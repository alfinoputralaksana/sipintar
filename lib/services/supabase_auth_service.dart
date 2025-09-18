import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_core_service.dart';
import 'package:flutter/foundation.dart';

/// Layanan untuk mengelola autentikasi pengguna
class SupabaseAuthService {
  // Private constructor untuk mencegah instantiasi
  SupabaseAuthService._();
  
  // Mendapatkan instance Supabase client
  static SupabaseClient get _supabase => SupabaseCoreService.client;
  
  // Pendaftaran pengguna baru
  static Future<AuthResponse?> signUp({
    required String email,
    required String password,
    required String name,
    required String school,
    required String username,
  }) async {
    try {
      print('Starting signUp process for: $email');
      
      // Periksa username dan email terlebih dahulu
      print('Checking if username exists before registration');
      bool usernameExists = await isUsernameExists(username);
      if (usernameExists) {
        throw Exception('Username sudah digunakan');
      }
      
      print('Checking if email exists before registration');
      bool emailExists = await isEmailExists(email);
      if (emailExists) {
        throw Exception('Email sudah terdaftar');
      }
      
      // Lakukan signup auth
      print('Creating auth user');
      AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: null,
        data: {
          'name': name,
          'school': school,
          'username': username,
        },
      );

      print('Auth response received: ${response.user != null ? 'User created' : 'User null'}');
      
      if (response.user != null) {
        print('User ID: ${response.user!.id}');
        
        // Metode 1: Gunakan fungsi register_user yang melewati RLS
        try {
          print('Using register_user function to insert user profile');
          final result = await _supabase.rpc(
            'register_user',
            params: {
              'user_id': response.user!.id,
              'user_name': name,
              'user_email': email,
              'user_school': school,
              'user_username': username,
            },
          );
          print('User registration successful with register_user function: $result');
        } catch (rpcError) {
          print('Error using register_user function: $rpcError');
          
          // Metode 2: Coba dengan insert biasa
          try {
            print('Attempting to insert user profile into users table directly');
            final userData = {
              'id': response.user!.id,
              'name': name,
              'email': email,
              'school': school,
              'username': username,
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            };
            print('User data to insert: $userData');
            
            final result = await _supabase
              .from('users')
              .insert(userData)
              .select();
            
            print('Direct insert successful, result: $result');
          } catch (insertError) {
            print('Error with direct insert: $insertError');
            
            // Metode 3: Gunakan execute_sql sebagai fallback terakhir
            try {
              print('Trying execute_sql method as last resort');
              final sqlQuery = '''
              INSERT INTO users (id, name, email, school, username, created_at, updated_at)
              VALUES ('${response.user!.id}', '$name', '$email', '$school', '$username', '${DateTime.now().toIso8601String()}', '${DateTime.now().toIso8601String()}')
              '''; 
              
              await _supabase.rpc('execute_sql', params: {'query': sqlQuery});
              print('execute_sql method successful');
            } catch (sqlError) {
              print('All insertion methods failed. Last error: $sqlError');
              throw Exception('Gagal menyimpan profil pengguna setelah mencoba semua metode. Silakan hubungi administrator.');
            }
          }
        }
      }

      return response;
    } catch (e) {
      print('Error during sign up: $e');
      rethrow;
    }
  }

  // Login dengan email dan password
  static Future<Map<String, dynamic>?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('SIGN IN WITH EMAIL: $email');
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      print('AUTH RESPONSE: ${response.user != null ? 'User authenticated' : 'Authentication failed'}');
      
      if (response.user != null) {
        print('USER ID: ${response.user!.id}');
        // Cek apakah user ada di tabel admins terlebih dahulu
        final adminData = await _supabase
            .from('admins')
            .select()
            .eq('id', response.user!.id)
            .maybeSingle();
            
        print('ADMIN DATA FROM ADMINS TABLE: $adminData');
        
        if (adminData != null) {
          print('ADMIN DATA FOUND: $adminData');
          return {
            'user': response.user,
            'profile': adminData,
            'isAdmin': true,
          };
        }
        
        // Jika bukan admin, cek apakah user ada di tabel users
        final userData = await _supabase
            .from('users')
            .select()
            .eq('id', response.user!.id)
            .maybeSingle();
            
        print('USER DATA FROM USERS TABLE: $userData');
        
        if (userData != null) {
          return {
            'user': response.user,
            'profile': userData,
            'isAdmin': false,
          };
        }
        
        // User ada di auth tapi tidak ada di tabel users atau admins
        return {
          'user': response.user,
          'profile': null,
          'isAdmin': false,
        };
      }
      
      return null;
    } catch (e) {
      print('Error during sign in: $e');
      rethrow;
    }
  }

  // Login dengan username dan password
  static Future<Map<String, dynamic>?> signInWithUsername({
    required String username,
    required String password,
  }) async {
    try {
      print('SIGN IN WITH USERNAME: $username');

      final trimmed = username.trim();

      // 1) Jika input tampak seperti email, coba login langsung
      if (trimmed.contains('@')) {
        print('INPUT LOOKS LIKE EMAIL, TRY DIRECT SIGN-IN');
        final directResult = await signIn(email: trimmed, password: password);
        if (directResult != null) {
          return directResult;
        }
        print('DIRECT SIGN-IN FAILED, CONTINUE WITH USERNAME LOOKUP');
      }

      // 2) Coba dapatkan email admin via RPC untuk menghindari RLS pada tabel admins
      try {
        print('TRYING RPC get_admin_email_by_username');
        final rpcEmail = await _supabase.rpc(
          'get_admin_email_by_username',
          params: {'p_username': trimmed},
        );
        print('RPC RESULT (admin email): $rpcEmail');
        if (rpcEmail != null && rpcEmail is String && rpcEmail.isNotEmpty) {
          final adminSignIn = await signIn(email: rpcEmail, password: password);
          print('ADMIN LOGIN RESULT VIA RPC: $adminSignIn');
          if (adminSignIn != null) return adminSignIn;
        }
      } catch (rpcError) {
        print('RPC get_admin_email_by_username failed: $rpcError');
      }

      // 3) Fallback: Cari user biasa berdasarkan username (jika kebijakan RLS mengizinkan)
      print('CHECKING USERS TABLE FOR USERNAME');
      try {
        final userData = await _supabase
            .from('users')
            .select('email')
            .eq('username', trimmed)
            .maybeSingle();
        print('USER DATA FROM USERS TABLE: $userData');
        if (userData != null && userData['email'] != null) {
          final userSignIn = await signIn(
            email: userData['email'],
            password: password,
          );
          print('USER LOGIN RESULT: $userSignIn');
          return userSignIn;
        }
      } catch (userLookupError) {
        print('User lookup failed (possibly due to RLS): $userLookupError');
      }

      // Jika semua cara gagal, kembalikan null
      print('USERNAME NOT FOUND OR SIGN-IN FAILED');
      return null;
    } catch (e) {
      print('Error during sign in with username: $e');
      rethrow;
    }
  }

  // Logout
  static Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      print('Error during sign out: $e');
      rethrow;
    }
  }

  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      // Tentukan redirect URL berdasarkan platform
      final String redirectUrl = kIsWeb
          ? '${Uri.base.origin}/reset-password'
          : 'sipintar://reset-password';

      // Langsung coba kirim reset password email
      // Supabase akan handle sendiri jika email tidak terdaftar
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: redirectUrl,
      );
    } catch (e) {
      print('Error during password reset: $e');
      
      // Handle specific Supabase errors
      if (e.toString().toLowerCase().contains('user not found') || 
          e.toString().toLowerCase().contains('email not found')) {
        throw Exception('Email tidak terdaftar dalam sistem');
      } else if (e.toString().toLowerCase().contains('rate limit')) {
        throw Exception('Terlalu banyak permintaan. Silakan tunggu beberapa menit.');
      } else {
        rethrow;
      }
    }
  }

  // Update password
  static Future<void> updatePassword(String newPassword, {String? token}) async {
    try {
      if (token != null) {
        // Jika ada token, gunakan untuk update password
        await _supabase.auth.updateUser(
          UserAttributes(password: newPassword),
        );
      } else {
        // Jika tidak ada token, update password untuk user yang sedang login
        await _supabase.auth.updateUser(
          UserAttributes(password: newPassword),
        );
      }
    } catch (e) {
      print('Error updating password: $e');
      rethrow;
    }
  }
  
  // Resend email confirmation
  static Future<void> resendConfirmationEmail(String email) async {
    try {
      await _supabase.auth.resend(email: email, type: OtpType.signup);
    } catch (e) {
      print('Error resending confirmation email: $e');
      rethrow;
    }
  }

  // Kirim OTP untuk reset password
  static Future<void> sendOtpRecovery(String email) async {
    try {
      // Langsung coba kirim OTP
      // Supabase akan handle sendiri jika email tidak terdaftar
      await _supabase.auth.signInWithOtp(
        email: email,
      );
      
      print('OTP recovery sent successfully to: $email');
    } catch (e) {
      print('Error sending OTP recovery: $e');
      
      // Handle specific errors
      if (e.toString().toLowerCase().contains('user not found') ||
          e.toString().toLowerCase().contains('email not found')) {
        throw Exception('Email tidak terdaftar dalam sistem');
      } else if (e.toString().toLowerCase().contains('rate limit') || 
          e.toString().toLowerCase().contains('over_email_send_rate_limit')) {
        throw Exception('Terlalu banyak permintaan. Silakan tunggu 30 detik sebelum mencoba lagi.');
      } else if (e.toString().toLowerCase().contains('network')) {
        throw Exception('Koneksi internet bermasalah. Silakan coba lagi.');
      } else if (e.toString().toLowerCase().contains('email')) {
        throw Exception('Email tidak valid atau tidak terdaftar.');
      } else {
        throw Exception('Gagal mengirim OTP. Silakan coba lagi.');
      }
    }
  }

  // Verifikasi OTP (password recovery)
  static Future<void> verifyOtpRecovery({required String email, required String otp}) async {
    try {
      await _supabase.auth.verifyOTP(
        token: otp,
        type: OtpType.recovery,
        email: email,
      );
    } catch (e) {
      print('Error verifying OTP: $e');
      rethrow;
    }
  }

  // Check if username exists
  static Future<bool> isUsernameExists(String username) async {
    try {
      final response = await _supabase
          .from('users')
          .select('username')
          .eq('username', username)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking username: $e');
      return false;
    }
  }

  // Check if email exists
  static Future<bool> isEmailExists(String email) async {
    try {
      final response = await _supabase
          .from('users')
          .select('email')
          .eq('email', email)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking email: $e');
      return false;
    }
  }

  // Check if admin email exists
  static Future<bool> isAdminEmailExists(String email) async {
    try {
      final response = await _supabase
          .from('admins')
          .select('email')
          .eq('email', email)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking admin email: $e');
      return false;
    }
  }

  // Check if admin username exists
  static Future<bool> isAdminUsernameExists(String username) async {
    try {
      final response = await _supabase
          .from('admins')
          .select('username')
          .eq('username', username)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking admin username: $e');
      return false;
    }
  }

  // Get user by username
  static Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('username', username)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('Error getting user by username: $e');
      return null;
    }
  }

  // Get admin by username
  static Future<Map<String, dynamic>?> getAdminByUsername(String username) async {
    try {
      final response = await _supabase
          .from('admins')
          .select()
          .eq('username', username)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('Error getting admin by username: $e');
      return null;
    }
  }
}