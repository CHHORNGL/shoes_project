import '../models/notification_item.dart';
import '../state/app_store.dart';

List<NotificationItem> get notificationsToday =>
    AppStore.instance.notificationsToday;

List<NotificationItem> get notificationsYesterday =>
    AppStore.instance.notificationsYesterday;

void clearNotifications() {
  AppStore.instance.clearNotifications();
}
