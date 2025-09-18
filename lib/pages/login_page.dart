import 'package:flutter/material.dart';
import 'dart:async';
import '../services/supabase_auth_service.dart';
import 'main_app.dart';
import 'register_page.dart';
import 'admin/admin_dashboard_page.dart';
// import 'reset_password_otp_page.dart';
import '../widgets/rotating_logo.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isResettingPassword = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Menampilkan dialog lupa password
  void _showForgotPasswordDialog(BuildContext context) {
    _emailController.clear();
    _isResettingPassword = false;
    
    // Controller untuk OTP dan password baru
    final otpController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    
    // State untuk modal
    bool isOtpSent = false;
    bool isOtpVerified = false;
    bool isPasswordVisible = false;
    bool isConfirmPasswordVisible = false;
    bool isSubmitting = false;
    bool isResendDisabled = false;
    int resendCountdown = 0;
    String currentEmail = '';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Text('Lupa Password'),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  // Step 1: Input Email
                  if (!isOtpSent) ...[
                const Text(
                      'Masukkan email Anda untuk menerima kode OTP',
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'Masukkan email Anda',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  enabled: !_isResettingPassword,
                ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                onPressed: _isResettingPassword
                    ? null
                    : () async {
                        final email = _emailController.text.trim();
                        if (email.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Email tidak boleh kosong'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Format email tidak valid'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        setState(() {
                          _isResettingPassword = true;
                        });

                        try {
                            // Validasi email eksis sebelum kirim (cek di users dan admins)
                            // Langsung kirim OTP untuk recovery
                            // Supabase akan handle sendiri jika email tidak terdaftar
                            await SupabaseAuthService.sendOtpRecovery(email);
                                  
                          if (context.mounted) {
                                    setState(() {
                                      isOtpSent = true;
                                      currentEmail = email;
                                      _isResettingPassword = false;
                                    });
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Kode OTP telah dikirim ke email Anda'),
                                        backgroundColor: Colors.green,
                                        behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            setState(() {
                              _isResettingPassword = false;
                            });
                            
                            String errorMessage = 'Gagal mengirim OTP';
                            if (e.toString().toLowerCase().contains('tidak terdaftar') ||
                                e.toString().toLowerCase().contains('user not found') ||
                                e.toString().toLowerCase().contains('email not found')) {
                              errorMessage = 'Email tidak terdaftar dalam sistem';
                            } else if (e.toString().toLowerCase().contains('network')) {
                              errorMessage = 'Koneksi internet bermasalah. Silakan coba lagi.';
                            } else if (e.toString().toLowerCase().contains('rate limit') ||
                                     e.toString().toLowerCase().contains('over_email_send_rate_limit')) {
                              errorMessage = 'Terlalu banyak permintaan. Silakan tunggu beberapa menit.';
                            }
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(errorMessage),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF004030),
                  foregroundColor: Colors.white,
                ),
                child: _isResettingPassword
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                            : const Text('Kirim Kode OTP'),
                      ),
                    ),
                  ],
                  
                  // Step 2: Input OTP
                  if (isOtpSent && !isOtpVerified) ...[
                    Text(
                      'Kode OTP telah dikirim ke:\n$currentEmail',
                      style: const TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: 'Kode OTP (6 digit)',
                        hintText: 'Masukkan kode OTP',
                        prefixIcon: const Icon(Icons.lock_clock),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    final otp = otpController.text.trim();
                                    if (otp.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Kode OTP tidak boleh kosong'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                      return;
                                    }
                                    if (otp.length != 6) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Kode OTP harus 6 digit'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                      return;
                                    }

                                    setState(() {
                                      isSubmitting = true;
                                    });

                                    try {
                                      await SupabaseAuthService.verifyOtpRecovery(
                                        email: currentEmail,
                                        otp: otp,
                                      );
                                      
                                      if (context.mounted) {
                                        setState(() {
                                          isOtpVerified = true;
                                          isSubmitting = false;
                                        });
                                        
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Kode OTP berhasil diverifikasi'),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        setState(() {
                                          isSubmitting = false;
                                        });
                                        
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Kode OTP salah: ${e.toString()}'),
                                            backgroundColor: Colors.red,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF004030),
                              foregroundColor: Colors.white,
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text('Verifikasi OTP'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: (isSubmitting || isResendDisabled)
                              ? null
                              : () async {
                                  setState(() {
                                    isSubmitting = true;
                                  });

                                  try {
                                    // Clear OTP field before resending
                                    otpController.clear();
                                    
                                    // Add delay to prevent rate limiting
                                    await Future.delayed(const Duration(seconds: 2));
                                    
                                    // Send new OTP
                                    await SupabaseAuthService.sendOtpRecovery(currentEmail);
                                    
                                    if (context.mounted) {
                                      setState(() {
                                        isSubmitting = false;
                                        isResendDisabled = true;
                                        resendCountdown = 30;
                                      });
                                      
                                      // Start countdown timer
                                      Timer.periodic(const Duration(seconds: 1), (timer) {
                                        if (context.mounted) {
                                          setState(() {
                                            resendCountdown--;
                                          });
                                          
                                          if (resendCountdown <= 0) {
                                            setState(() {
                                              isResendDisabled = false;
                                            });
                                            timer.cancel();
                                          }
                                        } else {
                                          timer.cancel();
                                        }
                                      });
                                      
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Kode OTP baru telah dikirim ke email Anda'),
                                          backgroundColor: Colors.green,
                                          behavior: SnackBarBehavior.floating,
                                          duration: Duration(seconds: 3),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      setState(() {
                                        isSubmitting = false;
                                      });
                                      
                                      String errorMessage = 'Gagal mengirim ulang OTP';
                                      if (e.toString().toLowerCase().contains('rate limit') || 
                                          e.toString().toLowerCase().contains('over_email_send_rate_limit')) {
                                        errorMessage = 'Terlalu banyak permintaan. Silakan tunggu 30 detik sebelum mencoba lagi.';
                                      } else if (e.toString().toLowerCase().contains('network')) {
                                        errorMessage = 'Koneksi internet bermasalah. Silakan coba lagi.';
                                      } else if (e.toString().toLowerCase().contains('email')) {
                                        errorMessage = 'Email tidak valid atau tidak terdaftar.';
                                      }
                                      
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(errorMessage),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                          duration: Duration(seconds: 5),
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : isResendDisabled
                                  ? Text('Tunggu ${resendCountdown}s')
                                  : const Text('Kirim Ulang'),
                        ),
                      ],
                    ),
                  ],
                  
                  // Step 3: Input Password Baru
                  if (isOtpVerified) ...[
                    const Text(
                      'Kode OTP berhasil diverifikasi!\nSilakan masukkan password baru Anda',
                      style: TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: newPasswordController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        hintText: 'Masukkan password baru',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                          icon: Icon(
                            isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password tidak boleh kosong';
                        }
                        if (value.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
                          return 'Password harus mengandung huruf dan angka';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: !isConfirmPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Password',
                        hintText: 'Masukkan ulang password baru',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              isConfirmPasswordVisible = !isConfirmPasswordVisible;
                            });
                          },
                          icon: Icon(
                            isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Konfirmasi password tidak boleh kosong';
                        }
                        if (value != newPasswordController.text) {
                          return 'Password tidak cocok';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final newPassword = newPasswordController.text.trim();
                                final confirmPassword = confirmPasswordController.text.trim();
                                
                                if (newPassword.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password tidak boleh kosong'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                
                                if (newPassword.length < 6) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password minimal 6 karakter'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                
                                if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*\d)').hasMatch(newPassword)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password harus mengandung huruf dan angka'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                
                                if (newPassword != confirmPassword) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password tidak cocok'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }

                                setState(() {
                                  isSubmitting = true;
                                });

                                try {
                                  await SupabaseAuthService.updatePassword(newPassword);
                                  
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Password berhasil diperbarui! Silakan login dengan password baru'),
                                        backgroundColor: Colors.green,
                                        behavior: SnackBarBehavior.floating,
                                        duration: Duration(seconds: 4),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    setState(() {
                                      isSubmitting = false;
                                    });
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Gagal memperbarui password: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF004030),
                          foregroundColor: Colors.white,
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Simpan Password Baru'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              if (!isOtpVerified)
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final isMediumScreen = screenSize.width >= 600 && screenSize.width < 900; // kept for future responsive tweaks
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF004030),
              const Color(0xFF4A9782),
              const Color(0xFF6BBF9A),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 20.0 : 40.0,
                  vertical: 16.0,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: IntrinsicHeight(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: isSmallScreen ? 40 : 60),
                          
                          // Animated Logo dan Judul
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 800),
                            tween: Tween(begin: 0.0, end: 1.0),
                            builder: (context, value, child) {
                              return Transform.translate(
                                offset: Offset(0, 50 * (1 - value)),
                                child: Opacity(
                                  opacity: value,
                                  child: Center(
                                    child: Column(
                                      children: [
                                        // Animated Logo Container
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1200),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, logoValue, child) {
                                            return Transform.scale(
                                              scale: 0.5 + (0.5 * logoValue),
                                              child: Container(
                                                width: isSmallScreen ? 100 : 120,
                                                height: isSmallScreen ? 100 : 120,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                    colors: [
                                                      const Color(0xFFFFF9E5).withOpacity(0.3),
                                                      const Color(0xFFFFF9E5).withOpacity(0.1),
                                                    ],
                                                  ),
                                                  borderRadius: BorderRadius.circular(isSmallScreen ? 50 : 60),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withOpacity(0.2),
                                                      blurRadius: 20,
                                                      offset: const Offset(0, 10),
                                                    ),
                                                  ],
                                                ),
                                                child: RotatingLogo(size: isSmallScreen ? 72 : 84, enabled: false),
                                              ),
                                            );
                                          },
                                        ),
                                        SizedBox(height: isSmallScreen ? 20 : 28),
                                        // Animated Title
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1000),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, titleValue, child) {
                                            return Transform.translate(
                                              offset: Offset(0, 30 * (1 - titleValue)),
                                              child: Opacity(
                                                opacity: titleValue,
                                                child: Text(
                                                  'Selamat Datang Kembali',
                                                  style: TextStyle(
                                                    fontSize: isSmallScreen ? 26 : 32,
                                                    fontWeight: FontWeight.bold,
                                                    color: const Color(0xFFFFF9E5),
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black.withOpacity(0.3),
                                                        offset: const Offset(0, 2),
                                                        blurRadius: 4,
                                                      ),
                                                    ],
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        SizedBox(height: isSmallScreen ? 8 : 12),
                                        // Animated Subtitle
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1200),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, subtitleValue, child) {
                                            return Transform.translate(
                                              offset: Offset(0, 20 * (1 - subtitleValue)),
                                              child: Opacity(
                                                opacity: subtitleValue,
                                                child: Text(
                                                  'Masuk ke akun Sipintar Anda',
                                                  style: TextStyle(
                                                    fontSize: isSmallScreen ? 16 : 18,
                                                    color: const Color(0xFFFFF9E5).withOpacity(0.9),
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black.withOpacity(0.2),
                                                        offset: const Offset(0, 1),
                                                        blurRadius: 2,
                                                      ),
                                                    ],
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          SizedBox(height: isSmallScreen ? 40 : 60),
                          
                          // Animated Form Fields
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 1000),
                            tween: Tween(begin: 0.0, end: 1.0),
                            builder: (context, formValue, child) {
                              return Transform.translate(
                                offset: Offset(0, 100 * (1 - formValue)),
                                child: Opacity(
                                  opacity: formValue,
                                  child: Container(
                                    padding: EdgeInsets.all(isSmallScreen ? 24 : 32),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          const Color(0xFFFFF9E5).withOpacity(0.15),
                                          const Color(0xFFFFF9E5).withOpacity(0.05),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: const Color(0xFFFFF9E5).withOpacity(0.2),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        // Animated Username Field
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 800),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, fieldValue, child) {
                                            return Transform.translate(
                                              offset: Offset(-50 * (1 - fieldValue), 0),
                                              child: Opacity(
                                                opacity: fieldValue,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(16),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.1),
                                                        blurRadius: 10,
                                                        offset: const Offset(0, 5),
                                                      ),
                                                    ],
                                                  ),
                                                  child: TextFormField(
                                                    controller: _usernameController,
                                                    keyboardType: TextInputType.text,
                                                    style: const TextStyle(
                                                      color: Color(0xFFFFF9E5),
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                    decoration: InputDecoration(
                                                      labelText: 'Username',
                                                      labelStyle: const TextStyle(
                                                        color: Color(0xFFFFF9E5),
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                      prefixIcon: const Icon(
                                                        Icons.account_circle_rounded,
                                                        color: Color(0xFFFFF9E5),
                                                        size: 24,
                                                      ),
                                                      filled: true,
                                                      fillColor: const Color(0xFFFFF9E5).withOpacity(0.1),
                                                      border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: BorderSide.none,
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: BorderSide(
                                                          color: const Color(0xFFFFF9E5).withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: const BorderSide(
                                                          color: Color(0xFFFFF9E5),
                                                          width: 2,
                                                        ),
                                                      ),
                                                      contentPadding: const EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 18,
                                                      ),
                                                    ),
                                                    validator: (value) {
                                                      if (value == null || value.isEmpty) {
                                                        return 'Username tidak boleh kosong';
                                                      }
                                                      return null;
                                                    },
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated Password Field
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1000),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, fieldValue, child) {
                                            return Transform.translate(
                                              offset: Offset(50 * (1 - fieldValue), 0),
                                              child: Opacity(
                                                opacity: fieldValue,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(16),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.1),
                                                        blurRadius: 10,
                                                        offset: const Offset(0, 5),
                                                      ),
                                                    ],
                                                  ),
                                                  child: TextFormField(
                                                    controller: _passwordController,
                                                    obscureText: !_isPasswordVisible,
                                                    style: const TextStyle(
                                                      color: Color(0xFFFFF9E5),
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                    decoration: InputDecoration(
                                                      labelText: 'Password',
                                                      labelStyle: const TextStyle(
                                                        color: Color(0xFFFFF9E5),
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                      prefixIcon: const Icon(
                                                        Icons.lock_rounded,
                                                        color: Color(0xFFFFF9E5),
                                                        size: 24,
                                                      ),
                                                      suffixIcon: AnimatedSwitcher(
                                                        duration: const Duration(milliseconds: 200),
                                                        child: IconButton(
                                                          key: ValueKey(_isPasswordVisible),
                                                          icon: Icon(
                                                            _isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                                            color: const Color(0xFFFFF9E5),
                                                            size: 24,
                                                          ),
                                                          onPressed: () {
                                                            setState(() {
                                                              _isPasswordVisible = !_isPasswordVisible;
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                      filled: true,
                                                      fillColor: const Color(0xFFFFF9E5).withOpacity(0.1),
                                                      border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: BorderSide.none,
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: BorderSide(
                                                          color: const Color(0xFFFFF9E5).withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        borderSide: const BorderSide(
                                                          color: Color(0xFFFFF9E5),
                                                          width: 2,
                                                        ),
                                                      ),
                                                      contentPadding: const EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 18,
                                                      ),
                                                    ),
                                                    validator: (value) {
                                                      if (value == null || value.isEmpty) {
                                                        return 'Password tidak boleh kosong';
                                                      }
                                                      if (value.length < 6) {
                                                        return 'Password minimal 6 karakter';
                                                      }
                                                      return null;
                                                    },
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 16 : 20),
                                        
                                        // Animated Forgot Password
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1200),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, forgotValue, child) {
                                            return Transform.translate(
                                              offset: Offset(0, 20 * (1 - forgotValue)),
                                              child: Opacity(
                                                opacity: forgotValue,
                                                child: Align(
                                                  alignment: Alignment.centerRight,
                                                  child: TextButton(
                                                    onPressed: () {
                                                      _showForgotPasswordDialog(context);
                                                    },
                                                    style: TextButton.styleFrom(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    ),
                                                    child: Text(
                                                      'Lupa Password?',
                                                      style: TextStyle(
                                                        color: const Color(0xFFFFF9E5).withOpacity(0.8),
                                                        fontSize: isSmallScreen ? 13 : 14,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 24 : 32),
                                        
                                        // Animated Login Button
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 1400),
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          builder: (context, buttonValue, child) {
                                            return Transform.translate(
                                              offset: Offset(0, 50 * (1 - buttonValue)),
                                              child: Opacity(
                                                opacity: buttonValue,
                                                child: Container(
                                                  width: double.infinity,
                                                  height: isSmallScreen ? 56 : 60,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topLeft,
                                                      end: Alignment.bottomRight,
                                                      colors: [
                                                        const Color(0xFFFFF9E5),
                                                        const Color(0xFFE8D5B7),
                                                      ],
                                                    ),
                                                    borderRadius: BorderRadius.circular(20),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.2),
                                                        blurRadius: 15,
                                                        offset: const Offset(0, 8),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    child: InkWell(
                                                      borderRadius: BorderRadius.circular(20),
                                                      onTap: _isLoading ? null : () async {
                                                        if (_formKey.currentState!.validate()) {
                                                          setState(() {
                                                            _isLoading = true;
                                                          });
                                                          
                                                          try {
                                                            final loginResult = await SupabaseAuthService.signInWithUsername(
                                                              username: _usernameController.text.trim(),
                                                              password: _passwordController.text,
                                                            );
                                                            
                                                            if (mounted) {
                                                              if (loginResult != null) {
                                                                // Debug: Tampilkan nilai loginResult dan isAdmin
                                                                print('LOGIN RESULT: $loginResult');
                                                                print('IS ADMIN VALUE: ${loginResult['isAdmin']}');
                                                                print('IS ADMIN TYPE: ${loginResult['isAdmin'].runtimeType}');
                                                                
                                                                // Cek apakah user adalah admin dengan pengecekan yang lebih fleksibel
                                                                if (loginResult['isAdmin'] == true || loginResult['isAdmin'] is bool && loginResult['isAdmin']) {
                                                                  print('REDIRECTING TO ADMIN PAGE');
                                                                  // Arahkan ke halaman admin
                                                                  Navigator.pushReplacement(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                      builder: (context) => const AdminDashboardPage(),
                                                                    ),
                                                                  );
                                                                } else {
                                                                  print('REDIRECTING TO USER PAGE');
                                                                  // Arahkan ke halaman user biasa
                                                                  Navigator.pushReplacement(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                      builder: (context) => const MainApp(),
                                                                    ),
                                                                  );
                                                                }
                                                              } else {
                                                                throw Exception('Login gagal');
                                                              }
                                                            }
                                                          } catch (e) {
                                                            if (mounted) {
                                                              String errorMessage = 'Login gagal: ${e.toString()}';
                                                              String? userEmail;
                                                               
                                                              // Periksa apakah error adalah "Email not confirmed"
                                                              if (e.toString().contains('Email not confirmed')) {
                                                                // Coba dapatkan email dari username
                                                                try {
                                                                  final userData = await SupabaseAuthService.getUserByUsername(_usernameController.text.trim());
                                                                  if (userData != null) {
                                                                    userEmail = userData['email'];
                                                                  }
                                                                } catch (e) {
                                                                  print('Error getting user email: $e');
                                                                }
                                                                
                                                                // Tampilkan dialog konfirmasi email
                                                                showDialog(
                                                                  context: context,
                                                                  builder: (BuildContext context) {
                                                                    return AlertDialog(
                                                                      shape: RoundedRectangleBorder(
                                                                        borderRadius: BorderRadius.circular(20),
                                                                      ),
                                                                      title: const Text('Email Belum Dikonfirmasi'),
                                                                      content: Column(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          const Text(
                                                                            'Anda perlu mengkonfirmasi email Anda sebelum dapat login. Silakan periksa kotak masuk email Anda dan klik tautan konfirmasi yang telah dikirimkan.'
                                                                          ),
                                                                          const SizedBox(height: 16),
                                                                          if (userEmail != null)
                                                                            const Text(
                                                                              'Tidak menerima email konfirmasi?',
                                                                              style: TextStyle(fontWeight: FontWeight.bold),
                                                                            ),
                                                                        ],
                                                                      ),
                                                                      actions: [
                                                                        if (userEmail != null)
                                                                          TextButton(
                                                                            onPressed: () async {
                                                                              try {
                                                                                await SupabaseAuthService.resendConfirmationEmail(userEmail!);
                                                                                if (mounted) {
                                                                                  Navigator.of(context).pop();
                                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                                    SnackBar(
                                                                                      content: Text('Email konfirmasi telah dikirim ulang ke $userEmail'),
                                                                                      backgroundColor: Colors.green,
                                                                                      behavior: SnackBarBehavior.floating,
                                                                                    ),
                                                                                  );
                                                                                }
                                                                              } catch (e) {
                                                                                if (mounted) {
                                                                                  Navigator.of(context).pop();
                                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                                    SnackBar(
                                                                                      content: Text('Gagal mengirim ulang email: ${e.toString()}'),
                                                                                      backgroundColor: Colors.red,
                                                                                      behavior: SnackBarBehavior.floating,
                                                                                    ),
                                                                                  );
                                                                                }
                                                                              }
                                                                            },
                                                                            child: const Text('Kirim Ulang Email'),
                                                                          ),
                                                                        TextButton(
                                                                          onPressed: () {
                                                                            Navigator.of(context).pop();
                                                                          },
                                                                          child: const Text('OK'),
                                                                        ),
                                                                      ],
                                                                    );
                                                                  },
                                                                );
                                                              } else {
                                                                // Untuk error lainnya, tampilkan SnackBar biasa
                                                                ScaffoldMessenger.of(context).showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(errorMessage),
                                                                    backgroundColor: Colors.red,
                                                                    behavior: SnackBarBehavior.floating,
                                                                    shape: RoundedRectangleBorder(
                                                                      borderRadius: BorderRadius.circular(12),
                                                                    ),
                                                                  ),
                                                                );
                                                              }
                                                            }
                                                          } finally {
                                                            if (mounted) {
                                                              setState(() {
                                                                _isLoading = false;
                                                              });
                                                            }
                                                          }
                                                        }
                                                      },
                                                      child: Center(
                                                        child: _isLoading
                                                            ? const SizedBox(
                                                                width: 24,
                                                                height: 24,
                                                                child: CircularProgressIndicator(
                                                                  strokeWidth: 2.5,
                                                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
                                                                ),
                                                              )
                                                            : Text(
                                                                'Masuk',
                                                                style: TextStyle(
                                                                  fontSize: isSmallScreen ? 18 : 20,
                                                                  fontWeight: FontWeight.bold,
                                                                  color: const Color(0xFF004030),
                                                                  letterSpacing: 0.5,
                                                                ),
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          SizedBox(height: isSmallScreen ? 32 : 40),
                          
                          // Animated Register Link
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 1600),
                            tween: Tween(begin: 0.0, end: 1.0),
                            builder: (context, registerValue, child) {
                              return Transform.translate(
                                offset: Offset(0, 30 * (1 - registerValue)),
                                child: Opacity(
                                  opacity: registerValue,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Belum punya akun? ',
                                        style: TextStyle(
                                          color: const Color(0xFFFFF9E5).withOpacity(0.8),
                                          fontSize: isSmallScreen ? 15 : 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => const RegisterPage(),
                                            ),
                                          );
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                const Color(0xFFFFF9E5).withOpacity(0.2),
                                                const Color(0xFFFFF9E5).withOpacity(0.1),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: const Color(0xFFFFF9E5).withOpacity(0.3),
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            'Daftar',
                                            style: TextStyle(
                                              color: const Color(0xFFFFF9E5),
                                              fontSize: isSmallScreen ? 15 : 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }


}