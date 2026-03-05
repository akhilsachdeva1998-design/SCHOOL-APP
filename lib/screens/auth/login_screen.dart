import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../home_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AppAuthProvider>();
    final ok = await auth.signIn(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(auth.error ?? 'Login failed'),
          backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const SizedBox(height: 40),
              FadeInDown(child: const Icon(Icons.school, size: 72, color: Colors.white)),
              const SizedBox(height: 12),
              FadeInDown(delay: const Duration(milliseconds: 200),
                child: Text(AppConstants.schoolName,
                    style: GoogleFonts.poppins(
                        fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center)),
              const SizedBox(height: 4),
              FadeInDown(delay: const Duration(milliseconds: 300),
                child: Text(AppConstants.tagline1,
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
                    textAlign: TextAlign.center)),
              const SizedBox(height: 36),
              FadeInUp(delay: const Duration(milliseconds: 400),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(
                        color: Colors.black26, blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Welcome Back!', style: GoogleFonts.poppins(
                          fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text('Sign in to continue', style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: _emailCtrl, label: 'Email Address',
                        hint: 'Enter your email', icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.isEmpty ? 'Email required'
                            : !v.contains('@') ? 'Invalid email' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passCtrl, label: 'Password',
                        hint: 'Enter your password', icon: Icons.lock_outline,
                        obscure: _obscure,
                        suffix: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.textSecondary),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                        validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                          child: Text('Forgot Password?',
                              style: GoogleFonts.poppins(color: AppColors.primary, fontSize: 13)),
                        ),
                      ),
                      CustomButton(label: 'Sign In', isLoading: auth.isLoading, onPressed: _login),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text("Don't have account? ",
                            style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen())),
                          child: Text('Register',
                              style: GoogleFonts.poppins(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ]),
                    ]),
                  ),
                )),
            ]),
          ),
        ),
      ),
    );
  }
}
