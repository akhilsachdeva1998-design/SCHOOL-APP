import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart';

class NotificationProvider extends ChangeNotifier {
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  Future<void> initialize() async {
    await FirebaseMessaging.instance.requestPermission(
        alert: true, badge: true, sound: true);
    FirebaseMessaging.onMessage.listen(_handleForeground);
    FirebaseMessaging.onMessageOpenedApp.listen((_) {
      if (_unreadCount > 0) { _unreadCount--; notifyListeners(); }
    });
  }

  Future<void> _handleForeground(RemoteMessage msg) async {
    _unreadCount++;
    notifyListeners();
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'vijay_school_channel',
      'Vijay School Notifications',
      channelDescription: 'School announcements and updates',
      importance: Importance.high,
      priority: Priority.high,
    );
    await flutterLocalNotificationsPlugin.show(
      0,
      msg.notification?.title ?? 'Vijay High School',
      msg.notification?.body ?? '',
      const NotificationDetails(android: androidDetails),
    );
  }

  void clearCount() { _unreadCount = 0; notifyListeners(); }
}
