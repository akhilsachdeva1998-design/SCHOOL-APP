import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import '../models/announcement_model.dart';
import '../providers/announcement_provider.dart';
import '../utils/app_colors.dart';

class AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final bool showActions;

  const AnnouncementCard({
    super.key, required this.announcement, this.showActions = false,
  });

  Color _catColor(String cat) {
    switch (cat) {
      case 'Homework': return AppColors.accent;
      case 'Event':    return AppColors.success;
      case 'Exam':     return AppColors.error;
      case 'Holiday':  return const Color(0xFF9C27B0);
      default:         return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _catColor(announcement.category).withOpacity(0.1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _catColor(announcement.category),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(announcement.category,
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
            if (announcement.isPinned) ...[
              const SizedBox(width: 6),
              const Icon(Icons.push_pin, size: 16, color: AppColors.error),
            ],
            if (announcement.isImportant) ...[
              const SizedBox(width: 6),
              const Icon(Icons.priority_high, size: 16, color: AppColors.warning),
            ],
            const Spacer(),
            if (announcement.targetClass != 'All')
              Text(announcement.targetClass,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textSecondary)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(announcement.title,
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text(announcement.body,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
                maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.person_outline, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(announcement.postedByName,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              const Spacer(),
              const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(timeago.format(announcement.createdAt),
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
            ]),
            if (showActions) ...[
              const Divider(height: 16),
              Row(children: [
                TextButton.icon(
                  onPressed: () => context.read<AnnouncementProvider>()
                      .togglePin(announcement.id, announcement.isPinned),
                  icon: Icon(
                      announcement.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 16),
                  label: Text(announcement.isPinned ? 'Unpin' : 'Pin',
                      style: GoogleFonts.poppins(fontSize: 12)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.read<AnnouncementProvider>()
                      .deleteAnnouncement(announcement.id),
                  icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                  label: Text('Delete',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.error)),
                ),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}
