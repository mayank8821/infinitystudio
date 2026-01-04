import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:infinity_studio_client/services/auth_service.dart';
import 'package:infinity_studio_client/theme/app_theme.dart';
import 'package:infinity_studio_client/widgets/glass_container.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);
    String? error;
    if (_isLogin) {
      error = await AuthService().login(_emailController.text, _passwordController.text);
    } else {
      error = await AuthService().signUp(_emailController.text, _passwordController.text);
    }

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _signInWithGoogle() async {
    setState(() => _isLoading = true);
    final error = await AuthService().signInWithGoogle();
    if (error != null && error != "Google Sign-In cancelled" && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, right: -100, child: _buildBlob(AppTheme.labsBlue)),
          Positioned(bottom: -100, left: -100, child: _buildBlob(AppTheme.labsRed)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: GlassContainer(
                  padding: const EdgeInsets.all(32),
                  borderRadius: BorderRadius.circular(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.all_inclusive, color: Colors.white, size: 48),
                      const SizedBox(height: 16),
                      Text("INFINITY STUDIOS", style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(_isLogin ? "Welcome back" : "Create Company Account", style: GoogleFonts.inter(color: Colors.grey)),
                      const SizedBox(height: 32),
                      _buildTextField(_emailController, "Email", Icons.email),
                      const SizedBox(height: 16),
                      _buildTextField(_passwordController, "Password", Icons.lock, obscure: true),
                      const SizedBox(height: 32),
                      if (_isLoading)
                        const CircularProgressIndicator(color: AppTheme.labsBlue)
                      else ...[
                        GestureDetector(
                          onTap: _submit,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppTheme.labsBlue, AppTheme.labsRed]),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(child: Text(_isLogin ? "Login" : "Sign Up", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white))),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Google Sign In
                        GestureDetector(
                          onTap: _signInWithGoogle,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.network("https://img.icons8.com/color/48/000000/google-logo.png", height: 20),
                                const SizedBox(width: 12),
                                Text("Sign in with Google", style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => setState(() => _isLogin = !_isLogin),
                        child: Text(_isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login", style: GoogleFonts.inter(color: Colors.grey)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool obscure = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          icon: Icon(icon, color: Colors.grey, size: 20),
        ),
      ),
    );
  }

  Widget _buildBlob(Color color) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.2)),
      child: ImageFiltered(
        imageFilter: ColorFilter.mode(color.withOpacity(0.2), BlendMode.srcIn),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}
