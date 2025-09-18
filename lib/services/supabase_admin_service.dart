import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/admin.dart';
import '../models/user.dart' as models;
import 'supabase_core_service.dart';

/// Layanan untuk mengelola admin
class SupabaseAdminService {
  // Private constructor untuk mencegah instantiasi
  SupabaseAdminService._();
  
  // Mendapatkan instance Supabase client
  static SupabaseClient get _supabase => SupabaseCoreService.client;
  
  // Mendaftarkan admin baru
  static Future<AuthResponse?> adminSignUp({
    required String email,
    required String password,
    required String name,
    required String username,
    String? role,
  }) async {
    try {
      // Buat user di auth
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      
      if (authResponse.user == null) {
        throw Exception('Failed to create admin user');
      }
      
      // Tambahkan ke tabel admin
      await _supabase.from('admins').insert({
        'id': authResponse.user!.id,
        'name': name,
        'email': email,
        'username': username,
        'role': role ?? 'admin',
        'is_super': role == 'super_admin',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      
      return authResponse;
    } catch (e) {
      print('Error creating admin: $e');
      rethrow;
    }
  }
  
  // Mendapatkan profil admin berdasarkan ID
  static Future<Map<String, dynamic>?> getAdminProfile(String adminId) async {
    try {
      final response = await _supabase
          .from('admins')
          .select()
          .eq('id', adminId)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('Error getting admin profile: $e');
      return null;
    }
  }
  
  // Memeriksa apakah pengguna adalah admin
  static Future<bool> isAdmin(String userId) async {
    try {
      final response = await _supabase
          .from('admins')
          .select('id')
          .eq('id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }
  
  // Memeriksa apakah pengguna adalah super admin
  static Future<bool> isSuperAdmin([String? userId]) async {
    try {
      if (userId != null) {
        final response = await _supabase
            .from('admins')
            .select('is_super')
            .eq('id', userId)
            .maybeSingle();
        
        return response != null && response['is_super'] == true;
      } else {
        // Gunakan user saat ini jika userId tidak disediakan
        final user = _supabase.auth.currentUser;
        if (user == null) return false;
        
        final response = await _supabase
            .from('admins')
            .select('is_super')
            .eq('id', user.id)
            .maybeSingle();
        
        return response != null && response['is_super'] == true;
      }
    } catch (e) {
      print('Error checking super admin status: $e');
      return false;
    }
  }
  
  // Membuat admin baru
  static Future<void> createAdmin({
    required String email,
    required String password,
    required String name,
    required String username,
    bool isSuper = false,
  }) async {
    try {
      print('Creating admin: $name ($email) with username: $username');
      
      // Periksa apakah pengguna saat ini adalah super admin
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final isSuperAdminUser = await isSuperAdmin(currentUser.id);
      if (!isSuperAdminUser) {
        throw Exception('Only super admin can create new admin accounts');
      }
      
      // Periksa apakah email sudah terdaftar sebagai admin
      try {
        final existingAdmin = await _supabase
            .from('admins')
            .select('id')
            .eq('email', email)
            .maybeSingle();
            
        if (existingAdmin != null) {
          throw Exception('Admin dengan email ini sudah terdaftar');
        }
      } catch (e) {
        print('Error checking existing admin: $e');
        // Lanjutkan jika error karena RLS
      }
      
      // Periksa apakah username sudah digunakan
      try {
        final existingUsername = await _supabase
            .from('admins')
            .select('id')
            .eq('username', username)
            .maybeSingle();
            
        if (existingUsername != null) {
          throw Exception('Username sudah digunakan');
        }
      } catch (e) {
        print('Error checking existing username: $e');
        // Lanjutkan jika error karena RLS
      }
      
      print('Creating auth user for admin...');
      // Gunakan signUp untuk membuat user baru
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: null,
        data: {
          'name': name,
          'username': username,
        },
      );
      
      if (authResponse.user == null) {
        throw Exception('Failed to create admin user in auth');
      }
      
      print('Auth user created with ID: ${authResponse.user!.id}');
      
      // Konfirmasi email admin secara otomatis menggunakan fungsi RPC
      try {
        await _supabase.rpc(
          'confirm_admin_email',
          params: {
            'admin_id': authResponse.user!.id,
          },
        );
        print('Admin email confirmed via RPC for ID: ${authResponse.user!.id}');
      } catch (confirmError) {
        print('Error confirming admin email via RPC: $confirmError');
        // Lanjutkan proses meskipun konfirmasi email gagal
      }
      
      print('Adding admin to admins table...');
      // Gunakan fungsi RPC untuk menambahkan admin baru
      // Ini memungkinkan kita untuk melewati RLS policies
      try {
        await _supabase.rpc(
          'add_admin',
          params: {
            'admin_id': authResponse.user!.id,
            'admin_name': name,
            'admin_email': email,
            'admin_username': username,
            'admin_is_super': isSuper,
          },
        );
        print('Admin added successfully via RPC');
      } catch (rpcError) {
        print('Error using RPC add_admin: $rpcError');
        // Jika RPC tidak tersedia, coba insert langsung
        try {
          await _supabase.from('admins').insert({
            'id': authResponse.user!.id,
            'name': name,
            'email': email,
            'username': username,
            'is_super': isSuper,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          });
          print('Admin added successfully via direct insert');
        } catch (insertError) {
          print('Error with direct insert: $insertError');
          throw Exception('Failed to add admin to database: $insertError');
        }
      }
      
      print('Admin creation completed successfully');
    } catch (e) {
      print('Error creating admin: $e');
      rethrow;
    }
  }
  
  // Mendapatkan daftar admin sebagai stream
  static Stream<List<Map<String, dynamic>>> getAllAdmins() {
    return _supabase
        .from('admins')
        .stream(primaryKey: ['id'])
        .order('created_at');
  }
  
  // Mendapatkan daftar admin
  static Future<List<Admin>> getAdminList() async {
    try {
      final response = await _supabase
          .from('admins')
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response)
          .map((adminData) => Admin.fromJson(adminData))
          .toList();
    } catch (e) {
      print('Error getting admin list: $e');
      return [];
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
  
  // Mendapatkan jumlah pengguna
  static Future<int> getUserCount() async {
    try {
      final response = await _supabase
          .from('users')
          .select('*');
      return response.length;
    } catch (e) {
      print('Error getting user count: $e');
      return 0;
    }
  }
  
  // Mendapatkan jumlah makanan
  static Future<int> getFoodCount() async {
    try {
      final response = await _supabase
          .from('menu_makanan')
          .select('*');
      return response.length;
    } catch (e) {
      print('Error getting food count: $e');
      return 0;
    }
  }
  
  // Mendapatkan jumlah admin
  static Future<int> getAdminCount() async {
    try {
      final response = await _supabase
          .from('admins')
          .select('*');
      return response.length;
    } catch (e) {
      print('Error getting admin count: $e');
      return 0;
    }
  }
  
  // Mendapatkan admin berdasarkan ID
  static Future<Map<String, dynamic>?> getAdminById(String id) async {
    try {
      final response = await _supabase
          .from('admins')
          .select()
          .eq('id', id)
          .maybeSingle();
      return response;
    } catch (e) {
      print('Error getting admin by id: $e');
      return null;
    }
  }
  
  // Memperbarui admin
  static Future<void> updateAdmin({
    required String id,
    String? name,
    String? email,
    String? username,
    bool? isSuper,
  }) async {
    try {
      // Gunakan fungsi RPC untuk memperbarui admin
      // Ini memungkinkan kita untuk melewati RLS policies
      try {
        await _supabase.rpc(
          'update_admin',
          params: {
            'admin_id': id,
            'admin_name': name,
            'admin_email': email,
            'admin_username': username,
            'admin_is_super': isSuper,
          },
        );
        print('Admin updated successfully via RPC');
      } catch (rpcError) {
        print('Error using RPC update_admin: $rpcError');
        // Jika RPC tidak tersedia, coba update langsung
        final data = <String, dynamic>{
          'updated_at': DateTime.now().toIso8601String(),
        };
        
        if (name != null) data['name'] = name;
        if (email != null) data['email'] = email;
        if (username != null) data['username'] = username;
        if (isSuper != null) data['is_super'] = isSuper;
        
        await _supabase
            .from('admins')
            .update(data)
            .eq('id', id);
        print('Admin updated successfully via direct update');
      }
      
      // Update email di auth jika email berubah
      if (email != null) {
        try {
          await _supabase.auth.admin.updateUserById(
            id,
            attributes: AdminUserAttributes(email: email, emailConfirm: true),
          );
        } catch (authError) {
          print('Error updating auth email: $authError');
          // Lanjutkan meskipun update auth gagal
        }
      }
    } catch (e) {
      print('Error updating admin: $e');
      rethrow;
    }
  }
  
  // Memperbarui password pengguna
  static Future<void> updateUserPassword(String userId, String newPassword) async {
    try {
      // Prefer: panggil Edge Function yang berjalan dengan service role
      // Edge Function name: admin-update-password
      try {
        final response = await _supabase.functions.invoke(
          'admin-update-password',
          body: {
            'user_id': userId,
            'new_password': newPassword,
          },
        );

        // Jika fungsi tidak mengembalikan error, anggap sukses
        if (response.data != null) {
          print('Admin password updated via Edge Function: ${response.data}');
          return;
        }
      } catch (edgeFunctionError) {
        print('Edge Function admin-update-password not available: $edgeFunctionError');
        // Lanjutkan ke fallback
      }

      // Fallback: coba gunakan Auth Admin API (memerlukan service role)
      try {
        await _supabase.auth.admin.updateUserById(
          userId,
          attributes: AdminUserAttributes(password: newPassword),
        );
        print('Admin password updated via Auth Admin API');
        return;
      } catch (authError) {
        print('Auth Admin API failed: $authError');
        // Jika Auth Admin API gagal, throw exception untuk trigger fallback di UI
        throw Exception('Password tidak bisa diubah langsung. Sistem akan mengirim email reset password.');
      }
    } catch (e) {
      print('Error updating user password: $e');
      rethrow;
    }
  }
  
  // Menghapus admin
  static Future<void> deleteAdmin(String id) async {
    try {
      // Periksa apakah pengguna saat ini adalah super admin
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final isSuperAdminUser = await isSuperAdmin(currentUser.id);
      if (!isSuperAdminUser) {
        throw Exception('Only super admin can delete admin accounts');
      }

      // Coba gunakan fungsi RPC untuk menghapus admin (melewati RLS bila tersedia)
      try {
        final result = await _supabase.rpc(
          'delete_admin',
          params: {
            'admin_id': id,
          },
        );
        // Jika RPC mengembalikan sesuatu, anggap sukses
        if (result != null) {
          return;
        }
      } catch (rpcError) {
        // Jika RPC tidak tersedia atau gagal, lanjutkan dengan delete langsung
        print('RPC delete_admin unavailable or failed: $rpcError');
      }

      // Fallback: hapus langsung dari tabel admins
      await _supabase
          .from('admins')
          .delete()
          .eq('id', id);
      
      // Catatan: Penghapusan user dari Supabase Auth harus dilakukan melalui dashboard Supabase
      // karena memerlukan hak admin Supabase
    } catch (e) {
      print('Error deleting admin: $e');
      rethrow;
    }
  }
}