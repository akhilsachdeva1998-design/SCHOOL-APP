import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddHomeworkScreen extends StatefulWidget {
  const AddHomeworkScreen({super.key});
  @override
  State<AddHomeworkScreen> createState() => _AddHomeworkScreenState();
}

class _AddHomeworkScreenState extends State<AddHomeworkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl= TextEditingController();
  String _subject= 'Mathematics';
  String _class  = AppConstants.classes[0];
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = false;

  final List<String> _subjects = [
    'Mathematics','Science','English','Hindi','Social Science',
    'Sanskrit','Computer','Physics','Chemistry','Biology',
    'History','Geography','Economics',
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AppAuthProvider>();
    await FirebaseFirestore.instance.collection(AppConstants.colHomework).add({
      'subject': _subject, 'classSection': _class,
      'description': _descCtrl.text.trim(),
      'assignedDate': DateTime.now(), 'dueDate': _dueDate,
      'assignedBy': auth.firebaseUser?.uid ?? '',
      'assignedByName': auth.userModel?.name ?? 'Teacher',
      'attachments': [],
    });
    setState(() => _isLoading = false);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Homework assigned!'), backgroundColor: AppColors.success));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Homework')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            DropdownButtonFormField<String>(
              value: _subject,
              decoration: InputDecoration(labelText: 'Subject',
                  prefixIcon: const Icon(Icons.book_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: _subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _subject = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _class,
              decoration: InputDecoration(labelText: 'Class',
                  prefixIcon: const Icon(Icons.class_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: AppConstants.classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _class = v!),
            ),
            const SizedBox(height: 14),
            CustomTextField(controller: _descCtrl, label: 'Description',
                hint: 'Describe the homework task', icon: Icons.description, maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Description required' : null),
            const SizedBox(height: 14),
            ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.divider)),
              leading: const Icon(Icons.calendar_today, color: AppColors.primary),
              title: const Text('Due Date'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_dueDate)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 24),
            CustomButton(label: 'Assign Homework', isLoading: _isLoading, onPressed: _post, icon: Icons.assignment),
          ]),
        ),
      ),
    );
  }
}
