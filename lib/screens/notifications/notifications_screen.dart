import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/notification_item.dart';
import '../../state/app_store.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final notificationsToday = store.notificationsToday;
    final notificationsYesterday = store.notificationsYesterday;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (notificationsToday.isNotEmpty || notificationsYesterday.isNotEmpty)
            TextButton(
              onPressed: () => context.read<AppStore>().clearNotifications(),
              child: const Text(
                'Clear All',
                style: TextStyle(color: Colors.blue),
              ),
            ),
        ],
      ),
      body: (notificationsToday.isEmpty && notificationsYesterday.isEmpty)
          ? const Center(
              child: Text(
                'No notifications',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (notificationsToday.isNotEmpty) ...[
                  const Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...notificationsToday.map((item) => notificationTile(context, item)),
                  const SizedBox(height: 20),
                ],
                if (notificationsYesterday.isNotEmpty) ...[
                  const Text(
                    'Yesterday',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...notificationsYesterday.map((item) => notificationTile(context, item)),
                ],
              ],
            ),
    );
  }

  Widget notificationTile(BuildContext context, NotificationItem item) {
    return GestureDetector(
      onTap: () => context.read<AppStore>().markNotificationAsRead(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: item.isRead ? const Color(0xffF4F4F4) : const Color(0xffEAF4FF),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: item.isRead ? Colors.transparent : Colors.blue.shade100,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.image,
                width: 50,
                height: 50,
                cacheWidth: 100,
                cacheHeight: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              item.timeLabel,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
