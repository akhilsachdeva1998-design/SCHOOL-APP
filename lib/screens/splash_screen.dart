import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'home_screen.dart';
import 'auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); _navigate(); }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final auth = context.read<AppAuthProvider>();
    Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => auth.isLoggedIn ? const HomeScreen() : const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              FadeInDown(
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 2)],
                  ),
                  child: const Icon(Icons.school, size: 70, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 28),
              FadeInUp(delay: const Duration(milliseconds: 400),
                child: Text(AppConstants.schoolName,
                    style: GoogleFonts.poppins(
                        fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center)),
              const SizedBox(height: 6),
              FadeInUp(delay: const Duration(milliseconds: 550),
                child: Text(AppConstants.schoolLocation,
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70))),
              const SizedBox(height: 8),
              FadeInUp(delay: const Duration(milliseconds: 700),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text(AppConstants.tagline4,
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
                )),
              const SizedBox(height: 60),
              FadeIn(delay: const Duration(milliseconds: 1000),
                child: const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Colors.white), strokeWidth: 2)),
            ]),
          ),
        ),
      ),
    );
  }
}
