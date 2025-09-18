import 'package:flutter/material.dart';
import '../services/supabase_auth_service.dart';
import 'login_page.dart';
import '../widgets/rotating_logo.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _schoolController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _schoolController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final isMediumScreen = screenSize.width >= 600 && screenSize.width < 900; // reserved for future use
    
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
                          SizedBox(height: isSmallScreen ? 30 : 50),
                          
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
                                                  'Buat Akun Baru',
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
                                                  'Bergabung dengan Sipintar',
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
                                        // Animated Name Field
                                        _buildAnimatedField(
                                          controller: _nameController,
                                          label: 'Nama Lengkap',
                                          icon: Icons.person_rounded,
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Nama tidak boleh kosong';
                                            }
                                            return null;
                                          },
                                          animationDelay: 800,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated Email Field
                                        _buildAnimatedField(
                                          controller: _emailController,
                                          label: 'Email',
                                          icon: Icons.email_rounded,
                                          keyboardType: TextInputType.emailAddress,
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Email tidak boleh kosong';
                                            }
                                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                            if (!emailRegex.hasMatch(value)) {
                                              return 'Format email tidak valid';
                                            }
                                            return null;
                                          },
                                          animationDelay: 1000,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated School Field
                                        _buildAnimatedField(
                                          controller: _schoolController,
                                          label: 'Nama Sekolah',
                                          icon: Icons.school_rounded,
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Nama sekolah tidak boleh kosong';
                                            }
                                            if (value.length < 3) {
                                              return 'Nama sekolah minimal 3 karakter';
                                            }
                                            return null;
                                          },
                                          animationDelay: 1200,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated Username Field
                                        _buildAnimatedField(
                                          controller: _usernameController,
                                          label: 'Username',
                                          icon: Icons.account_circle_rounded,
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Username tidak boleh kosong';
                                            }
                                            if (value.length < 3) {
                                              return 'Username minimal 3 karakter';
                                            }
                                            return null;
                                          },
                                          animationDelay: 1400,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated Password Field
                                        _buildAnimatedPasswordField(
                                          controller: _passwordController,
                                          label: 'Password',
                                          isVisible: _isPasswordVisible,
                                          onVisibilityChanged: (value) {
                                            setState(() {
                                              _isPasswordVisible = value;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Password tidak boleh kosong';
                                            }
                                            if (value.length < 6) {
                                              return 'Password minimal 6 karakter';
                                            }
                                            return null;
                                          },
                                          animationDelay: 1600,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 20 : 24),
                                        
                                        // Animated Confirm Password Field
                                        _buildAnimatedPasswordField(
                                          controller: _confirmPasswordController,
                                          label: 'Konfirmasi Password',
                                          isVisible: _isConfirmPasswordVisible,
                                          onVisibilityChanged: (value) {
                                            setState(() {
                                              _isConfirmPasswordVisible = value;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Konfirmasi password tidak boleh kosong';
                                            }
                                            if (value != _passwordController.text) {
                                              return 'Password tidak cocok';
                                            }
                                            return null;
                                          },
                                          animationDelay: 1800,
                                        ),
                                        
                                        SizedBox(height: isSmallScreen ? 32 : 40),
                                        
                                        // Animated Register Button
                                        TweenAnimationBuilder<double>(
                                          duration: const Duration(milliseconds: 2000),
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
                                                            bool usernameExists = await SupabaseAuthService.isUsernameExists(_usernameController.text.trim());
                                                            if (usernameExists) {
                                                              throw Exception('Username sudah digunakan');
                                                            }
                                                            
                                                            bool emailExists = await SupabaseAuthService.isEmailExists(_emailController.text.trim());
                                                            if (emailExists) {
                                                              throw Exception('Email sudah terdaftar');
                                                            }
                                                            
                                                            await SupabaseAuthService.signUp(
                                                              email: _emailController.text.trim(),
                                                              password: _passwordController.text,
                                                              name: _nameController.text.trim(),
                                                              school: _schoolController.text.trim(),
                                                              username: _usernameController.text.trim(),
                                                            );
                                                            
                                                            if (mounted) {
                                                              // Tampilkan pesan sukses dan redirect ke login
                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                SnackBar(
                                                                  content: const Text('Registrasi berhasil! Silakan login.'),
                                                                  backgroundColor: Colors.green,
                                                                  behavior: SnackBarBehavior.floating,
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius: BorderRadius.circular(12),
                                                                  ),
                                                                ),
                                                              );
                                                              
                                                              // Redirect ke login page setelah delay singkat
                                                              Future.delayed(const Duration(seconds: 1), () {
                                                                if (mounted) {
                                                                  Navigator.pushReplacement(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                      builder: (context) => const LoginPage(),
                                                                    ),
                                                                  );
                                                                }
                                                              });
                                                            }
                                                          } catch (e) {
                                                            if (mounted) {
                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                SnackBar(
                                                                  content: Text('Registrasi gagal: ${e.toString()}'),
                                                                  backgroundColor: Colors.red,
                                                                  behavior: SnackBarBehavior.floating,
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius: BorderRadius.circular(12),
                                                                  ),
                                                                ),
                                                              );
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
                                                                'Daftar',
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
                          
                          // Animated Login Link
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 2200),
                            tween: Tween(begin: 0.0, end: 1.0),
                            builder: (context, loginValue, child) {
                              return Transform.translate(
                                offset: Offset(0, 30 * (1 - loginValue)),
                                child: Opacity(
                                  opacity: loginValue,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Sudah punya akun? ',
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
                                              builder: (context) => const LoginPage(),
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
                                            'Masuk',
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

  Widget _buildAnimatedField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required int animationDelay,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: animationDelay),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(-50 * (1 - value), 0),
          child: Opacity(
            opacity: value,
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
                controller: controller,
                keyboardType: keyboardType,
                style: const TextStyle(
                  color: Color(0xFFFFF9E5),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  labelText: label,
                  labelStyle: const TextStyle(
                    color: Color(0xFFFFF9E5),
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(
                    icon,
                    color: const Color(0xFFFFF9E5),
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
                validator: validator,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required Function(bool) onVisibilityChanged,
    String? Function(String?)? validator,
    required int animationDelay,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: animationDelay),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(50 * (1 - value), 0),
          child: Opacity(
            opacity: value,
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
                controller: controller,
                obscureText: !isVisible,
                style: const TextStyle(
                  color: Color(0xFFFFF9E5),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  labelText: label,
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
                      key: ValueKey(isVisible),
                      icon: Icon(
                        isVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        color: const Color(0xFFFFF9E5),
                        size: 24,
                      ),
                      onPressed: () {
                        onVisibilityChanged(!isVisible);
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
                validator: validator,
              ),
            ),
          ),
        );
      },
    );
  }
}