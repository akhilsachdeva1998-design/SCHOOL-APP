import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../models/homework_model.dart';
import '../admin/add_homework_screen.dart';

class HomeworkTab extends StatelessWidget {
  const HomeworkTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Homework')),
      floatingActionButton: (auth.isAdmin || auth.isTeacher)
          ? FloatingActionButton(
              backgroundColor: AppColors.accent,
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddHomeworkScreen())),
              child: const Icon(Icons.add, color: Colors.white))
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection(AppConstants.colHomework)
            .where('classSection', isEqualTo: auth.userModel?.classSection ?? '')
            .orderBy('dueDate')
            .snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.book_outlined, size: 64, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text('No homework assigned', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final hw = HomeworkModel.fromMap(docs[i].data() as Map<String, dynamic>, docs[i].id);
              final color = hw.isOverdue ? AppColors.error : hw.isDueToday ? AppColors.warning : AppColors.success;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border(left: BorderSide(color: color, width: 5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(hw.subject, style: GoogleFonts.poppins(
                              color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            hw.isOverdue ? 'Overdue' : hw.isDueToday ? 'Due Today' : 'Upcoming',
                            style: GoogleFonts.poppins(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Text(hw.description, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary)),
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text('Due: ${DateFormat('dd MMM yyyy').format(hw.dueDate)}',
                            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                        const Spacer(),
                        Text(hw.assignedByName,
                            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                    ]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
