// lib/widgets/appbar_notification_button.dart
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/screens/notification_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationsProvider>(
      builder: (context, notificationsProvider, child) {
        final unreadCount = notificationsProvider.unreadCount;
        final showBadge = unreadCount > 0;

        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 8.0),
          child: Stack(
            children: [
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => const NotificationsScreen(),
                    ),
                  );
                  // Refresh unread count when returning
                  notificationsProvider.loadNotifications(refresh: true);
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: HeroIcon(
                    HeroIcons.bell,
                    color: AppTheme.black,
                    size: 22,
                  ),
                ),
              ),
              if (showBadge)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
