import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../pages/landing_page.dart';
import '../pages/main_app.dart';
import '../pages/reset_password_page.dart';
import '../services/supabase_core_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      // Periksa apakah Supabase sudah diinisialisasi
      if (!SupabaseCoreService.isInitialized) {
        print('Supabase not initialized, showing landing page');
        return const LandingPage();
      }

      // Periksa apakah ada deep link untuk reset password
      final deepLinkUri = ModalRoute.of(context)?.settings.name;
      if (deepLinkUri != null && deepLinkUri.startsWith('/reset-password')) {
        final uri = Uri.parse(deepLinkUri);
        String? token = uri.queryParameters['token'];
        
        // Jika tidak ada di query parameters, coba ambil dari fragment
        if (token == null && uri.fragment.isNotEmpty) {
          final fragmentParams = Uri.splitQueryString(uri.fragment);
          token = fragmentParams['access_token'] ?? fragmentParams['token'];
        }
        
        return ResetPasswordPage(token: token);
      }
      
      // Periksa apakah ada sesi yang tersimpan
      final currentSession = SupabaseCoreService.client.auth.currentSession;
      
      // Jika ada sesi yang tersimpan, langsung arahkan ke MainApp
      if (currentSession != null) {
        return const MainApp();
      }
      
      // Kita akan mengandalkan AuthChangeEvent.passwordRecovery di StreamBuilder untuk menangani reset password
      
      // Jika tidak ada sesi tersimpan, gunakan StreamBuilder untuk mendengarkan perubahan auth
      final authStream = SupabaseCoreService.getAuthStateChanges();
      if (authStream == null) {
        print('Auth stream not available, showing landing page');
        return const LandingPage();
      }
      
      return StreamBuilder<AuthState>(
        stream: authStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          if (snapshot.hasError) {
            print('Auth stream error: ${snapshot.error}');
            return const LandingPage();
          }
          
          if (snapshot.hasData) {
            // Periksa jika ini adalah event password recovery
            if (snapshot.data!.event == AuthChangeEvent.passwordRecovery) {
              final token = snapshot.data!.session?.accessToken;
              return ResetPasswordPage(token: token);
            }
            
            // User is logged in
            if (snapshot.data!.event == AuthChangeEvent.signedIn && 
                snapshot.data!.session != null) {
              return const MainApp();
            }
          }
          
          // User is not logged in
          return const LandingPage();
        },
      );
    } catch (e) {
      print('Supabase Auth error: $e');
      // If Supabase is not available, show landing page
      return const LandingPage();
    }
  }
}