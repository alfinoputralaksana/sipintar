import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:app_links/app_links.dart';
import 'supabase_config.dart';
import 'services/supabase_core_service.dart';
import 'widgets/auth_wrapper.dart';
import 'pages/landing_page.dart';
import 'pages/login_page.dart';
import 'pages/reset_password_page.dart';
import 'pages/admin/admin_dashboard_page.dart';
import 'pages/reset_password_otp_page.dart';

void main() async {
  // Pastikan Flutter binding diinisialisasi terlebih dahulu
  WidgetsFlutterBinding.ensureInitialized();
  
  bool supabaseInitialized = false;
  
  try {
    await SupabaseCoreService.initialize();
    supabaseInitialized = true;
    print('Supabase initialized successfully');
  } catch (e) {
    print('Supabase initialization failed: $e');
    // Continue without Supabase - aplikasi tetap bisa berjalan
  }
  
  // Jalankan aplikasi dengan error handling yang lebih baik
  runApp(MyApp(supabaseInitialized: supabaseInitialized));
}

class MyApp extends StatefulWidget {
  final bool supabaseInitialized;
  
  const MyApp({super.key, required this.supabaseInitialized});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AppLinks? _appLinks;
  bool _isDeepLinkHandled = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi deep links dengan error handling
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      // Web: tangani parameter ?code untuk password recovery/magic link
      if (kIsWeb) {
        final Uri uri = Uri.base;
        final String? code = uri.queryParameters['code'];
        final String? type = uri.queryParameters['type'];
        if (code != null && code.isNotEmpty) {
          try {
            // Tukarkan code menjadi sesi Supabase (untuk recovery/magic-link)
            await SupabaseCoreService.client.auth.exchangeCodeForSession(code);
            print('Exchange code success for type: ${type ?? 'unknown'}');
          } catch (e) {
            print('Failed to exchange code for session: $e');
          }
          if (mounted) {
            // Arahkan ke halaman reset password
            Future.microtask(() {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const ResetPasswordPage(),
                ),
                (route) => false,
              );
            });
          }
          return;
        }
      }

      // Mobile: gunakan app_links untuk deep link custom scheme
      _appLinks = AppLinks();

      // Menangani deep link saat aplikasi dibuka dari deep link
      final appLink = await _appLinks!.getInitialAppLink();
      if (appLink != null) {
        _handleDeepLink(appLink);
      }

      // Menangani deep link saat aplikasi sudah berjalan
      _appLinks!.uriLinkStream.listen((uri) {
        _handleDeepLink(uri);
      }, onError: (error) {
        print('Deep link stream error: $error');
      });
    } catch (e) {
      print('Error initializing deep links: $e');
      // Aplikasi tetap bisa berjalan tanpa deep links
    }
  }

  void _handleDeepLink(Uri uri) {
    try {
      print('Deep link diterima: $uri');
      _isDeepLinkHandled = true;
      
      if (uri.scheme == 'sipintar' && uri.host == 'reset-password') {
        // Ekstrak token dari query parameters atau fragment
        String? token;
        
        // Coba ambil dari query parameters
        token = uri.queryParameters['token'];
        
        // Jika tidak ada di query parameters, coba ambil dari fragment
        if (token == null && uri.fragment.isNotEmpty) {
          final fragmentParams = Uri.splitQueryString(uri.fragment);
          token = fragmentParams['access_token'] ?? fragmentParams['token'];
        }
        
        print('Token reset password: $token');
        
        // Navigasi ke halaman reset password
        if (mounted) {
          // Gunakan navigasi untuk membuka halaman reset password dengan token
          Future.delayed(Duration.zero, () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => ResetPasswordPage(token: token),
              ),
              (route) => false,
            );
          });
        }
      }
    } catch (e) {
      print('Error handling deep link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sipintar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A9782),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      // Penting untuk Web: hormati path awal dari browser
      initialRoute: kIsWeb ? (Uri.base.path.isEmpty ? '/' : Uri.base.path) : '/',
      routes: {
        '/': (context) => widget.supabaseInitialized ? const AuthWrapper() : const LandingPage(),
        '/login': (context) => const LoginPage(),
        '/reset-password': (context) {
          // Ambil token dari deep link (mobile) — web memakai exchange di startup
          final args = ModalRoute.of(context)?.settings.arguments;
          String? token;
          if (args is Map<String, dynamic>) {
            token = args['token'] as String?;
          }
          return ResetPasswordPage(token: token);
        },
        '/reset-password-otp': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final String email = (args is Map<String, dynamic> ? (args['email'] as String? ?? '') : '');
          return ResetPasswordOtpPage(email: email);
        },
        '/admin': (context) => const AdminDashboardPage(),
      },
      onGenerateRoute: (settings) {
        try {
          // Handle deep link untuk reset password
          if (settings.name != null && settings.name!.startsWith('/reset-password')) {
            final uri = Uri.parse(settings.name!);
            final token = uri.queryParameters['token'];
            return MaterialPageRoute(
              builder: (context) => ResetPasswordPage(token: token),
              settings: settings,
            );
          }
        } catch (e) {
          print('Error generating route: $e');
        }
        return null;
      },
      // Tambahkan error handling untuk navigasi
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const LandingPage(),
        );
      },
    );
  }

  @override
  void dispose() {
    _appLinks = null;
    super.dispose();
  }
}




