import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../utils/app_colors.dart';
import '../../models/announcement_model.dart';
import '../../widgets/announcement_card.dart';
import '../admin/add_announcement_screen.dart';

class AnnouncementsTab extends StatefulWidget {
  const AnnouncementsTab({super.key});
  @override
  State<AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends State<AnnouncementsTab>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  @override
  void initState() { super.initState(); _tc = TabController(length: 4, vsync: this); }
  @override
  void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final stream = context.read<AnnouncementProvider>()
        .streamAnnouncements(classFilter: auth.userModel?.classSection);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notice Board'),
        bottom: TabBar(
          controller: _tc,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'All'), Tab(text: 'Pinned'), Tab(text: 'Homework'), Tab(text: 'Events')],
        ),
      ),
      floatingActionButton: (auth.isAdmin || auth.isTeacher)
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddAnnouncementScreen())),
              child: const Icon(Icons.add, color: Colors.white))
          : null,
      body: TabBarView(controller: _tc, children: [
        _list(stream, null, auth),
        _list(stream, 'pinned', auth),
        _list(stream, 'Homework', auth),
        _list(stream, 'Event', auth),
      ]),
    );
  }

  Widget _list(Stream<List<AnnouncementModel>> stream, String? filter, AppAuthProvider auth) {
    return StreamBuilder<List<AnnouncementModel>>(
      stream: stream,
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        var items = snap.data ?? [];
        if (filter == 'pinned') {
          items = items.where((a) => a.isPinned).toList();
        } else if (filter != null) {
          items = items.where((a) => a.category == filter).toList();
        }
        if (items.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.campaign_outlined, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text('No notices found', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 15)),
          ]));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          itemBuilder: (_, i) => AnnouncementCard(
              announcement: items[i], showActions: auth.isAdmin || auth.isTeacher),
        );
      },
    );
  }
}
