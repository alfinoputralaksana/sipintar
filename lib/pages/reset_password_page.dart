import 'package:flutter/material.dart';
import '../services/supabase_auth_service.dart';
import 'login_page.dart';
import '../widgets/rotating_logo.dart';

class ResetPasswordPage extends StatefulWidget {
  final String? token;
  
  const ResetPasswordPage({super.key, this.token});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    // Periksa token yang diterima dari deep link
    if (widget.token != null) {
      print('Token diterima di ResetPasswordPage: ${widget.token}');
      // Validasi token tidak kosong
      if (widget.token!.isEmpty) {
        print('Token kosong, redirect ke login');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        });
      }
    } else {
      print('Tidak ada token yang diterima di ResetPasswordPage');
      // Redirect ke login jika tidak ada token
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      });
    }
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Helper method untuk validasi kekuatan password
  bool _hasStrongPassword(String password) {
    // Minimal harus mengandung huruf dan angka
    bool hasLetter = password.contains(RegExp(r'[a-zA-Z]'));
    bool hasDigit = password.contains(RegExp(r'[0-9]'));
    return hasLetter && hasDigit;
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    bool isValid = true;

    // Reset error messages
    setState(() {
      _newPasswordError = null;
      _confirmPasswordError = null;
    });

    // Validasi input dengan pesan error yang lebih spesifik
    if (newPassword.isEmpty) {
      setState(() {
        _newPasswordError = 'Password tidak boleh kosong';
        isValid = false;
      });
    } else if (newPassword.length < 6) {
      setState(() {
        _newPasswordError = 'Password minimal 6 karakter';
        isValid = false;
      });
    } else if (!_hasStrongPassword(newPassword)) {
      setState(() {
        _newPasswordError = 'Password harus mengandung huruf dan angka';
        isValid = false;
      });
    }

    if (confirmPassword.isEmpty) {
      setState(() {
        _confirmPasswordError = 'Konfirmasi password tidak boleh kosong';
        isValid = false;
      });
    } else if (newPassword != confirmPassword) {
      setState(() {
        _confirmPasswordError = 'Password tidak cocok';
        isValid = false;
      });
    }

    if (!isValid) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Update password menggunakan token dari URL
      if (widget.token != null) {
        print('Menggunakan token untuk update password: ${widget.token}');
        // Pastikan token digunakan saat memperbarui password
        await SupabaseAuthService.updatePassword(newPassword, token: widget.token);
      } else {
        print('Tidak ada token, menggunakan sesi saat ini untuk update password');
        await SupabaseAuthService.updatePassword(newPassword);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password berhasil diperbarui'),
            backgroundColor: Colors.green,
          ),
        );

        // Redirect ke halaman login
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui password: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    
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
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 20.0 : 40.0,
                vertical: 16.0,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    Center(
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
                        child: RotatingLogo(size: isSmallScreen ? 72 : 84),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Title
                    Text(
                      'Reset Password',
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
                    const SizedBox(height: 10),
                    
                    // Subtitle
                    Text(
                      'Buat password baru untuk akun Anda',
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
                    const SizedBox(height: 40),
                    
                    // New Password Field
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: TextFormField(
                        controller: _newPasswordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Password Baru',
                          labelStyle: TextStyle(
                            color: const Color(0xFFFFF9E5).withOpacity(0.8),
                          ),
                          hintText: 'Masukkan password baru',
                          hintStyle: TextStyle(
                            color: const Color(0xFFFFF9E5).withOpacity(0.5),
                          ),
                          errorText: _newPasswordError,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: const Color(0xFFFFF9E5).withOpacity(0.8),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                              color: const Color(0xFFFFF9E5).withOpacity(0.8),
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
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
                          if (!_hasStrongPassword(value)) {
                            return 'Password harus mengandung huruf dan angka';
                          }
                          return null;
                        },
                      ),
                    ),
                    
                    // Confirm Password Field
                    Container(
                      margin: const EdgeInsets.only(bottom: 30),
                      child: TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: !_isConfirmPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          labelStyle: TextStyle(
                            color: const Color(0xFFFFF9E5).withOpacity(0.8),
                          ),
                          hintText: 'Masukkan ulang password baru',
                          hintStyle: TextStyle(
                            color: const Color(0xFFFFF9E5).withOpacity(0.5),
                          ),
                          errorText: _confirmPasswordError,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: const Color(0xFFFFF9E5).withOpacity(0.8),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                              color: const Color(0xFFFFF9E5).withOpacity(0.8),
                            ),
                            onPressed: () {
                              setState(() {
                                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                              });
                            },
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
                            return 'Konfirmasi password tidak boleh kosong';
                          }
                          if (value != _newPasswordController.text) {
                            return 'Password tidak cocok';
                          }
                          return null;
                        },
                      ),
                    ),
                    
                    // Submit Button
                    Container(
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
                          onTap: _isLoading ? null : _updatePassword,
                          child: Center(
                            child: _isLoading
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
                                          strokeWidth: 3,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Memperbarui...',
                                        style: TextStyle(
                                          color: const Color(0xFF004030),
                                          fontWeight: FontWeight.bold,
                                          fontSize: isSmallScreen ? 16 : 18,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Simpan Password Baru',
                                    style: TextStyle(
                                      color: const Color(0xFF004030),
                                      fontWeight: FontWeight.bold,
                                      fontSize: isSmallScreen ? 16 : 18,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Back to Login Button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                        );
                      },
                      child: Text(
                        'Kembali ke Halaman Login',
                        style: TextStyle(
                          color: const Color(0xFFFFF9E5).withOpacity(0.8),
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}