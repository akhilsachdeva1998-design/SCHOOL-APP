import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../models/announcement_model.dart';
import '../../widgets/announcement_card.dart';
import '../../widgets/quick_action_tile.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.userModel;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 180, pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Welcome back,', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                      Text(user?.name.split(' ').first ?? 'User',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ]),
                    CircleAvatar(
                      radius: 26, backgroundColor: Colors.white24,
                      child: Text(
                        user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                      style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12)),
                ]),
              ),
            ),
            title: Text(AppConstants.schoolName,
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FadeInUp(child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
                ),
                child: Row(children: [
                  _chip(Icons.class_, user?.classSection ?? 'N/A', 'Class'),
                  Container(height: 40, width: 1, color: AppColors.divider),
                  _chip(Icons.numbers, user?.rollNo ?? 'N/A', 'Roll No'),
                  Container(height: 40, width: 1, color: AppColors.divider),
                  _chip(Icons.person_outline, user?.role.toUpperCase() ?? 'N/A', 'Role'),
                ]),
              )),
              const SizedBox(height: 20),
              Text('Quick Actions', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4, childAspectRatio: 0.85,
                children: const [
                  QuickActionTile(icon: Icons.campaign,      label: 'Notice',    color: AppColors.primary),
                  QuickActionTile(icon: Icons.book,          label: 'Homework',  color: AppColors.accent),
                  QuickActionTile(icon: Icons.event,         label: 'Events',    color: AppColors.success),
                  QuickActionTile(icon: Icons.photo_library, label: 'Gallery',   color: Color(0xFF9C27B0)),
                  QuickActionTile(icon: Icons.article,       label: 'Circulars', color: AppColors.error),
                  QuickActionTile(icon: Icons.emoji_events,  label: 'Results',   color: Color(0xFFFF5722)),
                  QuickActionTile(icon: Icons.schedule,      label: 'Timetable', color: Color(0xFF009688)),
                  QuickActionTile(icon: Icons.phone,         label: 'Contact',   color: Color(0xFF3F51B5)),
                ],
              ),
              const SizedBox(height: 20),
              FadeInUp(child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(children: [
                  Text(AppConstants.tagline4,
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(AppConstants.tagline2,
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center),
                ]),
              )),
              const SizedBox(height: 20),
              Text('Recent Notices', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              StreamBuilder<List<AnnouncementModel>>(
                stream: context.read<AnnouncementProvider>()
                    .streamAnnouncements(classFilter: auth.userModel?.classSection),
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = (snap.data ?? []).take(3).toList();
                  if (items.isEmpty) {
                    return Center(child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('No recent notices',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                    ));
                  }
                  return ListView.builder(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (_, i) => AnnouncementCard(announcement: items[i]),
                  );
                },
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _chip(IconData icon, String value, String label) => Expanded(
    child: Column(children: [
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(height: 4),
      Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis),
      Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
    ]),
  );
}
