import '../models/app_notification.dart';

abstract final class NotificationRepository {
  static const List<AppNotification> initialNotifications = [
    AppNotification(
      id: 'notif_1',
      title: 'Welcome to Servora',
      message: 'Explore Identity Services, Certificates, Welfare Schemes, and Public Services.',
      timestamp: 'Today',
    ),
    AppNotification(
      id: 'notif_2',
      title: 'Application Tracking Reminder',
      message: 'Use your SRV reference number anytime to check simulated demo status updates.',
      timestamp: 'Yesterday',
    ),
    AppNotification(
      id: 'notif_3',
      title: 'Document Checklist Tip',
      message: 'Keep clear copies of your ID and address proof ready before starting an application.',
      timestamp: '2 days ago',
      isRead: true,
    ),
  ];
}
