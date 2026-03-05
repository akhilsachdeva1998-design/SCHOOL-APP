import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  Future<void> _send() async {
    final ok = await context.read<AppAuthProvider>().resetPassword(_emailCtrl.text.trim());
    if (mounted) setState(() => _sent = ok);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.mark_email_read, size: 80, color: AppColors.success),
                const SizedBox(height: 16),
                Text('Reset email sent!', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Check your inbox for the reset link.',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                CustomButton(label: 'Back to Login', onPressed: () => Navigator.pop(context)),
              ])
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.lock_reset, size: 80, color: AppColors.primary),
                const SizedBox(height: 16),
                Text('Reset Password', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Enter your email to receive a password reset link.',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 28),
                CustomTextField(controller: _emailCtrl, label: 'Email Address',
                    hint: 'Enter your email', icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 24),
                CustomButton(label: 'Send Reset Link', onPressed: _send),
              ]),
      ),
    );
  }
}
