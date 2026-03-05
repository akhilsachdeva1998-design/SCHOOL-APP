import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../models/announcement_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddAnnouncementScreen extends StatefulWidget {
  const AddAnnouncementScreen({super.key});
  @override
  State<AddAnnouncementScreen> createState() => _AddAnnouncementScreenState();
}

class _AddAnnouncementScreenState extends State<AddAnnouncementScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _titleCtrl= TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _category    = 'General';
  String _targetClass = 'All';
  bool _isPinned = false, _isImportant = false, _isLoading = false;

  final List<String> _categories = ['General','Homework','Event','Exam','Holiday','Sports','Fee','Result'];
  final List<String> _classes    = ['All', ...AppConstants.classes];

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AppAuthProvider>();
    final a = AnnouncementModel(
      id: '', title: _titleCtrl.text.trim(), body: _bodyCtrl.text.trim(),
      category: _category, targetClass: _targetClass,
      postedBy: auth.firebaseUser?.uid ?? '',
      postedByName: auth.userModel?.name ?? 'Admin',
      createdAt: DateTime.now(), attachments: [],
      isPinned: _isPinned, isImportant: _isImportant,
    );
    final ok = await context.read<AnnouncementProvider>().postAnnouncement(a);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Notice posted successfully!'), backgroundColor: AppColors.success));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Notice')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            CustomTextField(controller: _titleCtrl, label: 'Title', hint: 'Enter notice title',
                icon: Icons.title, validator: (v) => v!.isEmpty ? 'Title required' : null),
            const SizedBox(height: 14),
            CustomTextField(controller: _bodyCtrl, label: 'Content', hint: 'Enter notice content',
                icon: Icons.description, maxLines: 5,
                validator: (v) => v!.isEmpty ? 'Content required' : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(labelText: 'Category',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _targetClass,
              decoration: InputDecoration(labelText: 'Target Class',
                  prefixIcon: const Icon(Icons.class_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _targetClass = v!),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              title: Text('Pin this notice', style: GoogleFonts.poppins(fontSize: 14)),
              secondary: const Icon(Icons.push_pin_outlined, color: AppColors.primary),
              value: _isPinned, onChanged: (v) => setState(() => _isPinned = v),
            ),
            SwitchListTile(
              title: Text('Mark as important', style: GoogleFonts.poppins(fontSize: 14)),
              secondary: const Icon(Icons.priority_high, color: AppColors.warning),
              value: _isImportant, onChanged: (v) => setState(() => _isImportant = v),
            ),
            const SizedBox(height: 20),
            CustomButton(label: 'Post Notice', isLoading: _isLoading, onPressed: _post, icon: Icons.send),
          ]),
        ),
      ),
    );
  }
}
