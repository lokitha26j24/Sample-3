import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/app_notification.dart';
import '../repositories/notification_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List<AppNotification>.from(
      NotificationRepository.initialNotifications,
    );
  }

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
    });
  }

  void _toggleRead(int index) {
    setState(() {
      final item = _notifications[index];
      _notifications[index] = item.copyWith(isRead: !item.isRead);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasUnread = _notifications.any((n) => !n.isRead);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllRead,
              style: TextButton.styleFrom(foregroundColor: AppColors.surface),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: _notifications.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 4),
          itemBuilder: (context, index) {
            final notification = _notifications[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              color: notification.isRead
                  ? AppColors.surface
                  : AppColors.primaryContainer.withValues(alpha: 0.45),
              child: InkWell(
                onTap: () => _toggleRead(index),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        notification.isRead
                            ? Icons.notifications_none_rounded
                            : Icons.notifications_active_outlined,
                        color: notification.isRead
                            ? AppColors.textSecondary
                            : AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    notification.title,
                                    style: textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  notification.timestamp,
                                  style: textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              notification.message,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
