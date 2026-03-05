import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../providers/notification_provider.dart';
import '../utils/app_colors.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/announcements_tab.dart';
import 'tabs/homework_tab.dart';
import 'tabs/gallery_tab.dart';
import 'tabs/profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;
  final List<Widget> _tabs = const [
    DashboardTab(), AnnouncementsTab(), HomeworkTab(), GalleryTab(), ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    context.read<NotificationProvider>().initialize();
  }

  @override
  Widget build(BuildContext context) {
    final notif = context.watch<NotificationProvider>();
    return Scaffold(
      body: IndexedStack(index: _idx, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (i) {
          setState(() => _idx = i);
          if (i == 1) context.read<NotificationProvider>().clearCount();
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(
            icon: badges.Badge(
              showBadge: notif.unreadCount > 0,
              badgeContent: Text('${notif.unreadCount}',
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
              child: const Icon(Icons.campaign_outlined),
            ),
            activeIcon: const Icon(Icons.campaign),
            label: 'Notice',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.book_outlined), activeIcon: Icon(Icons.book), label: 'Homework'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.photo_library_outlined), activeIcon: Icon(Icons.photo_library), label: 'Gallery'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
