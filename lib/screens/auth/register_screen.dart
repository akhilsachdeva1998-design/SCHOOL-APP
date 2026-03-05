import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl= TextEditingController();
  final _phoneCtrl= TextEditingController();
  final _passCtrl = TextEditingController();
  final _rollCtrl = TextEditingController();
  String _role  = 'student';
  String _class = AppConstants.classes[0];
  bool _obscure = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AppAuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(),
      password: _passCtrl.text, phone: _phoneCtrl.text.trim(),
      role: _role, classSection: _class, rollNo: _rollCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(auth.error ?? 'Registration failed'),
          backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(children: [
            CustomTextField(controller: _nameCtrl, label: 'Full Name',
                hint: 'Enter full name', icon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Name required' : null),
            const SizedBox(height: 14),
            CustomTextField(controller: _emailCtrl, label: 'Email',
                hint: 'Enter email', icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => !v!.contains('@') ? 'Invalid email' : null),
            const SizedBox(height: 14),
            CustomTextField(controller: _phoneCtrl, label: 'Phone Number',
                hint: '10-digit number', icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.length != 10 ? '10 digits required' : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _role,
              decoration: InputDecoration(labelText: 'Role',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: ['student', 'parent', 'teacher']
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _role = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _class,
              decoration: InputDecoration(labelText: 'Class',
                  prefixIcon: const Icon(Icons.class_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: AppConstants.classes
                  .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _class = v!),
            ),
            const SizedBox(height: 14),
            CustomTextField(controller: _rollCtrl, label: 'Roll No / Employee ID',
                hint: 'Enter roll number', icon: Icons.numbers),
            const SizedBox(height: 14),
            CustomTextField(controller: _passCtrl, label: 'Password',
                hint: 'Min 6 characters', icon: Icons.lock_outline,
                obscure: _obscure,
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) => v!.length < 6 ? 'Min 6 characters' : null),
            const SizedBox(height: 24),
            CustomButton(label: 'Create Account', isLoading: auth.isLoading, onPressed: _register),
          ]),
        ),
      ),
    );
  }
}
